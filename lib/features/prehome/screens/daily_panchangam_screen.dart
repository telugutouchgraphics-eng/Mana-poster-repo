import 'dart:async';
import 'dart:io';

import 'package:mana_poster/app/config/app_public_info.dart';
import 'package:mana_poster/app/services/interstitial_access_service.dart';
import 'package:mana_poster/features/image_editor/services/subscription_backend_service.dart';
import 'package:mana_poster/features/prehome/screens/subscription_plan_screen.dart';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mana_poster/app/localization/app_language.dart';
import 'package:mana_poster/features/prehome/models/vedic_panchangam_data.dart';
import 'package:mana_poster/features/prehome/screens/panchangam_astronomical_translations.dart';
import 'package:mana_poster/features/prehome/screens/panchangam_localization_helper.dart';
import 'package:mana_poster/features/prehome/services/personal_horoscope_service.dart';
import 'package:mana_poster/features/prehome/services/timezone_helper.dart';
import 'package:mana_poster/features/prehome/services/vedic_panchangam_engine.dart';
import 'package:mana_poster/features/prehome/widgets/app_screen_back_button.dart';
import 'package:mana_poster/features/prehome/widgets/personal_horoscope_view_widget.dart';

class DailyPanchangamScreen extends StatefulWidget {
  const DailyPanchangamScreen({super.key});

  @override
  State<DailyPanchangamScreen> createState() => _DailyPanchangamScreenState();
}

