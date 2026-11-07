import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/bootstrap/firebase_bootstrap.dart';

class HomeHeaderConfig {
  const HomeHeaderConfig({
    this.enabled = false,
    this.mediaType = 'image',
    this.imageUrl = '',
    this.videoUrl = '',
    this.overlayOpacity = 0.15,
    this.themeTitle = 'Default Gradient',
  });

  final bool enabled;
  final String mediaType;
  final String imageUrl;
  final String videoUrl;
  final double overlayOpacity;
  final String themeTitle;

  bool get hasActiveCustomImage => enabled && imageUrl.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'mediaType': mediaType,
    'imageUrl': imageUrl,
    'videoUrl': videoUrl,
    'overlayOpacity': overlayOpacity,
    'themeTitle': themeTitle,
  };

  factory HomeHeaderConfig.fromJson(Map<String, dynamic> json) {
    return HomeHeaderConfig(
      enabled: json['enabled'] == true,
      mediaType: json['mediaType'] == 'video' ? 'video' : 'image',
      imageUrl: (json['imageUrl'] as String?)?.trim() ?? '',
      videoUrl: (json['videoUrl'] as String?)?.trim() ?? '',
      overlayOpacity: (json['overlayOpacity'] as num?)?.toDouble() ?? 0.15,
      themeTitle: (json['themeTitle'] as String?)?.trim() ?? 'Default Gradient',
    );
  }
}

class HomeHeaderConfigService {
  HomeHeaderConfigService._();
  static final HomeHeaderConfigService instance = HomeHeaderConfigService._();

  static const String _prefKey = 'cached_home_header_config_v1';
  final ValueNotifier<HomeHeaderConfig> configNotifier =
      ValueNotifier<HomeHeaderConfig>(const HomeHeaderConfig());

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  bool _isHydratedFromCache = false;
  bool _isFirebaseInitialized = false;

  Future<void> initialize() async {
    // 1. Instant 0ms cache hydration from SharedPreferences
    if (!_isHydratedFromCache) {
      _isHydratedFromCache = true;
      try {
        final prefs = await SharedPreferences.getInstance();
        final cachedJsonStr = prefs.getString(_prefKey);
        if (cachedJsonStr != null && cachedJsonStr.isNotEmpty) {
          final Map<String, dynamic> decoded =
              jsonDecode(cachedJsonStr) as Map<String, dynamic>;
          configNotifier.value = HomeHeaderConfig.fromJson(decoded);
        }
      } catch (_) {
        // SharedPreferences read fallback
      }
    }

    if (_isFirebaseInitialized) return;

    try {
      await FirebaseBootstrap.ensureInitialized();
      if (Firebase.apps.isEmpty) {
        return;
      }
    } catch (_) {
      return;
    }

    _isFirebaseInitialized = true;

    // 2. Direct Firestore fetch to ensure latest config is available immediately
    unawaited(() async {
      try {
        final snap = await FirebaseFirestore.instance
            .collection('appConfig')
            .doc('homeHeader')
            .get();
        if (snap.exists && snap.data() != null) {
          final newConfig = HomeHeaderConfig.fromJson(snap.data()!);
          debugPrint(
            'HomeHeaderConfig: Fetched config: enabled=${newConfig.enabled}, img=${newConfig.imageUrl}',
          );
          configNotifier.value = newConfig;
          _persistConfig(newConfig);
        } else {
          debugPrint('HomeHeaderConfig: doc does not exist or data is null');
        }
      } catch (e, st) {
        debugPrint('HomeHeaderConfig direct fetch error: $e\n$st');
      }
    }());

    // 3. Real-time Firestore sync with zero cost
    try {
      _subscription = FirebaseFirestore.instance
          .collection('appConfig')
          .doc('homeHeader')
          .snapshots()
          .listen(
            (snapshot) {
              if (!snapshot.exists || snapshot.data() == null) {
                debugPrint('HomeHeaderConfig: snapshot empty or null');
                configNotifier.value = const HomeHeaderConfig(enabled: false);
                _persistConfig(configNotifier.value);
                return;
              }
              final data = snapshot.data()!;
              final newConfig = HomeHeaderConfig.fromJson(data);
              debugPrint(
                'HomeHeaderConfig snapshot: enabled=${newConfig.enabled}, img=${newConfig.imageUrl}',
              );
              configNotifier.value = newConfig;
              _persistConfig(newConfig);
            },
            onError: (Object error) {
              debugPrint('HomeHeaderConfig snapshot error: $error');
            },
          );
    } catch (e) {
      debugPrint('HomeHeaderConfig listen error: $e');
    }
  }

  void _persistConfig(HomeHeaderConfig config) {
    unawaited(
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString(_prefKey, jsonEncode(config.toJson()));
      }),
    );
  }

  void dispose() {
    _subscription?.cancel();
  }
}
