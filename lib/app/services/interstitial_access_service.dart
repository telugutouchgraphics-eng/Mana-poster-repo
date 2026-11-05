import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:mana_poster/app/services/admob_consent_service.dart';

class InterstitialAccessService {
  InterstitialAccessService();

  static const Duration _loadTimeout = Duration(seconds: 5);
  static const Duration _showTimeout = Duration(seconds: 60);

  InterstitialAd? _preloadedAd;
  String? _preloadedAdUnitId;
  bool _isPreloading = false;

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }

  void _debugLogStack(String message, StackTrace stackTrace) {
    if (!kDebugMode) {
      return;
    }
    debugPrint(message);
    debugPrintStack(stackTrace: stackTrace);
  }

  Future<void> preloadInterstitialAd({required String adUnitId}) async {
    if (kIsWeb ||
        adUnitId.trim().isEmpty ||
        _isPreloading ||
        (_preloadedAd != null && _preloadedAdUnitId == adUnitId)) {
      return;
    }
    _isPreloading = true;
    try {
      if (!await AdMobConsentService.instance.canRequestAds()) {
        await AdMobConsentService.instance.prepareForAds();
      }
      if (!await AdMobConsentService.instance.canRequestAds()) {
        return;
      }
      await InterstitialAd.load(
        adUnitId: adUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd ad) {
            _preloadedAd?.dispose();
            _preloadedAd = ad;
            _preloadedAdUnitId = adUnitId;
            _debugLog('InterstitialAccessService preloaded interstitial ad');
          },
          onAdFailedToLoad: (LoadAdError error) {
            _debugLog('InterstitialAccessService preload failed: $error');
          },
        ),
      );
    } catch (error, stackTrace) {
      _debugLogStack(
        'InterstitialAccessService preload exception: $error',
        stackTrace,
      );
    } finally {
      _isPreloading = false;
    }
  }

  Future<bool> showInterstitialAd({
    required String adUnitId,
    required String debugLabel,
  }) async {
    if (kIsWeb) {
      _debugLog('InterstitialAccessService: ads not supported on web for $debugLabel');
      return true;
    }
    if (adUnitId.trim().isEmpty) {
      _debugLog('InterstitialAccessService: no ad configured for $debugLabel, allowing access');
      return true;
    }
    if (!await AdMobConsentService.instance.canRequestAds()) {
      await AdMobConsentService.instance.prepareForAds();
    }
    if (!await AdMobConsentService.instance.canRequestAds()) {
      _debugLog('InterstitialAccessService: ads unavailable for $debugLabel, allowing access');
      return true;
    }

    final completer = Completer<bool>();
    InterstitialAd? interstitialAd =
        _preloadedAdUnitId == adUnitId ? _preloadedAd : null;
    if (interstitialAd != null) {
      _preloadedAd = null;
      _preloadedAdUnitId = null;
    }
    Timer? loadTimer;
    Timer? showTimer;

    void complete(bool value) {
      if (completer.isCompleted) return;
      loadTimer?.cancel();
      showTimer?.cancel();
      _debugLog('InterstitialAccessService complete for $debugLabel: value=$value');
      completer.complete(value);
      interstitialAd?.dispose();
      interstitialAd = null;
    }

    void showAd(InterstitialAd ad) {
      loadTimer?.cancel();
      _debugLog('InterstitialAccessService ad ready for $debugLabel');
      interstitialAd = ad;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (InterstitialAd ad) {
          showTimer?.cancel();
          showTimer = Timer(_showTimeout, () {
            _debugLog('InterstitialAccessService show timeout for $debugLabel');
            complete(true);
          });
          _debugLog('InterstitialAccessService ad shown for $debugLabel');
        },
        onAdDismissedFullScreenContent: (InterstitialAd ad) async {
          await Future<void>.delayed(const Duration(milliseconds: 250));
          unawaited(preloadInterstitialAd(adUnitId: adUnitId));
          complete(true);
        },
        onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
          _debugLog('InterstitialAccessService failed to show for $debugLabel: $error');
          unawaited(preloadInterstitialAd(adUnitId: adUnitId));
          complete(true);
        },
      );
      ad.show();
    }

    if (interstitialAd != null) {
      showAd(interstitialAd!);
    } else {
      _debugLog('InterstitialAccessService requesting on-demand load for $debugLabel');
      loadTimer = Timer(_loadTimeout, () {
        _debugLog('InterstitialAccessService load timeout for $debugLabel');
        complete(true);
      });

      try {
        await InterstitialAd.load(
          adUnitId: adUnitId,
          request: const AdRequest(),
          adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (InterstitialAd ad) {
              if (completer.isCompleted) {
                ad.dispose();
                return;
              }
              showAd(ad);
            },
            onAdFailedToLoad: (LoadAdError error) {
              _debugLog(
                'InterstitialAccessService on-demand load failed for $debugLabel: $error',
              );
              complete(true);
            },
          ),
        );
      } catch (error, stackTrace) {
        _debugLogStack(
          'InterstitialAccessService on-demand load exception for $debugLabel: $error',
          stackTrace,
        );
        complete(true);
      }
    }

    return completer.future;
  }
}