class _DailyPanchangamScreenState extends State<DailyPanchangamScreen>
    with SingleTickerProviderStateMixin, AppLanguageStateMixin {
  late TabController _tabController;
  final ScreenshotController _screenshotController = ScreenshotController();
  UserBirthProfile? _userBirthProfile;
  PersonalKundaliData? _userKundaliData;

  DateTime _selectedDate = DateTime.now();
  PanchangamLocation? _selectedLocation;
  int _selectedRasiIndex = 0;
  bool _isSharing = false;
  bool _isFetchingLocation = false;
  bool _isDetectingLocation = true;
  AudioPlayer? _audioPlayer;
  final InterstitialAccessService _interstitialService = InterstitialAccessService();
  bool _isAudioPlaying = false;

  PanchangamDayData? _panchangam;
  List<RasiPhalamData> _allRasiPhalalu = const [];
  List<FestivalEventData> _festivals = const [];

  static const String _savedRasiPrefKey = 'user_selected_janma_rasi_index_v1';
  static const String _savedLatPrefKey = 'user_selected_panchangam_lat_v1';
  static const String _savedLngPrefKey = 'user_selected_panchangam_lng_v1';
  static const String _savedCityTePrefKey = 'user_selected_panchangam_city_te_v1';
  static const String _savedCityEnPrefKey = 'user_selected_panchangam_city_en_v1';
  static const String _savedTzPrefKey = 'user_selected_panchangam_tz_v1';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _loadSavedData();
    _loadSavedHoroscopeProfile();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLiveLocation();
      _initBackgroundAudio();
      unawaited(
        _interstitialService.preloadInterstitialAd(
          adUnitId: AppPublicInfo.adMobShareInterstitialAdUnitId,
        ),
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioPlayer?.stop();
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _initBackgroundAudio() async {
    try {
      final player = AudioPlayer();
      _audioPlayer = player;
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0.35);
      await player.play(AssetSource('audio/panchangam/om_chanting_ambient.m4a'));
      if (mounted) {
        setState(() {
          _isAudioPlaying = true;
        });
      }
    } catch (e) {
      debugPrint('Background audio init error: $e');
    }
  }

  Future<void> _toggleAudio() async {
    final player = _audioPlayer;
    if (player == null) return;
    try {
      if (_isAudioPlaying) {
        await player.pause();
        if (mounted) setState(() => _isAudioPlaying = false);
      } else {
        await player.resume();
        if (mounted) setState(() => _isAudioPlaying = true);
      }
    } catch (e) {
      debugPrint('Audio toggle error: $e');
    }
  }

  Future<void> _loadSavedHoroscopeProfile() async {
    try {
      final profile = await PersonalHoroscopeService.instance.loadBirthProfile();
      if (profile != null && mounted) {
        final kundali = PersonalHoroscopeService.instance.calculatePersonalHoroscope(
          profile: profile,
          forDate: _selectedDate,
        );
        setState(() {
          _userBirthProfile = profile;
          _userKundaliData = kundali;
        });
      }
    } catch (_) {}
  }

  void _recalculateData() {
    if (_selectedLocation == null) return;
    _panchangam = VedicPanchangamEngine.calculatePanchangam(
      forDate: _selectedDate,
      location: _selectedLocation!,
    );
    _allRasiPhalalu = VedicPanchangamEngine.calculateAllRasiPhalalu(_panchangam!);
    _festivals = VedicPanchangamEngine.getUpcomingFestivals(_selectedDate);
    if (_userBirthProfile != null) {
      _userKundaliData = PersonalHoroscopeService.instance.calculatePersonalHoroscope(
        profile: _userBirthProfile!,
        forDate: _selectedDate,
      );
    }
  }

  Future<void> _loadSavedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedIndex = prefs.getInt(_savedRasiPrefKey);
      if (savedIndex != null && savedIndex >= 0 && savedIndex < 12) {
        _selectedRasiIndex = savedIndex;
      }

      final savedLat = prefs.getDouble(_savedLatPrefKey);
      final savedLng = prefs.getDouble(_savedLngPrefKey);
      final savedCityTe = prefs.getString(_savedCityTePrefKey);
      final savedCityEn = prefs.getString(_savedCityEnPrefKey);
      final savedTz = prefs.getString(_savedTzPrefKey);

      if (savedLat != null && savedLng != null && savedCityTe != null && savedCityTe.isNotEmpty) {
        _selectedLocation = PanchangamLocation(
          id: 'saved_live_gps',
          nameTelugu: savedCityTe,
          nameEnglish: savedCityEn ?? savedCityTe,
          latitude: savedLat,
          longitude: savedLng,
          ianaTimezone: savedTz ?? 'Asia/Kolkata',
        );
        _recalculateData();
      }
      if (mounted) {
        setState(() {});
      }
    } catch (_) {}
  }

  Future<void> _saveLocationToPrefs(PanchangamLocation loc) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_savedLatPrefKey, loc.latitude);
      await prefs.setDouble(_savedLngPrefKey, loc.longitude);
      await prefs.setString(_savedCityTePrefKey, loc.nameTelugu);
      await prefs.setString(_savedCityEnPrefKey, loc.nameEnglish);
      await prefs.setString(_savedTzPrefKey, loc.ianaTimezone);
    } catch (_) {}
  }

  Future<void> _initLiveLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            _isDetectingLocation = false;
          });
        }
        return;
      }
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        await _detectLiveGpsLocation(requestRationale: false);
      } else if (permission == LocationPermission.denied) {
        await _detectLiveGpsLocation(requestRationale: true);
      } else {
        if (mounted) {
          setState(() {
            _isDetectingLocation = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isDetectingLocation = false;
        });
      }
    }
  }

  Future<void> _saveRasi(int index) async {
    setState(() {
      _selectedRasiIndex = index;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_savedRasiPrefKey, index);
    } catch (_) {}
  }

  void _changeDate(int daysOffset) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: daysOffset));
      _recalculateData();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFF59E0B),
              onPrimary: Colors.black,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _recalculateData();
      });
    }
  }

  Future<void> _detectLiveGpsLocation({bool requestRationale = true}) async {
    final strings = context.strings;
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted && requestRationale) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                strings.localized(
                  telugu: 'మీ ఫోన్ GPS లొకేషన్ సర్వీస్ ఆఫ్‌లో ఉంది. దయచేసి ఆన్ చేయండి.',
                  english: 'Location service is disabled. Please enable GPS in device settings.',
                  hindi: 'लोकेशन सेवा बंद है। कृपया जीपीएस चालू करें।',
                  tamil: 'இருப்பிட சேவை முடக்கப்பட்டுள்ளது. ஜிபிஎஸ்-ஐ இயக்கவும்.',
                  kannada: 'ಸ್ಥಳ ಸೇವೆ ಆಫ್ ಆಗಿದೆ. ದಯವಿಟ್ಟು ಜಿಪಿಎಸ್ ಆನ್ ಮಾಡಿ.',
                  malayalam: 'ലൊക്കേഷൻ സേവനം ഓഫാണ്. ദയവായി ജിപിഎസ് ഓൺ ചെയ്യുക.',
                  marathi: 'स्थान सेवा बंद आहे. कृपया जीपीएस सुरू करा.',
                  gujarati: 'સ્થાન સેવા બંધ છે. કૃપા કરીને જીપીએસ ચાલુ કરો.',
                  bengali: 'অবস্থান পরিষেবা বন্ধ রয়েছে। জিপিএস চালু করুন।',
                  punjabi: 'ਸਥਾਨ ਸੇਵਾ ਬੰਦ ਹੈ। ਕਿਰਪਾ ਕਰਕੇ ਜੀਪੀਐਸ ਚਾਲੂ ਕਰੋ।',
                  odia: 'ସ୍ଥାନ ସେବା ବନ୍ଦ ଅଛି। ଦୟାକରି ଜିପିଏସ୍ ଅନ୍ କରନ୍ତୁ।',
                  assamese: 'স্থান সেৱা বন্ধ হৈ আছে। জিপিএছ অন কৰক।',
                  konkani: 'स्थान सेवा बंद आसा. उपकार करून जीपीएस चालू करात.',
                  nepali: 'स्थान सेवा बन्द छ। कृपया जीपीएस सुरु गर्नुहोस्।',
                  meitei: 'মফমগী সর্বিস থিংলে। জিপিএস হাংদোকপীয়ু।',
                  mizo: 'Location service a inoff. Khawngaihin GPS on rawh.',
                  kashmiri: 'جاے ہِنٛز خِدمَت چَھ بَند۔',
                  ladakhi: 'ས་གནས་ཞབས་ཞུ་བཀག་འདུག',
                ),
              ),
            ),
          );
        }
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (!mounted) return;
      if (permission == LocationPermission.denied && requestRationale) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            title: Text(
              strings.localized(
                telugu: '📍 లొకేషన్ అనుమతి ఎందుకు అవసరం?',
                english: '📍 Why Location is Needed?',
                hindi: '📍 लोकेशन अनुमति की आवश्यकता क्यों है?',
                tamil: '📍 இருப்பிட அனுமதி ஏன் தேவை?',
                kannada: '📍 ಸ್ಥಳದ ಅನುಮತಿ ಏಕೆ ಬೇಕು?',
                malayalam: '📍 ലൊക്കേഷൻ അനുമതി എന്തിന്?',
                marathi: '📍 स्थान परवानगी का आवश्यक आहे?',
                gujarati: '📍 સ્થાન પરવાનગી શા માટે જરૂરી છે?',
                bengali: '📍 অবস্থানের অনুমতি কেন প্রয়োজন?',
                punjabi: '📍 ਸਥਾਨ ਦੀ ਇਜਾਜ਼ਤ ਦੀ ਲੋੜ ਕਿਉਂ ਹੈ?',
                odia: '📍 ସ୍ଥାନ ଅନୁମତି କାହିଁକି ଆବଶ୍ୟକ?',
                assamese: '📍 স্থানৰ অনুমতি কিয় প্ৰয়োজন?',
                konkani: '📍 स्थान परवानगी कित्याक जाय?',
                nepali: '📍 स्थान अनुमति किन आवश्यक छ?',
                meitei: '📍 মফমগী অয়াবা করম্বগী দরকার লৈবগে?',
                mizo: '📍 Engvangin nge Location phalsakna a ngaih?',
                kashmiri: '📍 جاے ہِنٛز اِجازت کِتھ پٲٹھۍ ضۆروٗری؟',
                ladakhi: '📍 ས་གནས་ཀྱི་ཆོག་མཆན་ཅིའི་ཕྱིར་དགོས?',
              ),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            content: Text(
              strings.localized(
                telugu: 'మీ నిర్దిష్ట ప్రాంతానికి ఖచ్చితమైన సూర్యోదయం, సూర్యాస్తమయం, రాహుకాలం మరియు శుభ ముహూర్తాలను గణించడానికి మీ డివైస్ లొకేషన్ మాత్రమే వాడబడుతుంది. ఈ వివరాలు మీ మొబైల్‌లోనే ఉంటాయి, ఎక్కడికీ పంపబడవు.',
                english: 'Location is only used to compute precise sunrise, sunset, Rahu Kalam, and auspicious muhurthams for your exact area. Data stays strictly on your device.',
                hindi: 'आपके सटीक क्षेत्र के लिए सूर्योदय, सूर्यास्त और शुभ मुहूर्त की गणना के लिए केवल लोकेशन का उपयोग किया जाता है।',
                tamil: 'உங்கள் சரியான பகுதிக்கான சூரிய உதயம் மற்றும் சுப முகூர்த்தங்களை கணக்கிட மட்டுமே இருப்பிடம் பயன்படுகிறது.',
                kannada: 'ನಿಮ್ಮ ನಿಖರವಾದ ಪ್ರದೇಶದ ಸೂರ್ಯೋದಯ ಮತ್ತು ಮುಹೂರ್ತಗಳನ್ನು ಲೆಕ್ಕಹಾಕಲು ಮಾತ್ರ ಸ್ಥಳವನ್ನು ಬಳಸಲಾಗುತ್ತದೆ.',
                malayalam: 'നിങ്ങളുടെ പ്രദേശത്തെ കൃത്യമായ സൂര്യോദയവും മുഹൂർത്തങ്ങളും കണക്കാക്കാൻ മാത്രമാണ് ലൊക്കേഷൻ ഉപയോഗിക്കുന്നത്.',
                marathi: 'तुमच्या भागातील अचूक सूर्योदय आणि मुहूर्तांची गणना करण्यासाठी स्थान वापरले जाते.',
                gujarati: 'તમારા ચોક્કસ વિસ્તાર માટે સૂર્યોદય અને મુહૂર્તની ગણતરી કરવા માટે જ સ્થાનનો ઉપયોગ થાય છે.',
                bengali: 'আপনার এলাকার সঠিক সূর্যোদয় ও শুভ মুহূর্ত গণনার জন্য অবস্থান ব্যবহার করা হয়।',
                punjabi: 'ਤੁਹਾਡੇ ਖੇਤਰ ਲਈ ਸੂਰਜ ਚੜ੍ਹਨ ਅਤੇ ਸ਼ੁਭ ਮੁਹੂਰਤਾਂ ਦੀ ਗਣਨਾ ਕਰਨ ਲਈ ਸਥਾਨ ਦੀ ਵਰਤੋਂ ਕੀਤੀ ਜਾਂਦੀ ਹੈ।',
                odia: 'ଆପଣଙ୍କ ଅଞ୍ଚଳ ପାଇଁ ସୂର୍ଯ୍ୟୋଦୟ ଏବଂ ଶୁଭ ମୁହୂର୍ତ୍ତ ଗଣନା କରିବା ପାଇଁ ସ୍ଥାନ ବ୍ୟବହୃତ ହୁଏ।',
                assamese: 'আপোনাৰ অঞ্চলৰ সঠিক সূৰ্যোদয় আৰু শুভ মুহূৰ্ত গণনাৰ বাবে স্থান ব্যৱহাৰ কৰা হয়।',
                konkani: 'तुमच्या वाठारा खातीर सूर्योदय आनी मुहूर्त मेजपाक स्थान वापरतात.',
                nepali: 'तपाईंको क्षेत्रको लागि सूर्योदय र शुभ मुहूर्त गणना गर्न स्थान प्रयोग गरिन्छ।',
                meitei: 'নহাক্কী মফমগী নুমিত থোকপা অমসুং শুভা মুহূর্ত লৈনবা মফম শিজিন্নই।',
                mizo: 'I awmna hmun diktak zawnchhuah nan chauh location hi hman a ni.',
                kashmiri: 'صِرِف طُلوٗع آفتاب تہٕ اَچِھ سَہَت حِساب کَرنہٕ خٲطِر۔',
                ladakhi: 'ཉི་མ་ཤར་བ་དང་དགེ་བའི་དུས་ཚོད་བརྩི་ཕྱིར་ས་གནས་བཀོལ་སྤྱོད་བྱེད།',
              ),
              style: const TextStyle(color: Color(0xFF94A3B8), height: 1.35),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(strings.localized(telugu: 'వద్దు', english: 'Deny', hindi: 'नहीं', tamil: 'வேண்டாம்', kannada: 'ಬೇಡ', malayalam: 'വേണ്ട', marathi: 'नको', gujarati: 'ના', bengali: 'না', punjabi: 'ਨਹੀਂ', odia: 'ନାହିଁ', assamese: 'নালাগে', konkani: 'नाका', nepali: 'हुँदैन', meitei: 'য়াদে', mizo: 'Aih', kashmiri: 'نہٕ', ladakhi: 'མི་དགོས'), style: const TextStyle(color: Colors.white70)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.black),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(strings.localized(telugu: 'సమ్మతం (Allow)', english: 'Allow', hindi: 'अनुमति दें', tamil: 'அனுமதி', kannada: 'ಅನುಮತಿಸಿ', malayalam: 'അനുവദിക്കുക', marathi: 'परवानगी द्या', gujarati: 'પરવાનગી આપો', bengali: 'অনুমতি দিন', punjabi: 'ਇਜਾਜ਼ਤ ਦਿਓ', odia: 'ଅନୁମତି ଦିଅନ୍ତୁ', assamese: 'অনুমতি দিয়ক', konkani: 'परवानगी दियात', nepali: 'अनुमति दिनुहोस्', meitei: 'অয়াবা পীবীয়ু', mizo: 'Phalsak', kashmiri: 'اِجازت دِیو', ladakhi: 'ཆོག་མཆན་སྤྲོད'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
        if (proceed != true) {
          if (mounted) {
            setState(() {
              _isDetectingLocation = false;
              _isFetchingLocation = false;
            });
          }
          return;
        }
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _isDetectingLocation = false;
            _isFetchingLocation = false;
          });
        }
        return;
      }

      if (!mounted) return;
      final defaultCityPlaceholder = PanchangamLocalization.currentAreaPlaceholder(context);
      setState(() => _isFetchingLocation = true);
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 7),
        ),
      );

      if (!mounted) return;
      String cityName = defaultCityPlaceholder;
      try {
        final placemarks = await Geocoding().placemarkFromCoordinates(
          pos.latitude,
          pos.longitude,
        ).timeout(const Duration(seconds: 5));
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          if (p.locality?.isNotEmpty == true) {
            cityName = p.locality!;
          } else if (p.subAdministrativeArea?.isNotEmpty == true) {
            cityName = p.subAdministrativeArea!;
          } else if (p.administrativeArea?.isNotEmpty == true) {
            cityName = p.administrativeArea!;
          }
        }
      } catch (_) {}

      final tzName = TimezoneHelper.guessIanaTimezone(pos.latitude, pos.longitude);
      final liveLocation = PanchangamLocation(
        id: 'live_gps',
        nameTelugu: cityName,
        nameEnglish: cityName,
        latitude: pos.latitude,
        longitude: pos.longitude,
        ianaTimezone: tzName,
      );
      await _saveLocationToPrefs(liveLocation);

      if (mounted) {
        setState(() {
          _isFetchingLocation = false;
          _isDetectingLocation = false;
          _selectedLocation = liveLocation;
          _recalculateData();
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isFetchingLocation = false;
          _isDetectingLocation = false;
        });
      }
    }
  }

  void _showLocationPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return _LocationPickerSheet(
          currentLocation: _selectedLocation,
          onDetectGps: () => _detectLiveGpsLocation(requestRationale: true),
          onLocationSelected: (loc) {
            setState(() {
              _selectedLocation = loc;
              _recalculateData();
            });
            _saveLocationToPrefs(loc);
          },
        );
      },
    );
  }

  Widget _buildLocationPromptView() {
    if (_isDetectingLocation || _isFetchingLocation) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Color(0xFFF59E0B)),
            const SizedBox(height: 20),
            Text(
              PanchangamLocalization.detectingLocationTitle(context),
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                PanchangamLocalization.detectingLocationSubtitle(context),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.location_on, color: Color(0xFFF59E0B), size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                PanchangamLocalization.locationRequiredTitle(context),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                PanchangamLocalization.locationRequiredDesc(context),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => _detectLiveGpsLocation(requestRationale: true),
                  icon: const Icon(Icons.my_location, size: 20),
                  label: Text(
                    PanchangamLocalization.detectGpsButton(context),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFF59E0B)),
                    foregroundColor: const Color(0xFFF59E0B),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _showLocationPicker,
                  icon: const Icon(Icons.search, size: 20),
                  label: Text(
                    PanchangamLocalization.searchCityButton(context),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareWhatsAppStatusPoster() async {
    if (_isSharing || _panchangam == null) return;
    final panchangam = _panchangam!;
    final strings = context.strings;
    final locSamvatsaram = PanchangamLocalization.samvatsaram(context, panchangam.samvatsaraIndex);
    final locTithi = PanchangamLocalization.tithiValue(context, panchangam.tithiIndex);
    final locTithiEnd = PanchangamLocalization.formatEndTime(
      context,
      time: panchangam.tithiEndDateTime,
      isNextDaySunrise: panchangam.isTithiNextDaySunrise,
      isTomorrow: panchangam.isTithiTomorrow,
      fallback: panchangam.tithiEndTime,
    );
    final locNakshatram = PanchangamLocalization.nakshatramValue(context, panchangam.nakshatraIndex);

    setState(() => _isSharing = true);

    try {
      final imageBytes = await _screenshotController.captureFromWidget(
        _buildStatusPosterCard(),
        delay: const Duration(milliseconds: 150),
        pixelRatio: 2.5,
      );

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/mana_panchangam_status.png');
      await file.writeAsBytes(imageBytes);

      final shareText = strings.localized(
        telugu: '🚩 నేటి శుభ పంచాంగం & రాశి ఫలాలు ($locSamvatsaram)\n'
            '📅 తిథి: $locTithi ($locTithiEnd)\n'
            '⭐ నక్షత్రం: $locNakshatram (${panchangam.nakshatraPada}వ పాదం)\n'
            '✨ అభిజిత్ ముహూర్తం: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ రాహు కాలం: ${panchangam.rahuKalam}\n\n'
            'డౌన్‌లోడ్ చేయండి: Mana Poster App',
        english: '🚩 Daily Vedic Panchangam & Horoscope ($locSamvatsaram)\n'
            '📅 Tithi: $locTithi ($locTithiEnd)\n'
            '⭐ Nakshatra: $locNakshatram (Pada ${panchangam.nakshatraPada})\n'
            '✨ Abhijit Muhurtham: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ Rahu Kalam: ${panchangam.rahuKalam}\n\n'
            'Download: Mana Poster App',
        hindi: '🚩 आज का शुभ पंचांग और राशिफल ($locSamvatsaram)\n'
            '📅 तिथि: $locTithi ($locTithiEnd)\n'
            '⭐ नक्षत्र: $locNakshatram (${panchangam.nakshatraPada}वां पद)\n'
            '✨ अभिजित मुहूर्त: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ राहु काल: ${panchangam.rahuKalam}\n\n'
            'डाउनलोड करें: Mana Poster App',
        tamil: '🚩 இன்றைய சுப பஞ்சாங்கம் & ராசி பலன்கள் ($locSamvatsaram)\n'
            '📅 திதி: $locTithi ($locTithiEnd)\n'
            '⭐ நட்சத்திரம்: $locNakshatram (${panchangam.nakshatraPada}-ம் பாதம்)\n'
            '✨ அபிஜித் முகூர்த்தம்: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ ராகு காலம்: ${panchangam.rahuKalam}\n\n'
            'பதிவிறக்கம் செய்யுங்கள்: Mana Poster App',
        kannada: '🚩 ಇಂದಿನ ಶುಭ ಪಂಚಾಂಗ ಮತ್ತು ರಾಶಿ ಫಲಗಳು ($locSamvatsaram)\n'
            '📅 ತಿಥಿ: $locTithi ($locTithiEnd)\n'
            '⭐ ನಕ್ಷತ್ರ: $locNakshatram (${panchangam.nakshatraPada}ನೇ ಪಾದ)\n'
            '✨ ಅಭಿಜಿತ್ ಮುಹೂರ್ತ: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ ರಾಹು ಕಾಲ: ${panchangam.rahuKalam}\n\n'
            'ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ: Mana Poster App',
        malayalam: '🚩 ഇന്നത്തെ ശുഭ പഞ്ചാംഗം & രാശിഫലം ($locSamvatsaram)\n'
            '📅 തിഥി: $locTithi ($locTithiEnd)\n'
            '⭐ നക്ഷത്രം: $locNakshatram (${panchangam.nakshatraPada}-ാം പാദം)\n'
            '✨ അഭിജിത്ത് മുഹൂർത്തം: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ രാഹു കാലം: ${panchangam.rahuKalam}\n\n'
            'ഡൗൺലോഡ് ചെയ്യുക: Mana Poster App',
        marathi: '🚩 आजचे शुभ पंचांग आणि राशी भविष्य ($locSamvatsaram)\n'
            '📅 तिथी: $locTithi ($locTithiEnd)\n'
            '⭐ नक्षत्र: $locNakshatram (${panchangam.nakshatraPada}वे चरण)\n'
            '✨ अभिजित मुहूर्त: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ राहु काळ: ${panchangam.rahuKalam}\n\n'
            'डाउनलोड करा: Mana Poster App',
        gujarati: '🚩 આજનું શુભ પંચાંગ અને રાશિફળ ($locSamvatsaram)\n'
            '📅 તિથિ: $locTithi ($locTithiEnd)\n'
            '⭐ નક્ષત્ર: $locNakshatram (${panchangam.nakshatraPada}મો ચરણ)\n'
            '✨ અભિજિત મુહૂર્ત: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ રાહુ કાળ: ${panchangam.rahuKalam}\n\n'
            'ડાઉનલોડ કરો: Mana Poster App',
        bengali: '🚩 আজকের শুভ পঞ্চাঙ্গ ও রাশিফল ($locSamvatsaram)\n'
            '📅 তিথি: $locTithi ($locTithiEnd)\n'
            '⭐ নক্ষত্র: $locNakshatram (${panchangam.nakshatraPada}য় পদ)\n'
            '✨ অভিজিৎ মুহূর্ত: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ রাহু কাল: ${panchangam.rahuKalam}\n\n'
            'ডাউনলোড করুন: Mana Poster App',
        punjabi: '🚩 ਅੱਜ ਦਾ ਸ਼ੁਭ ਪੰਚਾਂਗ ਅਤੇ ਰਾਸ਼ੀਫਲ ($locSamvatsaram)\n'
            '📅 ਤਿਥੀ: $locTithi ($locTithiEnd)\n'
            '⭐ ਨਕਸ਼ਤਰ: $locNakshatram (${panchangam.nakshatraPada}ਵਾਂ ਚਰਨ)\n'
            '✨ ਅਭਿਜੀਤ ਮੁਹੂਰਤ: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ ਰਾਹੂ ਕਾਲ: ${panchangam.rahuKalam}\n\n'
            'ਡਾਊਨਲੋਡ ਕਰੋ: Mana Poster App',
        odia: '🚩 ଆଜିର ଶୁଭ ପଞ୍ଚାଙ୍ଗ ଓ ରାଶିଫଳ ($locSamvatsaram)\n'
            '📅 ତିଥି: $locTithi ($locTithiEnd)\n'
            '⭐ ନକ୍ଷତ୍ର: $locNakshatram (${panchangam.nakshatraPada}ୟ ପାଦ)\n'
            '✨ ଅଭିଜିତ୍ ମୁହୂର୍ତ୍ତ: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ ରାହୁ କାଳ: ${panchangam.rahuKalam}\n\n'
            'ଡାଉନଲୋଡ୍ କରନ୍ତୁ: Mana Poster App',
        assamese: '🚩 আজিৰ শুভ পঞ্চাঙ্গ আৰু ৰাশিফল ($locSamvatsaram)\n'
            '📅 তিথি: $locTithi ($locTithiEnd)\n'
            '⭐ নক্ষত্ৰ: $locNakshatram (${panchangam.nakshatraPada}য় পদ)\n'
            '✨ অভিজিৎ মুহূৰ্ত: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ ৰাহু কাল: ${panchangam.rahuKalam}\n\n'
            'ডাউনলোড কৰক: Mana Poster App',
        konkani: '🚩 आयचें शुभ पंचांग आनी राशीभविष्य ($locSamvatsaram)\n'
            '📅 तिथी: $locTithi ($locTithiEnd)\n'
            '⭐ नक्षत्र: $locNakshatram (${panchangam.nakshatraPada}वे चरण)\n'
            '✨ अभिजित मुहूर्त: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ राहु काळ: ${panchangam.rahuKalam}\n\n'
            'डाऊनलोड करात: Mana Poster App',
        nepali: '🚩 आजको शुभ पञ्चाङ्ग र राशिफल ($locSamvatsaram)\n'
            '📅 तिथि: $locTithi ($locTithiEnd)\n'
            '⭐ नक्षत्र: $locNakshatram (${panchangam.nakshatraPada}औं पाउ)\n'
            '✨ अभिजित मुहूर्त: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ राहु काल: ${panchangam.rahuKalam}\n\n'
            'डाउनलोड गर्नुहोस्: Mana Poster App',
        meitei: '🚩 ঙসিগী অপুনবা পঞ্চাঙ্গ অমসুং রাশিফল ($locSamvatsaram)\n'
            '📅 তিথি: $locTithi ($locTithiEnd)\n'
            '⭐ থৌগল/নক্ষত্র: $locNakshatram (${panchangam.nakshatraPada} পদ)\n'
            '✨ অভিজিত মুহূৰ্ত্ত: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ রাহু কাল: ${panchangam.rahuKalam}\n\n'
            'ডাউনলোড তৌবীয়ু: Mana Poster App',
        mizo: '🚩 Vawiin Panchangam & Horoscope ($locSamvatsaram)\n'
            '📅 Tithi: $locTithi ($locTithiEnd)\n'
            '⭐ Nakshatra: $locNakshatram (Pada ${panchangam.nakshatraPada})\n'
            '✨ Abhijit Muhurtham: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ Rahu Kalam: ${panchangam.rahuKalam}\n\n'
            'Download rawh: Mana Poster App',
        kashmiri: '🚩 اَزُک شُبھ پنچانگ تہٕ راشِ پھل ($locSamvatsaram)\n'
            '📅 تِتھی: $locTithi ($locTithiEnd)\n'
            '⭐ نَکشَتر: $locNakshatram (${panchangam.nakshatraPada} پَد)\n'
            '✨ اَبھِجیٖت مُہوٗرتھ: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ راہوٗ کال: ${panchangam.rahuKalam}\n\n'
            'ڈاوٗنلوڈ کٔرِو: Mana Poster App',
        ladakhi: '🚩 དེ་རིང་གི་ལོ་ཐོ་དང་སྐར་རྩིས ($locSamvatsaram)\n'
            '📅 ཚེས་པ: $locTithi ($locTithiEnd)\n'
            '⭐ སྐར་མ: $locNakshatram (${panchangam.nakshatraPada} རྐང་པ)\n'
            '✨ དགེ་བའི་དུས: ${panchangam.abhijitMuhurtham}\n'
            '⚠️ ངན་པའི་དུས: ${panchangam.rahuKalam}\n\n'
            'ཕབ་ལེན་མཛོད: Mana Poster App',
      );

      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          files: [XFile(file.path)],
        ),
      );
    } catch (e) {
      debugPrint('Share error: $e');
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _promptFillHoroscope() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.strings.localized(
            telugu: 'దయచేసి ముందుగా మీ పుట్టిన తేదీ వివరాలను నమోదు చేయండి.',
            english: 'Please enter your birth details first to share horoscope.',
            hindi: 'कृपया कुंडली साझा करने के लिए पहले अपने जन्म विवरण दर्ज करें।',
            tamil: 'ஜாதகத்தைப் பகிர முதலில் உங்கள் பிறந்த விவரங்களை உள்ளிடவும்.',
            kannada: 'ಜಾತಕ ಹಂಚಿಕೊಳ್ಳಲು ದಯವಿಟ್ಟು ಮೊದಲು ನಿಮ್ಮ ಜನ್ಮ ವಿವರಗಳನ್ನು ನಮೂದಿಸಿ.',
            malayalam: 'ജാതകം പങ്കിടുന്നതിന് ദയവായി ആദ്യം നിങ്ങളുടെ ജനന വിവരങ്ങൾ നൽകുക.',
            marathi: 'कुंडली शेअर करण्यासाठी कृपया आधी तुमचे जन्म तपशील भरा.',
            gujarati: 'કુંડળી શેર કરવા માટે કૃપા કરીને પહેલા તમારી જન્મ વિગતો દાખલ કરો.',
            bengali: 'কুষ্ঠি শেয়ার করতে অনুগ্রহ করে প্রথমে আপনার জন্মের বিবরণ দিন।',
            punjabi: 'ਕੁੰਡਲੀ ਸਾਂਝੀ ਕਰਨ ਲਈ ਕਿਰਪਾ ਕਰਕੇ ਪਹਿਲਾਂ ਆਪਣੇ ਜਨਮ ਵੇਰਵੇ ਦਰਜ ਕਰੋ।',
            odia: 'ଜାତକ ସେୟାର କରିବା ପାଇଁ ଦୟାକରି ପ୍ରଥମେ ଆପଣଙ୍କ ଜନ୍ମ ବିବରଣୀ ପ୍ରବେଶ କରନ୍ତୁ।',
            assamese: 'কুণ্ডলী শ্বেয়াৰ কৰিবলৈ অনুগ্ৰহ কৰি প্ৰথমে আপোনাৰ জন্মৰ বিৱৰণ প্ৰৱেশ কৰক।',
            konkani: 'कुंडली शेअर करपाक उपकार करून पयलीं तुमची जल्माची म्हायती भरात.',
            nepali: 'कुण्डली सेयर गर्न कृपया पहिले आफ्नो जन्म विवरण भर्नुहोस्।',
            meitei: 'কুন্দলী শেয়র তৌনবগীদমক ইহান হান্না অদোমগী পোকপগী অকুপ্পা মরোলশিং ইবীয়ু।',
            mizo: 'Horoscope sem turin i piancham hriattirna pe hmasa rawh.',
            kashmiri: 'کُنڈلی شیر کَرنہٕ خٲطرٕ دؠو گوڈٕ پَنُن زَے پیٹھٕ پَتھ۔',
            ladakhi: 'སྐར་རྩིས་བགོ་བཤའ་བྱེད་པར་སྔོན་ལ་ཁྱེད་ཀྱི་སྐྱེས་ཚེས་གནས་ཚུལ་བཅུག',
          ),
        ),
        backgroundColor: const Color(0xFFF59E0B),
      ),
    );
  }

  Future<void> _shareJathakamWhatsApp(PersonalKundaliData kundali, UserBirthProfile? profile) async {
    if (_isSharing) return;
    final strings = context.strings;
    final locLagna = PanchangamAstronomicalTranslations.getRasi(context, kundali.lagnaIndex);
    final locRasi = PanchangamAstronomicalTranslations.getRasi(context, kundali.janmaRasiIndex);
    final locNakshatra = PanchangamAstronomicalTranslations.getNakshatram(context, kundali.janmaNakshatraIndex);
    final locPada = PanchangamLocalization.pada(context, kundali.nakshatraPada);
    final locMahaDasha = PanchangamAstronomicalTranslations.getDashaLord(context, kundali.runningMahaDashaLordIndex);
    final locAntarDasha = PanchangamAstronomicalTranslations.getDashaLord(context, kundali.runningAntarDashaLordIndex);
    final locHighlight = PanchangamLocalization.dailyHighlight(context, kundali.dailyAuspiciousScore);
    final locDevata = PanchangamLocalization.remedyDevata(context, kundali.remedyDevataIndex);
    final locName = (profile?.userName.trim().isNotEmpty ?? false) ? profile!.userName.trim() : locRasi;

    setState(() => _isSharing = true);

    try {
      final imageBytes = await _screenshotController.captureFromWidget(
        _buildJathakamStatusPosterCard(kundali, profile),
        delay: const Duration(milliseconds: 150),
        pixelRatio: 2.5,
      );

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/mana_jathakam_status.png');
      await file.writeAsBytes(imageBytes);

      final shareText = strings.localized(
        telugu: '🕉️ నా వైదిక జన్మ జాతకం & నేటి ఫలితం ($locName)\n'
            '🌟 లగ్నం: $locLagna | రాశి: $locRasi\n'
            '⭐ నక్షత్రం: $locNakshatra ($locPada)\n'
            '⏳ నడుస్తున్న మహాదశ: $locMahaDasha - $locAntarDasha\n'
            '✨ నేటి గ్రహబల సూచిక: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ఇష్ట దైవం: $locDevata\n\n'
            'మీ జాతకం తెలుసుకోండి: Mana Poster App',
        english: '🕉️ My Vedic Birth Horoscope & Daily Transit ($locName)\n'
            '🌟 Lagna: $locLagna | Rasi: $locRasi\n'
            '⭐ Nakshatra: $locNakshatra ($locPada)\n'
            '⏳ Running Mahadasha: $locMahaDasha - $locAntarDasha\n'
            '✨ Daily Planetary Index: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 Recommended Deity: $locDevata\n\n'
            'Know your horoscope: Mana Poster App',
        hindi: '🕉️ मेरी वैदिक जन्म कुंडली और आज का राशिफल ($locName)\n'
            '🌟 लग्न: $locLagna | राशि: $locRasi\n'
            '⭐ नक्षत्र: $locNakshatra ($locPada)\n'
            '⏳ वर्तमान महादशा: $locMahaDasha - $locAntarDasha\n'
            '✨ आज का ग्रहबल सूचकांक: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 इष्ट देव: $locDevata\n\n'
            'अपनी जन्म कुंडली जानें: Mana Poster App',
        tamil: '🕉️ எனது வேத ஜாதகம் & இன்றைய பலன் ($locName)\n'
            '🌟 லக்னம்: $locLagna | ராசி: $locRasi\n'
            '⭐ நட்சத்திரம்: $locNakshatra ($locPada)\n'
            '⏳ தற்போதைய மகாதிசை: $locMahaDasha - $locAntarDasha\n'
            '✨ இன்றைய கிரக பலன்: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 இஷ்ட தெய்வம்: $locDevata\n\n'
            'உங்கள் ஜாதகம் அறிய: Mana Poster App',
        kannada: '🕉️ ನನ್ನ ವೈದಿಕ ಜನ್ಮ ಕುಂಡಲಿ & ಇಂದಿನ ಫಲ ($locName)\n'
            '🌟 ಲಗ್ನ: $locLagna | ರಾಶಿ: $locRasi\n'
            '⭐ ನಕ್ಷತ್ರ: $locNakshatra ($locPada)\n'
            '⏳ ನಡೆಯುತ್ತಿರುವ ಮಹಾದಶಾ: $locMahaDasha - $locAntarDasha\n'
            '✨ ಇಂದಿನ ಗ್ರಹಬಲ ಸೂಚ್ಯಂಕ: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ಇಷ್ಟ ದೇವತೆ: $locDevata\n\n'
            'ನಿಮ್ಮ ಜಾತಕ ತಿಳಿಯಿರಿ: Mana Poster App',
        malayalam: '🕉️ എന്റെ വൈദിക ജാതകം & ഇന്നത്തെ ഫലം ($locName)\n'
            '🌟 ലഗ്നം: $locLagna | രാശി: $locRasi\n'
            '⭐ നക്ഷത്രം: $locNakshatra ($locPada)\n'
            '⏳ നിലവിലെ മഹാദശ: $locMahaDasha - $locAntarDasha\n'
            '✨ ഇന്നത്തെ ഗ്രഹബലം: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ഇഷ്ട ദൈവം: $locDevata\n\n'
            'നിങ്ങളുടെ ജാതകം അറിയുക: Mana Poster App',
        marathi: '🕉️ माझी वैदिक जन्मकुंडली आणि आजचे भविष्य ($locName)\n'
            '🌟 लग्न: $locLagna | राशी: $locRasi\n'
            '⭐ नक्षत्र: $locNakshatra ($locPada)\n'
            '⏳ सुरू असलेली महादशा: $locMahaDasha - $locAntarDasha\n'
            '✨ आजचा ग्रहबल निर्देशांक: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 इष्ट देवता: $locDevata\n\n'
            'आपली जन्मकुंडली जाणून घ्या: Mana Poster App',
        gujarati: '🕉️ મારી વૈદિક જન્મ કુંડળી અને આજનું રાશિફળ ($locName)\n'
            '🌟 લગ્ન: $locLagna | રાશિ: $locRasi\n'
            '⭐ નક્ષત્ર: $locNakshatra ($locPada)\n'
            '⏳ વર્તમાન મહાદશા: $locMahaDasha - $locAntarDasha\n'
            '✨ આજનો ગ્રહ બળ સૂચકાંક: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ઈષ્ટ દેવ: $locDevata\n\n'
            'તમારી કુંડળી જાણો: Mana Poster App',
        bengali: '🕉️ আমার বৈদিক জন্ম কুণ্ডলী ও আজকের রাশিফল ($locName)\n'
            '🌟 লগ্ন: $locLagna | রাশি: $locRasi\n'
            '⭐ নক্ষত্র: $locNakshatra ($locPada)\n'
            '⏳ বর্তমান মহাদশা: $locMahaDasha - $locAntarDasha\n'
            '✨ আজকের গ্রহ বল সূচক: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ইষ্ট দেবতা: $locDevata\n\n'
            'আপনার কুষ্ঠি জানুন: Mana Poster App',
        punjabi: '🕉️ ਮੇਰੀ ਵੈਦਿਕ ਜਨਮ ਕੁੰਡਲੀ ਅਤੇ ਅੱਜ ਦਾ ਰਾਸ਼ੀਫਲ ($locName)\n'
            '🌟 ਲਗਨ: $locLagna | ਰਾਸ਼ੀ: $locRasi\n'
            '⭐ ਨਕਸ਼ਤਰ: $locNakshatra ($locPada)\n'
            '⏳ ਚੱਲ ਰਹੀ ਮਹਾਦਸ਼ਾ: $locMahaDasha - $locAntarDasha\n'
            '✨ ਅੱਜ ਦਾ ਗ੍ਰਹਿ ਬਲ: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ਇਸ਼ਟ ਦੇਵਤਾ: $locDevata\n\n'
            'ਆਪਣੀ ਕੁੰਡਲੀ ਜਾਣੋ: Mana Poster App',
        odia: '🕉️ ମୋର ବୈଦିକ ଜନ୍ମ କୁଣ୍ଡଳୀ ଓ ଆଜିର ରାଶିଫଳ ($locName)\n'
            '🌟 ଲଗ୍ନ: $locLagna | ରାଶି: $locRasi\n'
            '⭐ ନକ୍ଷତ୍ର: $locNakshatra ($locPada)\n'
            '⏳ ଚାଲୁଥିବା ମହାଦଶା: $locMahaDasha - $locAntarDasha\n'
            '✨ ଆଜିର ଗ୍ରହବଳ ସୂଚକାଙ୍କ: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ଇଷ୍ଟ ଦେବତା: $locDevata\n\n'
            'ଆପଣଙ୍କ ଜାତକ ଜାଣନ୍ତୁ: Mana Poster App',
        assamese: '🕉️ মোৰ বৈদিক জন্ম কুণ্ডলী আৰু আজিৰ ৰাশিফল ($locName)\n'
            '🌟 লগ্ন: $locLagna | ৰাশি: $locRasi\n'
            '⭐ নক্ষত্ৰ: $locNakshatra ($locPada)\n'
            '⏳ বৰ্তমানৰ মহাদশা: $locMahaDasha - $locAntarDasha\n'
            '✨ আজিৰ গ্ৰহবল সূচক: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ইষ্ট দেৱতা: $locDevata\n\n'
            'আপোনাৰ জন্ম কুণ্ডলী জানক: Mana Poster App',
        konkani: '🕉️ म्हजी वैदीक जल्मकुंडली आनी आयचें भविष्य ($locName)\n'
            '🌟 लग्न: $locLagna | राशी: $locRasi\n'
            '⭐ नक्षत्र: $locNakshatra ($locPada)\n'
            '⏳ सद्याची महादशा: $locMahaDasha - $locAntarDasha\n'
            '✨ आयचो ग्रहबळ निर्देशांक: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ईश्ट देवता: $locDevata\n\n'
            'तुमची कुंडली जाणून घेयात: Mana Poster App',
        nepali: '🕉️ मेरो वैदिक जन्म कुण्डली र आजको राशिफल ($locName)\n'
            '🌟 लग्न: $locLagna | राशि: $locRasi\n'
            '⭐ नक्षत्र: $locNakshatra ($locPada)\n'
            '⏳ वर्तमान महादशा: $locMahaDasha - $locAntarDasha\n'
            '✨ आजको ग्रहबल सूचकांक: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 इष्ट देव: $locDevata\n\n'
            'आफ्नो कुण्डली जान्नुहोस्: Mana Poster App',
        meitei: '🕉️ ঐগী বৈদিক পোকপগী কুন্দলী অমসুং ঙসিগী ফল ($locName)\n'
            '🌟 লগ্ন: $locLagna | রাসি: $locRasi\n'
            '⭐ থৌগল: $locNakshatra ($locPada)\n'
            '⏳ হৌজিক চত্থরিবা মহাদসা: $locMahaDasha - $locAntarDasha\n'
            '✨ ঙসিগী গ্রহগী শক্তি: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 লাইনিংবা লাই: $locDevata\n\n'
            'অদোমগী কুন্দলী খঙবীয়ু: Mana Poster App',
        mizo: '🕉️ Ka Vedic Piancham Kundali leh Vawiin Thilthleng ($locName)\n'
            '🌟 Lagna: $locLagna | Rasi: $locRasi\n'
            '⭐ Nakshatra: $locNakshatra ($locPada)\n'
            '⏳ Mahadasha: $locMahaDasha - $locAntarDasha\n'
            '✨ Planetary Index: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 Pathian biak tur: $locDevata\n\n'
            'I horoscope hre rawh: Mana Poster App',
        kashmiri: '🕉️ مےٲنسی وےٚدِک زَنم کُنڈلی تہٕ اَزُک پھل ($locName)\n'
            '🌟 لَگن: $locLagna | راشِ: $locRasi\n'
            '⭐ نَکشَتر: $locNakshatra ($locPada)\n'
            '⏳ مَہادَشا: $locMahaDasha - $locAntarDasha\n'
            '✨ سِتارَن ہُنٛد اَزُک زوٗر: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 دؠووتَہ: $locDevata\n\n'
            'پَنُن جَنٛم کُنڈلی زٲنِو: Mana Poster App',
        ladakhi: '🕉️ ངའི་སྐར་རྩིས་ལོ་ཐོ་དང་དེ་རིང་གི་ལྟས ($locName)\n'
            '🌟 ལགྣ: $locLagna | རཱཤི: $locRasi\n'
            '⭐ སྐར་མ: $locNakshatra ($locPada)\n'
            '⏳ དུས་སྐོར: $locMahaDasha - $locAntarDasha\n'
            '✨ གཟའ་སྐར་སྟོབས: ${kundali.dailyAuspiciousScore}% ($locHighlight)\n'
            '🙏 ཡི་དམ: $locDevata\n\n'
            'ཁྱེད་རང་གི་ཚེ་རབས་ཤེས་པར་མཛོད: Mana Poster App',
      );

      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          files: [XFile(file.path)],
        ),
      );
    } catch (e) {
      debugPrint('Error sharing Jathakam poster: $e');
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  Future<void> _shareRasiPhalamWhatsApp() async {
    if (_isSharing || _allRasiPhalalu.isEmpty) return;
    final rasi = _allRasiPhalalu[_selectedRasiIndex];
    final strings = context.strings;
    final locRasiName = PanchangamAstronomicalTranslations.getRasi(context, rasi.rasiIndex);
    final locOverview = PanchangamLocalization.generalOverview(context, rasi.houseCategory);
    final locCareer = PanchangamLocalization.careerWork(context, rasi.houseCategory);
    final locLuckyColor = PanchangamLocalization.luckyColor(context, rasi.luckyColorIndex);
    final locLuckyDirection = PanchangamLocalization.favorableDirection(context, rasi.favorableDirectionIndex);
    final locDevata = PanchangamLocalization.remedyDevata(context, rasi.remedyDevataIndex);

    setState(() => _isSharing = true);

    try {
      final imageBytes = await _screenshotController.captureFromWidget(
        _buildRasiPhalamStatusPosterCard(rasi),
        delay: const Duration(milliseconds: 150),
        pixelRatio: 2.5,
      );

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/mana_rasiphalam_status.png');
      await file.writeAsBytes(imageBytes);

      final shareText = strings.localized(
        telugu: '✨ నేటి రాశి ఫలాలు: ${rasi.symbol} $locRasiName\n'
            '📜 గోచారం: $locOverview\n'
            '💼 కెరీర్ & ఉద్యోగం: $locCareer\n'
            '🎨 అదృష్ట రంగు: $locLuckyColor | 🧭 దిశ: $locLuckyDirection\n'
            '🪔 ఇష్ట దైవారాధన: $locDevata\n\n'
            'డౌన్‌లోడ్ చేయండి: Mana Poster App',
        english: '✨ Daily Horoscope: ${rasi.symbol} $locRasiName\n'
            '📜 Overview: $locOverview\n'
            '💼 Career & Work: $locCareer\n'
            '🎨 Lucky Color: $locLuckyColor | 🧭 Direction: $locLuckyDirection\n'
            '🪔 Daily Prayer: $locDevata\n\n'
            'Download: Mana Poster App',
        hindi: '✨ आज का राशिफल: ${rasi.symbol} $locRasiName\n'
            '📜 फलादेश: $locOverview\n'
            '💼 करियर और कार्य: $locCareer\n'
            '🎨 शुभ रंग: $locLuckyColor | 🧭 दिशा: $locLuckyDirection\n'
            '🪔 इष्ट देव पूजा: $locDevata\n\n'
            'डाउनलोड करें: Mana Poster App',
        tamil: '✨ இன்றைய ராசி பலன்: ${rasi.symbol} $locRasiName\n'
            '📜 பொதுப் பலன்: $locOverview\n'
            '💼 தொழில் & பணி: $locCareer\n'
            '🎨 அதிர்ஷ்ட நிறம்: $locLuckyColor | 🧭 திசை: $locLuckyDirection\n'
            '🪔 வழிபட வேண்டிய தெய்வம்: $locDevata\n\n'
            'பதிவிறக்கம் செய்யுங்கள்: Mana Poster App',
        kannada: '✨ ಇಂದಿನ ರಾಶಿ ಫಲ: ${rasi.symbol} $locRasiName\n'
            '📜 ಸಾಮಾನ್ಯ ಫಲ: $locOverview\n'
            '💼 ವೃತ್ತಿ ಮತ್ತು ಕೆಲಸ: $locCareer\n'
            '🎨 ಅದೃಷ್ಟ ಬಣ್ಣ: $locLuckyColor | 🧭 ದಿಕ್ಕು: $locLuckyDirection\n'
            '🪔 ನಿತ್ಯ ಪ್ರಾರ್ಥನೆ: $locDevata\n\n'
            'ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ: Mana Poster App',
        malayalam: '✨ ഇന്നത്തെ രാശിഫലം: ${rasi.symbol} $locRasiName\n'
            '📜 പൊതുഫലം: $locOverview\n'
            '💼 കരിയർ & ജോലി: $locCareer\n'
            '🎨 ഭാഗ്യനിറം: $locLuckyColor | 🧭 ദിശ: $locLuckyDirection\n'
            '🪔 പ്രാർത്ഥന: $locDevata\n\n'
            'ഡൗൺലോഡ് ചെയ്യുക: Mana Poster App',
        marathi: '✨ आजचे राशीभविष्य: ${rasi.symbol} $locRasiName\n'
            '📜 सर्वसाधारण फळ: $locOverview\n'
            '💼 करिअर आणि काम: $locCareer\n'
            '🎨 भाग्यवान रंग: $locLuckyColor | 🧭 दिशा: $locLuckyDirection\n'
            '🪔 इष्ट देव प्रार्थना: $locDevata\n\n'
            'डाउनलोड करा: Mana Poster App',
        gujarati: '✨ આજનું રાશિફળ: ${rasi.symbol} $locRasiName\n'
            '📜 રાશિફળ: $locOverview\n'
            '💼 કારકિર્દી અને કામ: $locCareer\n'
            '🎨 શુભ રંગ: $locLuckyColor | 🧭 દિશા: $locLuckyDirection\n'
            '🪔 ઈષ્ટ દેવ પૂજા: $locDevata\n\n'
            'ડાઉનલોડ કરો: Mana Poster App',
        bengali: '✨ আজকের রাশিফল: ${rasi.symbol} $locRasiName\n'
            '📜 বিবরণ: $locOverview\n'
            '💼 কর্মজীবন ও কাজ: $locCareer\n'
            '🎨 শুভ রঙ: $locLuckyColor | 🧭 দিক: $locLuckyDirection\n'
            '🪔 প্রার্থনা: $locDevata\n\n'
            'ডাউনলোড করুন: Mana Poster App',
        punjabi: '✨ ਅੱਜ ਦਾ ਰਾਸ਼ੀਫਲ: ${rasi.symbol} $locRasiName\n'
            '📜 ਫਲਾਦੇਸ਼: $locOverview\n'
            '💼 ਕੈਰੀਅਰ ਅਤੇ ਕੰਮ: $locCareer\n'
            '🎨 ਖੁਸ਼ਕਿਸਮਤ ਰੰਗ: $locLuckyColor | 🧭 ਦਿਸ਼ਾ: $locLuckyDirection\n'
            '🪔 ਰੋਜ਼ਾਨਾ ਪ੍ਰਾਰਥਨਾ: $locDevata\n\n'
            'ਡਾਊਨਲੋਡ ਕਰੋ: Mana Poster App',
        odia: '✨ ଆଜିର ରାଶିଫଳ: ${rasi.symbol} $locRasiName\n'
            '📜 ସାଧାରଣ ଫଳ: $locOverview\n'
            '💼 କ୍ୟାରିୟର ଓ କାର୍ଯ୍ୟ: $locCareer\n'
            '🎨 ଶୁଭ ରଙ୍ଗ: $locLuckyColor | 🧭 ଦିଗ: $locLuckyDirection\n'
            '🪔 ଇଷ୍ଟ ଦେବ ପ୍ରାର୍ଥନା: $locDevata\n\n'
            'ଡାଉନଲୋଡ୍ କରନ୍ତୁ: Mana Poster App',
        assamese: '✨ আজিৰ ৰাশিফল: ${rasi.symbol} $locRasiName\n'
            '📜 ফলাফল: $locOverview\n'
            '💼 কেৰিয়াৰ আৰু কাম: $locCareer\n'
            '🎨 শুভ ৰং: $locLuckyColor | 🧭 দিশ: $locLuckyDirection\n'
            '🪔 দৈনিক প্ৰাৰ্থনা: $locDevata\n\n'
            'ডাউনলোড কৰক: Mana Poster App',
        konkani: '✨ आयचें राशीभविष्य: ${rasi.symbol} $locRasiName\n'
            '📜 फळादेश: $locOverview\n'
            '💼 करिअर आनी काम: $locCareer\n'
            '🎨 भाग्यवान रंग: $locLuckyColor | 🧭 दिशा: $locLuckyDirection\n'
            '🪔 नित्य प्रार्थना: $locDevata\n\n'
            'डाऊनलोड करात: Mana Poster App',
        nepali: '✨ आजको राशिफल: ${rasi.symbol} $locRasiName\n'
            '📜 फलादेश: $locOverview\n'
            '💼 करियर र कार्य: $locCareer\n'
            '🎨 शुभ रंग: $locLuckyColor | 🧭 दिशा: $locLuckyDirection\n'
            '🪔 नित्य प्रार्थना: $locDevata\n\n'
            'डाउनलोड गर्नुहोस्: Mana Poster App',
        meitei: '✨ ঙসিগী রাশিফল: ${rasi.symbol} $locRasiName\n'
            '📜 ফল: $locOverview\n'
            '💼 থবক অমসুং ক্যেরিয়র: $locCareer\n'
            '🎨 লাইবক ফবা মচু: $locLuckyColor | 🧭 নাকল: $locLuckyDirection\n'
            '🪔 লোয়শিনবা লাইনিং: $locDevata\n\n'
            'ডাউনলোড তৌবীয়ু: Mana Poster App',
        mizo: '✨ Vawiin Horoscope: ${rasi.symbol} $locRasiName\n'
            '📜 Thilthleng tur: $locOverview\n'
            '💼 Hna & Eizawnna: $locCareer\n'
            '🎨 Vanneihna rawng: $locLuckyColor | 🧭 Hmun: $locLuckyDirection\n'
            '🪔 Tawngtai: $locDevata\n\n'
            'Download rawh: Mana Poster App',
        kashmiri: '✨ اَزُک راشِ پھل: ${rasi.symbol} $locRasiName\n'
            '📜 حالات: $locOverview\n'
            '💼 روزگار تہٕ کٲم: $locCareer\n'
            '🎨 جان رَنٛگ: $locLuckyColor | 🧭 دِشا: $locLuckyDirection\n'
            '🪔 دُعا: $locDevata\n\n'
            'ڈاوٗنلوڈ کٔرِو: Mana Poster App',
        ladakhi: '✨ དེ་རིང་གི་སྐར་རྩིས: ${rasi.symbol} $locRasiName\n'
            '📜 གནས་བབས: $locOverview\n'
            '💼 ལས་ཀ: $locCareer\n'
            '🎨 བཀྲ་ཤིས་པའི་ཚོན: $locLuckyColor | 🧭 ཕྱོགས: $locLuckyDirection\n'
            '🪔 སྨོན་ལམ: $locDevata\n\n'
            'ཕབ་ལེན་མཛོད: Mana Poster App',
      );

      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          files: [XFile(file.path)],
        ),
      );
    } catch (e) {
      debugPrint('Error sharing Rasi Phalam poster: $e');
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;

    return Scaffold(
      backgroundColor: const Color(0xFF0B132B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131E3A),
        elevation: 0,
        leading: const AppScreenBackButton(),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            context.strings.localized(
              telugu: 'శుభ పంచాంగం & జాతకం',
              english: 'Daily Panchangam & Horoscope',
              hindi: 'दैनिक पंचांग और राशिफल',
              tamil: 'தினசரி பஞ்சாங்கம் & ராசி பலன்கள்',
              kannada: 'ದೈನಂದಿನ ಪಂಚಾಂಗ ಮತ್ತು ರಾಶಿ ಫಲಗಳು',
              malayalam: 'ദിന പഞ്ചാംഗവും രാശിഫലവും',
              marathi: 'दैनिक पंचांग आणि राशी भविष्य',
              gujarati: 'દૈનિક પંચાંગ અને રાશિફળ',
              bengali: 'দৈনিক পঞ্চাঙ্গ ও রাশিফল',
              punjabi: 'ਰੋਜ਼ਾਨਾ ਪੰਚਾਂਗ ਅਤੇ ਰਾਸ਼ੀਫਲ',
              odia: 'ଦୈନିକ ପଞ୍ଚାଙ୍ଗ ଓ ରାଶିଫଳ',
              assamese: 'দৈনিক পঞ্চাঙ্গ আৰু ৰাশিফল',
              konkani: 'दीसपटी पंचांग आनी राशीभविष्य',
              nepali: 'दैनिक पञ्चाङ्ग र राशिफल',
              meitei: 'নোংমগী পনচাং অমসুং রাসিফল',
              mizo: 'Ni tin Panchangam leh Horoscope',
              kashmiri: 'پرٛؠتھ دۄہُک پنچانگ تہٕ راشِ پھل',
              ladakhi: 'ཉིན་རེའི་ལོ་ཐོ་དང་སྐར་རྩིས',
            ),
            style: const TextStyle(
              color: Color(0xFFF59E0B),
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isAudioPlaying ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: _isAudioPlaying ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8),
              size: 22,
            ),
            tooltip: _isAudioPlaying
                ? PanchangamLocalization.audioMuteTooltip(context)
                : PanchangamLocalization.audioPlayTooltip(context),
            onPressed: _toggleAudio,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              onTap: _showLocationPicker,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.7)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _isFetchingLocation
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF59E0B)),
                          )
                        : const Icon(Icons.location_on, color: Color(0xFFF59E0B), size: 14),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 105),
                      child: Text(
                        _selectedLocation?.nameTelugu ?? PanchangamLocalization.selectLocation(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Column(
            children: [
              // Date selector row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, color: Color(0xFFF59E0B)),
                      onPressed: () => _changeDate(-1),
                      tooltip: PanchangamLocalization.yesterday(context),
                    ),
                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isToday ? const Color(0xFFF59E0B) : const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFF59E0B)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: isToday ? Colors.black : const Color(0xFFF59E0B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isToday
                                  ? '${PanchangamLocalization.today(context)}${_panchangam != null ? " (${PanchangamLocalization.vaaramValue(context, _panchangam!.weekdayIndex)})" : ""}'
                                  : '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year}${_panchangam != null ? " (${PanchangamLocalization.vaaramValue(context, _panchangam!.weekdayIndex)})" : ""}',
                              style: TextStyle(
                                color: isToday ? Colors.black : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, color: Color(0xFFF59E0B)),
                      onPressed: () => _changeDate(1),
                      tooltip: PanchangamLocalization.tomorrow(context),
                    ),
                  ],
                ),
              ),

              // Tab Bar
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                indicatorColor: const Color(0xFFF59E0B),
                indicatorWeight: 3,
                labelColor: const Color(0xFFF59E0B),
                unselectedLabelColor: const Color(0xFF94A3B8),
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                tabs: [
                  Tab(
                    text: context.strings.localized(
                      telugu: '🪔 పంచాంగం',
                      english: 'Panchangam',
                      hindi: 'पंचांग',
                      tamil: 'பஞ்சாங்கம்',
                      kannada: 'ಪಂಚಾಂಗ',
                      malayalam: 'പഞ്ചാംഗം',
                      marathi: 'पंचांग',
                      gujarati: 'પંચાંગ',
                      bengali: 'পঞ্চাঙ্গ',
                      punjabi: 'ਪੰਚਾਂਗ',
                      odia: 'ପଞ୍ଚାଙ୍ଗ',
                      assamese: 'পঞ্চাঙ্গ',
                      konkani: 'पंचांग',
                      nepali: 'पञ्चाङ्ग',
                      meitei: 'পনচাং',
                      mizo: 'Panchangam',
                      kashmiri: 'پنچانگ',
                      ladakhi: 'ལོ་ཐོ',
                    ),
                  ),
                  Tab(
                    text: context.strings.localized(
                      telugu: '🔮 నా జాతకం',
                      english: 'My Horoscope',
                      hindi: 'मेरी कुंडली',
                      tamil: 'என் ஜாதகம்',
                      kannada: 'ನನ್ನ ಜಾತಕ',
                      malayalam: 'എന്റെ ജാതകം',
                      marathi: 'माझी कुंडली',
                      gujarati: 'મારી કુંડળી',
                      bengali: 'আমার কুণ্ডলী',
                      punjabi: 'ਮੇਰੀ ਕੁੰਡਲੀ',
                      odia: 'ମୋର କୁଣ୍ଡଳୀ',
                      assamese: 'মোৰ কুণ্ডলী',
                      konkani: 'म्हाजी कुंडली',
                      nepali: 'मेरो कुण्डली',
                      meitei: 'ঐগী কুন্দলি',
                      mizo: 'Ka Horoscope',
                      kashmiri: 'مےٚ پَنُن کُنڈلی',
                      ladakhi: 'ངའི་སྐར་རྩིས',
                    ),
                  ),
                  Tab(
                    text: context.strings.localized(
                      telugu: '♈ రాశి ఫలాలు',
                      english: 'Rasi Phalalu',
                      hindi: 'राशिफल',
                      tamil: 'ராசி பலன்கள்',
                      kannada: 'ರಾಶಿ ಫಲಗಳು',
                      malayalam: 'രാശിഫലം',
                      marathi: 'राशी भविष्य',
                      gujarati: 'રાશિફળ',
                      bengali: 'রাশিফল',
                      punjabi: 'ਰਾਸ਼ੀਫਲ',
                      odia: 'ରାଶିଫଳ',
                      assamese: 'ৰাশিফল',
                      konkani: 'राशीभविष्य',
                      nepali: 'राशिफल',
                      meitei: 'রাসিফল',
                      mizo: 'Horoscope',
                      kashmiri: 'راشِ پھل',
                      ladakhi: 'སྐར་རྩིས',
                    ),
                  ),
                  Tab(
                    text: context.strings.localized(
                      telugu: '🗓️ పండగలు',
                      english: 'Festivals',
                      hindi: 'त्यौहार',
                      tamil: 'பண்டிகைகள்',
                      kannada: 'ಹಬ್ಬಗಳು',
                      malayalam: 'ഉത്സവങ്ങൾ',
                      marathi: 'सण',
                      gujarati: 'તહેવારો',
                      bengali: 'উৎসব',
                      punjabi: 'ਤਿਉਹਾਰ',
                      odia: 'ପର୍ବପର୍ବାଣି',
                      assamese: 'উৎসৱ',
                      konkani: 'उत्सव',
                      nepali: 'चाडपर्व',
                      meitei: 'কুহ্মৈ',
                      mizo: 'Kûtte',
                      kashmiri: 'تہوار',
                      ladakhi: 'དུས་ཆེན',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: (_selectedLocation == null || _panchangam == null)
          ? _buildLocationPromptView()
          : TabBarView(
              controller: _tabController,
              children: [
                _buildPanchangamTab(),
                PersonalHoroscopeViewWidget(
                  targetDate: _selectedDate,
                  onProfileUpdated: () {
                    _loadSavedHoroscopeProfile();
                    setState(() {});
                  },
                  onDataCalculated: (profile, data) {
                    setState(() {
                      _userBirthProfile = profile;
                      _userKundaliData = data;
                    });
                  },
                  onShareRequested: (kundali, profile) {
                    _triggerShareFlow(() => _shareJathakamWhatsApp(kundali, profile));
                  },
                ),
                _buildRasiPhalaluTab(),
                _buildFestivalsTab(),
              ],
            ),
      bottomNavigationBar: (_selectedLocation == null || _panchangam == null) ? null : _buildBottomShareBar(),
    );
  }

  // --- TAB 1: PANCHANGAM ---
  Widget _buildPanchangamTab() {
    final panchangam = _panchangam;
    final selectedLocation = _selectedLocation;
    if (panchangam == null || selectedLocation == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Divine Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, color: Color(0xFFF59E0B), size: 13),
                      const SizedBox(width: 4),
                      Text(
                        PanchangamLocalization.locationName(context, selectedLocation),
                        style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Text(
                  PanchangamLocalization.samvatsaram(context, panchangam.samvatsaraIndex),
                  style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  '${PanchangamLocalization.ayanam(context, panchangam.isUttarayanam)} • ${PanchangamLocalization.ruthu(context, panchangam.ruthuIndex)}',
                  style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${PanchangamLocalization.masam(context, panchangam.masamIndex)} • ${PanchangamLocalization.paksham(context, panchangam.isShukla)}',
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                ),
                const SizedBox(height: 12),
                const Divider(color: Color(0xFF334155)),
                const SizedBox(height: 8),

                // Sun rise & Sun set
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSunPill(
                      Icons.wb_sunny_rounded,
                      context.strings.localized(
                        telugu: 'సూర్యోదయం',
                        english: 'Sunrise',
                        hindi: 'सूर्योदय',
                        tamil: 'சூரிய உதயம்',
                        kannada: 'ಸೂರ್ಯೋದಯ',
                        malayalam: 'സൂര്യോദയം',
                        marathi: 'सूर्योदय',
                        gujarati: 'સૂર્યોદય',
                        bengali: 'সূর্যোদয়',
                        punjabi: 'ਸੂਰਜ ਚੜ੍ਹਨਾ',
                        odia: 'ସୂର୍ଯ୍ୟୋଦୟ',
                        assamese: 'সূৰ্যোদয়',
                        konkani: 'सूर्योदय',
                        nepali: 'सूर्योदय',
                        meitei: 'নুমিত থোকপা',
                        mizo: 'Ni chhuah',
                        kashmiri: 'نؠبَر خَتون',
                        ladakhi: 'ཉི་མ་ཤར་བ',
                      ),
                      panchangam.sunriseTime,
                      const Color(0xFFF59E0B),
                    ),
                    Container(height: 32, width: 1, color: const Color(0xFF334155)),
                    _buildSunPill(
                      Icons.nightlight_round,
                      context.strings.localized(
                        telugu: 'సూర్యాస్తమయం',
                        english: 'Sunset',
                        hindi: 'सूर्यास्त',
                        tamil: 'சூரிய அஸ்தமனம்',
                        kannada: 'ಸೂರ್ಯಾಸ್ತ',
                        malayalam: 'സൂര്യാസ്തമയം',
                        marathi: 'सूर्यास्त',
                        gujarati: 'સૂર્યાસ્ત',
                        bengali: 'সূর্যাস্ত',
                        punjabi: 'ਸੂਰਜ ਡੁੱਬਣਾ',
                        odia: 'ସୂର୍ଯ୍ୟାସ୍ତ',
                        assamese: 'সূৰ্যাস্ত',
                        konkani: 'सूर्यास्त',
                        nepali: 'सूर्यास्त',
                        meitei: 'নুমিত তাবা',
                        mizo: 'Ni tlâk',
                        kashmiri: 'نؠبَر گرٛۆسن',
                        ladakhi: 'ཉི་མ་ནུབ་པ',
                      ),
                      panchangam.sunsetTime,
                      const Color(0xFF38BDF8),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Primary Panchanga Angas Card
          _buildSectionHeader(
            context.strings.localized(
              telugu: '✨ ప్రధాన పంచాంగ అంగాలు',
              english: 'Core Panchangam Elements',
              hindi: 'मुख्य पंचांग तत्व',
              tamil: 'முக்கிய பஞ்சாங்க அங்கங்கள்',
              kannada: 'ಮುಖ್ಯ ಪಂಚಾಂಗ ಅಂಗಗಳು',
              malayalam: 'പ്രധാന പഞ്ചാംഗ ഘടകങ്ങൾ',
              marathi: 'मुख्य पंचांग घटक',
              gujarati: 'મુખ્ય પંચાંગ ઘટકો',
              bengali: 'প্রধান পঞ্চাঙ্গ উপাদান',
              punjabi: 'ਮੁੱਖ ਪੰਚਾਂਗ ਅੰਗ',
              odia: 'ପ୍ରମୁଖ ପଞ୍ଚାଙ୍ଗ ଅଙ୍ଗ',
              assamese: 'মুখ্য পঞ্চাঙ্গ অঙ্গ',
              konkani: 'मुखेल पंचांग घटक',
              nepali: 'प्रमुख पञ्चाङ्ग अङ्ग',
              meitei: 'মরুওইবা পনচাং শরুকশিং',
              mizo: 'Panchangam bung hrangte',
              kashmiri: 'اَہَم پنچانگ عُنصَر',
              ladakhi: 'ལོ་ཐོའི་གཙོ་བོའི་ཆ་ཤས',
            ),
          ),
          const SizedBox(height: 8),

          _buildAngaRow(
            PanchangamLocalization.tithi(context),
            PanchangamLocalization.tithiValue(context, panchangam.tithiIndex),
            PanchangamLocalization.formatEndTime(
              context,
              time: panchangam.tithiEndDateTime,
              isNextDaySunrise: panchangam.isTithiNextDaySunrise,
              isTomorrow: panchangam.isTithiTomorrow,
              fallback: panchangam.tithiEndTime,
            ),
          ),
          _buildAngaRow(
            PanchangamLocalization.nakshatram(context),
            '${PanchangamLocalization.nakshatramValue(context, panchangam.nakshatraIndex)} (${PanchangamLocalization.pada(context, panchangam.nakshatraPada)})',
            PanchangamLocalization.formatEndTime(
              context,
              time: panchangam.nakshatraEndDateTime,
              isNextDaySunrise: panchangam.isNakshatraNextDaySunrise,
              isTomorrow: panchangam.isNakshatraTomorrow,
              fallback: panchangam.nakshatraEndTime,
            ),
          ),
          _buildAngaRow(PanchangamLocalization.yogam(context), PanchangamLocalization.yogamValue(context, panchangam.yogaIndex), null),
          _buildAngaRow(PanchangamLocalization.karanam(context), PanchangamLocalization.karanamValue(context, panchangam.karanaIndex), null),
          _buildAngaRow(PanchangamLocalization.vaaram(context), PanchangamLocalization.vaaramValue(context, panchangam.weekdayIndex), null),

          const SizedBox(height: 16),

          // Auspicious Timings Card (Emerald Green)
          _buildTimingCard(
            title: context.strings.localized(
              telugu: '🟢 శుభ సమయాలు (Auspicious Timings)',
              english: 'Auspicious Timings',
              hindi: 'शुभ समय',
              tamil: 'சுப நேரங்கள்',
              kannada: 'ಶುಭ ಸಮಯಗಳು',
              malayalam: 'ശുഭ സമയങ്ങൾ',
              marathi: 'शुभ वेळ',
              gujarati: 'શુભ સમય',
              bengali: 'শুভ সময়',
              punjabi: 'ਸ਼ੁਭ ਸਮਾਂ',
              odia: 'ଶୁଭ ସମୟ',
              assamese: 'শুভ সময়',
              konkani: 'शुभ वेळ',
              nepali: 'शुभ समय',
              meitei: 'অফবা মতম',
              mizo: 'Huna duhawmte',
              kashmiri: 'جان وَقٕت',
              ladakhi: 'བཟང་པོའི་དུས',
            ),
            borderColor: const Color(0xFF10B981),
            bgColor: const Color(0xFF064E3B).withValues(alpha: 0.3),
            items: [
              (PanchangamLocalization.abhijitMuhurtham(context), panchangam.abhijitMuhurtham, true),
              (PanchangamLocalization.amritaKalam(context), panchangam.amritaKalam, false),
              (PanchangamLocalization.brahmaMuhurtham(context), panchangam.brahmaMuhurtham, false),
            ],
          ),

          const SizedBox(height: 16),

          // Inauspicious Timings Card (Coral Red)
          _buildTimingCard(
            title: context.strings.localized(
              telugu: '🔴 అశుభ సమయాలు (Inauspicious Timings)',
              english: 'Inauspicious Timings',
              hindi: 'अशुभ समय',
              tamil: 'அசுப நேரங்கள்',
              kannada: 'ಅಶುಭ ಸಮಯಗಳು',
              malayalam: 'അശുഭ സമയങ്ങൾ',
              marathi: 'अशुभ वेळ',
              gujarati: 'અશુભ સમય',
              bengali: 'অশুভ সময়',
              punjabi: 'ਅਸ਼ੁਭ ਸਮਾਂ',
              odia: 'ଅଶୁଭ ସମୟ',
              assamese: 'অশুভ সময়',
              konkani: 'अशुभ वेळ',
              nepali: 'अशुभ समय',
              meitei: 'ফত্তবা মতম',
              mizo: 'Huna ṭhalo te',
              kashmiri: 'خراب وَقٕت',
              ladakhi: 'ངན་པའི་དུས',
            ),
            borderColor: const Color(0xFFEF4444),
            bgColor: const Color(0xFF7F1D1D).withValues(alpha: 0.25),
            items: [
              (PanchangamLocalization.rahuKalam(context), panchangam.rahuKalam, true),
              (PanchangamLocalization.yamagandam(context), panchangam.yamagandam, false),
              (PanchangamLocalization.gulikaKalam(context), panchangam.gulikaKalam, false),
              (PanchangamLocalization.durmuhurtham(context), panchangam.durmuhurtham, false),
              (PanchangamLocalization.varjyam(context), panchangam.varjyam, false),
            ],
          ),
          const SizedBox(height: 16),
          // Legal Safety Disclaimer Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.gavel_rounded, color: Color(0xFF94A3B8), size: 15),
                    const SizedBox(width: 6),
                    Text(
                      PanchangamLocalization.legalDisclaimerTitle(context),
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  PanchangamLocalization.horoscopeLegalDisclaimer(context),
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 2: RASI PHALALU ---
  Widget _buildRasiPhalaluTab() {
    if (_allRasiPhalalu.isEmpty) return const SizedBox();
    final rasi = _allRasiPhalalu[_selectedRasiIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 12 Rasi Selector Horizontal Row
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _allRasiPhalalu.length,
              itemBuilder: (context, idx) {
                final r = _allRasiPhalalu[idx];
                final isSelected = idx == _selectedRasiIndex;

                return GestureDetector(
                  onTap: () => _saveRasi(idx),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? Colors.white : const Color(0xFF334155),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(r.symbol, style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 2),
                        Text(
                          PanchangamAstronomicalTranslations.getRasi(context, r.rasiIndex),
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Chandrashtamam Warning Badge
          if (rasi.isChandrashtamam)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF7F1D1D),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEF4444), width: 1.5),
              ),
              child: Row(
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.strings.localized(
                            telugu: 'చంద్రాష్టమ హెచ్చరిక (జాగ్రత్త సమయం)',
                            english: 'Chandrashtama Alert',
                            hindi: 'चंद्राष्टम चेतावनी',
                            tamil: 'சந்திராஷ்டம எச்சரிக்கை',
                            kannada: 'ಚಂದ್ರಾಷ್ಟಮ ಎಚ್ಚರಿಕೆ',
                            malayalam: 'ചന്ദ്രാഷ്ടമ മുന്നറിയിപ്പ്',
                            marathi: 'चंद्राष्टम इशारा',
                            gujarati: 'ચંદ્રાષ્ટમ ચેતવણી',
                            bengali: 'চন্দ্রাষ্টম সতর্কতা',
                            punjabi: 'ਚੰਦਰਾਸ਼ਟਮ ਚਿਤਾਵਨੀ',
                            odia: 'ଚନ୍ଦ୍ରାଷ୍ଟମ ସତର୍କତା',
                            assamese: 'চন্দ্ৰাষ্টম সতৰ্কতা',
                            konkani: 'चंद्राष्टम शिटकावणी',
                            nepali: 'चन्द्राष्टम चेतावनी',
                            meitei: 'চন্দরাষ্টম চেকশিনৱা',
                            mizo: 'Chandrashtama Hriattirna',
                            kashmiri: 'چندرٛاشٹم آگاہی',
                            ladakhi: 'ཟླ་བའི་ཉེན་བརྡ',
                          ),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          PanchangamLocalization.chandrashtamamAlertBody(context),
                          style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Selected Rasi Overview Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(rasi.symbol, style: const TextStyle(fontSize: 32)),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              PanchangamLocalization.rasiTitle(context, rasi.rasiIndex),
                              style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${PanchangamLocalization.favorableRatingLabel(context)}: ${'⭐' * rasi.favorableRating}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF59E0B)),
                      ),
                      child: Text(
                        context.strings.localized(
                          telugu: 'మీ రాశి',
                          english: 'Your Sign',
                          hindi: 'आपकी राशि',
                          tamil: 'உங்கள் ராசி',
                          kannada: 'ನಿಮ್ಮ ರಾಶಿ',
                          malayalam: 'നിങ്ങളുടെ രാശി',
                          marathi: 'तुमची रास',
                          gujarati: 'તમારી રાશિ',
                          bengali: 'আপনার রাশি',
                          punjabi: 'ਤੁਹਾਡੀ ਰਾਸ਼ੀ',
                          odia: 'ଆପଣଙ୍କ ରାଶି',
                          assamese: 'আপোনাৰ ৰাশি',
                          konkani: 'तुमची रास',
                          nepali: 'तपाईंको राशि',
                          meitei: 'নহাক্কী রাসি',
                          mizo: 'I horoscope',
                          kashmiri: 'تُہٕنٛز راش',
                          ladakhi: 'ཁྱེད་རང་གི་སྐར་མ',
                        ),
                        style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: Color(0xFF334155)),
                const SizedBox(height: 10),

                // 4 Prediction Categories
                _buildPredictionSection(PanchangamLocalization.generalOverviewSection(context), PanchangamLocalization.generalOverview(context, rasi.houseCategory)),
                _buildPredictionSection(PanchangamLocalization.careerSection(context), PanchangamLocalization.careerWork(context, rasi.houseCategory)),
                _buildPredictionSection(PanchangamLocalization.wealthSection(context), PanchangamLocalization.wealthFinance(context, rasi.houseCategory)),
                _buildPredictionSection(PanchangamLocalization.familySection(context), PanchangamLocalization.healthFamily(context, rasi.houseCategory)),

                const SizedBox(height: 14),
                const Divider(color: Color(0xFF334155)),
                const SizedBox(height: 12),

                // Quick Astro Badges
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildBadge(PanchangamLocalization.luckyNumber(context), '${rasi.luckyNumber}'),
                    _buildBadge(PanchangamLocalization.luckyColor(context), PanchangamLocalization.luckyColor(context, rasi.luckyColorIndex)),
                    _buildBadge(PanchangamLocalization.favorableDirection(context), PanchangamLocalization.favorableDirection(context, rasi.favorableDirectionIndex)),
                  ],
                ),

                const SizedBox(height: 14),

                // Remedy
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B132B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🪔 ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: Text(
                          '${PanchangamLocalization.dailyPrayer(context)}: ${PanchangamLocalization.remedyDevata(context, rasi.remedyDevataIndex)}',
                          style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 13, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 3: FESTIVALS ---
  Widget _buildFestivalsTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: _festivals.length,
      itemBuilder: (context, idx) {
        final f = _festivals[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFF59E0B)),
                ),
                alignment: Alignment.center,
                child: const Text('🪔', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            PanchangamLocalization.festivalTitle(context, f.festivalIndex),
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            PanchangamLocalization.festivalBadge(context, f.daysAway),
                            style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${f.date.day}-${f.date.month}-${f.date.year}',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PanchangamLocalization.festivalSignificance(context),
                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- SHARE FLOW & SUBSCRIPTION / AD MODAL ---
  Future<void> _triggerShareFlow(Future<void> Function() shareAction) async {
    if (_isSharing) return;

    final isPro = SubscriptionBackendService().cachedEntitlement?.hasAccess == true;
    if (isPro) {
      // Pro Subscriber: 0 ads, 0 popups! Instant share!
      await shareAction();
      return;
    }

    // Free User: Present elegant choice sheet
    final choice = await _showShareChoiceBottomSheet(context);
    if (!mounted || choice == null) return;

    if (choice == _ShareChoiceOption.subscribe) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const SubscriptionPlanScreen(startPurchaseOnOpen: false),
        ),
      );
      if (mounted) {
        final freshEntitlement =
            SubscriptionBackendService().cachedEntitlement?.hasAccess == true;
        if (freshEntitlement) {
          await shareAction();
        }
      }
      return;
    }

    if (choice == _ShareChoiceOption.watchAd) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(PanchangamLocalization.preparingAdToast(context)),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );

      final adUnitId = AppPublicInfo.adMobShareInterstitialAdUnitId;
      await _interstitialService.showInterstitialAd(
        adUnitId: adUnitId,
        debugLabel: 'panchangam_share',
      );

      if (mounted) {
        await shareAction();
      }
    }
  }

  Future<_ShareChoiceOption?> _showShareChoiceBottomSheet(BuildContext context) {
    return showModalBottomSheet<_ShareChoiceOption>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF131E3A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 20,
                offset: Offset(0, -5),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Image.asset(
                      'assets/branding/whatsapp_icon.png',
                      width: 28,
                      height: 28,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.share_rounded,
                        color: Color(0xFF25D366),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            PanchangamLocalization.sharePopupTitle(sheetContext),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            PanchangamLocalization.sharePopupSubtitle(sheetContext),
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 22),
                      onPressed: () => Navigator.of(sheetContext).pop(null),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0284C7).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFF0284C7)),
                            ),
                            child: Text(
                              PanchangamLocalization.freeShareHeading(sheetContext),
                              style: const TextStyle(
                                color: Color(0xFF38BDF8),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF38BDF8), size: 20),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        PanchangamLocalization.freeShareDescription(sheetContext),
                        style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(sheetContext).pop(_ShareChoiceOption.watchAd),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                            elevation: 2,
                          ),
                          icon: Image.asset(
                            'assets/branding/whatsapp_icon.png',
                            width: 20,
                            height: 20,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(Icons.share, size: 18),
                          ),
                          label: Text(
                            PanchangamLocalization.watchAdAndShareBtn(sheetContext),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF59E0B)),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1E293B),
                        const Color(0xFFD97706).withValues(alpha: 0.12),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD97706).withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFF59E0B)),
                            ),
                            child: Text(
                              PanchangamLocalization.proShareHeading(sheetContext),
                              style: const TextStyle(
                                color: Color(0xFFFBBF24),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFBBF24), size: 22),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        PanchangamLocalization.proShareDescription(sheetContext),
                        style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(sheetContext).pop(_ShareChoiceOption.subscribe),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF59E0B),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                            elevation: 3,
                          ),
                          icon: const Icon(Icons.auto_awesome, color: Colors.black87, size: 18),
                          label: Text(
                            PanchangamLocalization.subscribeNowBtn(sheetContext),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- STICKY BOTTOM SHARE BAR ---
  Widget _buildBottomShareBar() {
    final activeTab = _tabController.index;
    final shareLabel = PanchangamLocalization.simpleShareButton(context);
    final VoidCallback shareAction;

    if (activeTab == 1) {
      shareAction = () {
        if (_userKundaliData != null) {
          _triggerShareFlow(() => _shareJathakamWhatsApp(_userKundaliData!, _userBirthProfile));
        } else {
          _promptFillHoroscope();
        }
      };
    } else if (activeTab == 2) {
      shareAction = () => _triggerShareFlow(_shareRasiPhalamWhatsApp);
    } else {
      shareAction = () => _triggerShareFlow(_shareWhatsAppStatusPoster);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      decoration: const BoxDecoration(
        color: Color(0xFF131E3A),
        border: Border(top: BorderSide(color: Color(0xFF334155))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: shareAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              elevation: 4,
            ),
            icon: _isSharing
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Image.asset(
                    'assets/branding/whatsapp_icon.png',
                    width: 25,
                    height: 25,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(Icons.share, size: 22),
                  ),
            label: Text(
              shareLabel,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16.5, letterSpacing: 0.4),
            ),
          ),
        ),
      ),
    );
  }

  // --- OFF-SCREEN STATUS POSTER COMPOSITOR ---
  Widget _buildStatusPosterCard() {
    if (_panchangam == null || _allRasiPhalalu.isEmpty) return const SizedBox();
    final panchangam = _panchangam!;
    final rasi = _allRasiPhalalu[_selectedRasiIndex];
    final locSamvatsaram = PanchangamLocalization.samvatsaram(context, panchangam.samvatsaraIndex);
    final locMasam = PanchangamLocalization.masam(context, panchangam.masamIndex);
    final locTithi = PanchangamLocalization.tithiValue(context, panchangam.tithiIndex);
    final locTithiEnd = PanchangamLocalization.formatEndTime(
      context,
      time: panchangam.tithiEndDateTime,
      isNextDaySunrise: panchangam.isTithiNextDaySunrise,
      isTomorrow: panchangam.isTithiTomorrow,
      fallback: panchangam.tithiEndTime,
    );
    final locNakshatram = PanchangamLocalization.nakshatramValue(context, panchangam.nakshatraIndex);

    return Container(
      width: 420,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('🪔 卐 🪔', style: TextStyle(fontSize: 26)),
          const SizedBox(height: 6),
          Text(
            PanchangamLocalization.posterTitle(context),
            style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            '$locSamvatsaram • $locMasam',
            style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
            ),
            child: Column(
              children: [
                _buildPosterRow(PanchangamLocalization.tithi(context), '$locTithi ($locTithiEnd)'),
                _buildPosterRow(PanchangamLocalization.nakshatram(context), '$locNakshatram (${PanchangamLocalization.pada(context, panchangam.nakshatraPada)})'),
                _buildPosterRow(PanchangamLocalization.abhijitMuhurtham(context), panchangam.abhijitMuhurtham),
                _buildPosterRow(PanchangamLocalization.rahuKalam(context), panchangam.rahuKalam),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${rasi.symbol} ${PanchangamLocalization.rasiDailyHoroscope(context, rasi.rasiIndex)}',
                  style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  PanchangamLocalization.generalOverview(context, rasi.houseCategory),
                  style: const TextStyle(color: Colors.white, fontSize: 11.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  '${PanchangamLocalization.luckyNumber(context)}: ${rasi.luckyNumber}  |  ${PanchangamLocalization.luckyColor(context)}: ${PanchangamLocalization.luckyColor(context, rasi.luckyColorIndex)}',
                  style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/app_logo.png', width: 22, height: 22, errorBuilder: (ctx, err, stack) => const Icon(Icons.stars, color: Color(0xFFF59E0B), size: 20)),
              const SizedBox(width: 8),
              Text(
                PanchangamLocalization.posterFooter(context),
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }


  // --- OFF-SCREEN JATHAKAM STATUS POSTER COMPOSITOR ---
  Widget _buildJathakamStatusPosterCard(PersonalKundaliData kundali, UserBirthProfile? profile) {
    final locLagna = PanchangamAstronomicalTranslations.getRasi(context, kundali.lagnaIndex);
    final locRasi = PanchangamAstronomicalTranslations.getRasi(context, kundali.janmaRasiIndex);
    final locNakshatra = PanchangamAstronomicalTranslations.getNakshatram(context, kundali.janmaNakshatraIndex);
    final locPada = PanchangamLocalization.pada(context, kundali.nakshatraPada);
    final locMaha = PanchangamAstronomicalTranslations.getDashaLord(context, kundali.runningMahaDashaLordIndex);
    final locAntar = PanchangamAstronomicalTranslations.getDashaLord(context, kundali.runningAntarDashaLordIndex);
    final locHighlight = PanchangamLocalization.dailyHighlight(context, kundali.dailyAuspiciousScore);
    final locCareer = PanchangamLocalization.careerWork(context, kundali.isChandrashtamam ? 0 : (kundali.dailyAuspiciousScore >= 70 ? 1 : 2));
    final locWealth = PanchangamLocalization.wealthFinance(context, kundali.isChandrashtamam ? 0 : (kundali.dailyAuspiciousScore >= 70 ? 1 : 2));
    final locDevata = PanchangamLocalization.remedyDevata(context, kundali.remedyDevataIndex);
    final locName = (profile?.userName.trim().isNotEmpty ?? false) ? profile!.userName.trim() : locRasi;

    return Container(
      width: 420,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('🕉️ 卐 🕉️', style: TextStyle(fontSize: 26)),
          const SizedBox(height: 6),
          Text(
            PanchangamLocalization.jathakamPosterTitle(context),
            style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            locName,
            style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
            ),
            child: Column(
              children: [
                _buildPosterRow(PanchangamLocalization.lagnaLabel(context), locLagna),
                _buildPosterRow(PanchangamLocalization.rasiLabel(context), locRasi),
                _buildPosterRow(PanchangamLocalization.nakshatram(context), '$locNakshatra ($locPada)'),
                _buildPosterRow(
                  context.strings.localized(
                    telugu: 'నడుస్తున్న దశ',
                    english: 'Running Dasha',
                    hindi: 'वर्तमान दशा',
                    tamil: 'தசா காலம்',
                    kannada: 'ನಡೆಯುತ್ತಿರುವ ದಶಾ',
                    malayalam: 'ദശാകാലം',
                    marathi: 'सध्याची दशा',
                    gujarati: 'વર્તમાન દશા',
                    bengali: 'বর্তমান দশা',
                    punjabi: 'ਚੱਲ ਰਹੀ ਦਸ਼ਾ',
                    odia: 'ଚାଲୁଥିବା ଦଶା',
                    assamese: 'বৰ্তমানৰ দশা',
                    konkani: 'सद्याची दशा',
                    nepali: 'वर्तमान दशा',
                    meitei: 'মহাদসা',
                    mizo: 'Mahadasha',
                    kashmiri: 'مَہادَشا',
                    ladakhi: 'དུས་སྐོར',
                  ),
                  '$locMaha - $locAntar',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '⭐ $locHighlight (${kundali.dailyAuspiciousScore}%)',
                  style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '💼 $locCareer',
                  style: const TextStyle(color: Colors.white, fontSize: 11.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '💰 $locWealth',
                  style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  '🪔 $locDevata',
                  style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/app_logo.png', width: 22, height: 22, errorBuilder: (ctx, err, stack) => const Icon(Icons.stars, color: Color(0xFFF59E0B), size: 20)),
              const SizedBox(width: 8),
              Text(
                PanchangamLocalization.posterFooter(context),
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- OFF-SCREEN RASI PHALAM STATUS POSTER COMPOSITOR ---
  Widget _buildRasiPhalamStatusPosterCard(RasiPhalamData rasi) {
    final locOverview = PanchangamLocalization.generalOverview(context, rasi.houseCategory);
    final locCareer = PanchangamLocalization.careerWork(context, rasi.houseCategory);
    final locLuckyColor = PanchangamLocalization.luckyColor(context, rasi.luckyColorIndex);
    final locLuckyDirection = PanchangamLocalization.favorableDirection(context, rasi.favorableDirectionIndex);
    final locDevata = PanchangamLocalization.remedyDevata(context, rasi.remedyDevataIndex);

    return Container(
      width: 420,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(rasi.symbol, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 6),
          Text(
            PanchangamLocalization.rasiTitle(context, rasi.rasiIndex),
            style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year} • ${'⭐' * rasi.favorableRating}',
            style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locOverview,
                  style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.35),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  '💼 $locCareer',
                  style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  '${PanchangamLocalization.luckyNumber(context)}: ${rasi.luckyNumber}',
                  style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${PanchangamLocalization.luckyColor(context)}: $locLuckyColor',
                  style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${PanchangamLocalization.favorableDirection(context)}: $locLuckyDirection',
                  style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '🪔 $locDevata',
            style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 11.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/app_logo.png', width: 22, height: 22, errorBuilder: (ctx, err, stack) => const Icon(Icons.stars, color: Color(0xFFF59E0B), size: 20)),
              const SizedBox(width: 8),
              Text(
                PanchangamLocalization.posterFooter(context),
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- COMPONENT HELPERS ---

  Widget _buildSunPill(IconData icon, String label, String time, Color iconColor) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
            Text(time, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 15, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildAngaRow(String title, String value, String? endTime) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, fontWeight: FontWeight.w600)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
              if (endTime != null)
                Text(endTime, style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimingCard({
    required String title,
    required Color borderColor,
    required Color bgColor,
    required List<(String, String, bool)> items,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor.withValues(alpha: 0.6), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: borderColor, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...items.map(
            (it) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(it.$1, style: TextStyle(color: it.$3 ? Colors.white : const Color(0xFFCBD5E1), fontSize: 12.5, fontWeight: it.$3 ? FontWeight.bold : FontWeight.normal)),
                  Text(it.$2, style: TextStyle(color: it.$3 ? borderColor : Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionSection(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, String val) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF334155),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
          Text(val, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPosterRow(String title, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
          Text(val, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _SearchResultLocation {
  final String title;
  final String subtitle;
  final double latitude;
  final double longitude;

  const _SearchResultLocation({
    required this.title,
    required this.subtitle,
    required this.latitude,
    required this.longitude,
  });
}

class _LocationPickerSheet extends StatefulWidget {
  final PanchangamLocation? currentLocation;
  final VoidCallback onDetectGps;
  final ValueChanged<PanchangamLocation> onLocationSelected;

  const _LocationPickerSheet({
    required this.currentLocation,
    required this.onDetectGps,
    required this.onLocationSelected,
  });

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String? _searchError;
  List<_SearchResultLocation> _searchResults = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchError = null;
      _searchResults = [];
    });

    try {
      final locations = await Geocoding().locationFromAddress(trimmed).timeout(const Duration(seconds: 8));
      if (locations.isEmpty) {
        if (mounted) {
          setState(() {
            _isSearching = false;
            _searchError = PanchangamLocalization.noLocationFound(context);
          });
        }
        return;
      }

      final List<_SearchResultLocation> results = [];
      for (final loc in locations.take(6)) {
        String title = trimmed;
        String subtitle = 'Lat: ${loc.latitude.toStringAsFixed(3)}, Lng: ${loc.longitude.toStringAsFixed(3)}';
        try {
          final marks = await Geocoding().placemarkFromCoordinates(loc.latitude, loc.longitude).timeout(const Duration(seconds: 3));
          if (marks.isNotEmpty) {
            final m = marks.first;
            final localityParts = <String>[
              if (m.locality != null && m.locality!.isNotEmpty) m.locality!,
              if (m.subAdministrativeArea != null && m.subAdministrativeArea!.isNotEmpty) m.subAdministrativeArea!,
              if (m.administrativeArea != null && m.administrativeArea!.isNotEmpty) m.administrativeArea!,
            ];
            if (localityParts.isNotEmpty) {
              title = localityParts.first;
              final details = [
                if (localityParts.length > 1) ...localityParts.sublist(1),
                if (m.country != null && m.country!.isNotEmpty) m.country!,
              ];
              if (details.isNotEmpty) {
                subtitle = details.join(', ');
              }
            }
          }
        } catch (_) {}

        results.add(_SearchResultLocation(
          title: title,
          subtitle: subtitle,
          latitude: loc.latitude,
          longitude: loc.longitude,
        ));
      }

      if (mounted) {
        setState(() {
          _isSearching = false;
          _searchResults = results;
          if (results.isEmpty) {
            _searchError = PanchangamLocalization.noLocationFound(context);
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _searchError = PanchangamLocalization.noLocationFound(context);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 16,
          left: 16,
          right: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  PanchangamLocalization.selectLocation(context),
                  style: const TextStyle(
                    color: Color(0xFFF59E0B),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Live GPS option
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.my_location, color: Color(0xFF10B981), size: 22),
              ),
              title: Text(
                PanchangamLocalization.detectGpsButton(context),
                style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 14),
              ),
              subtitle: Text(
                PanchangamLocalization.detectingLocationSubtitle(context),
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(context);
                widget.onDetectGps();
              },
            ),
            const Divider(color: Color(0xFF334155)),
            const SizedBox(height: 6),
            // Search field
            TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              textInputAction: TextInputAction.search,
              onSubmitted: _performSearch,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF0F172A),
                hintText: PanchangamLocalization.searchCityHint(context),
                hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Color(0xFFF59E0B), size: 20),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward, color: Color(0xFFF59E0B)),
                  onPressed: () => _performSearch(_searchController.text),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF334155)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF334155)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFF59E0B)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (_isSearching)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Column(
                    children: [
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFFF59E0B)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        PanchangamLocalization.searchingLocation(context),
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              )
            else if (_searchError != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    _searchError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13),
                  ),
                ),
              )
            else if (_searchResults.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _searchResults.length,
                  separatorBuilder: (_, _) => const Divider(color: Color(0xFF334155), height: 1),
                  itemBuilder: (context, idx) {
                    final item = _searchResults[idx];
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.location_on, color: Color(0xFFF59E0B), size: 20),
                      title: Text(
                        item.title,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      subtitle: Text(
                        item.subtitle,
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Colors.white38, size: 18),
                      onTap: () {
                        final tz = TimezoneHelper.guessIanaTimezone(item.latitude, item.longitude);
                        final loc = PanchangamLocation(
                          id: 'search_${item.latitude}_${item.longitude}',
                          nameTelugu: item.title,
                          nameEnglish: item.title,
                          latitude: item.latitude,
                          longitude: item.longitude,
                          ianaTimezone: tz,
                        );
                        Navigator.pop(context);
                        widget.onLocationSelected(loc);
                      },
                    );
                  },
                ),
              )
            else
              const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}


enum _ShareChoiceOption { watchAd, subscribe }
