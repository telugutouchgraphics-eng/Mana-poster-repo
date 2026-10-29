import 'dart:io';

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
import 'package:mana_poster/features/prehome/screens/panchangam_localization_helper.dart';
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

  DateTime _selectedDate = DateTime.now();
  PanchangamLocation? _selectedLocation;
  int _selectedRasiIndex = 0;
  bool _isSharing = false;
  bool _isFetchingLocation = false;
  bool _isDetectingLocation = true;
  AudioPlayer? _audioPlayer;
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
    _loadSavedData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLiveLocation();
      _initBackgroundAudio();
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

  void _recalculateData() {
    if (_selectedLocation == null) return;
    _panchangam = VedicPanchangamEngine.calculatePanchangam(
      forDate: _selectedDate,
      location: _selectedLocation!,
    );
    _allRasiPhalalu = VedicPanchangamEngine.calculateAllRasiPhalalu(_panchangam!);
    _festivals = VedicPanchangamEngine.getUpcomingFestivals(_selectedDate);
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
                  konkani: 'स्थान सेवा बंद आसा. उपकार करून जीपीएस चालू कराਤ.',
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
                  onProfileUpdated: () => setState(() {}),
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
                          r.rasiTelugu,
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
                              PanchangamLocalization.rasiTitle(context, rasi.rasiTelugu, rasi.rasiEnglish),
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
                _buildPredictionSection(PanchangamLocalization.generalOverviewSection(context), rasi.generalOverview),
                _buildPredictionSection(PanchangamLocalization.careerSection(context), rasi.careerWork),
                _buildPredictionSection(PanchangamLocalization.wealthSection(context), rasi.wealthFinance),
                _buildPredictionSection(PanchangamLocalization.familySection(context), rasi.healthFamily),

                const SizedBox(height: 14),
                const Divider(color: Color(0xFF334155)),
                const SizedBox(height: 12),

                // Quick Astro Badges
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildBadge(PanchangamLocalization.luckyNumber(context), '${rasi.luckyNumber}'),
                    _buildBadge(PanchangamLocalization.luckyColor(context), rasi.luckyColor),
                    _buildBadge(PanchangamLocalization.favorableDirection(context), rasi.favorableDirection),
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
                          '${PanchangamLocalization.dailyPrayer(context)}: ${rasi.remedyDevata}',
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
                            f.titleTelugu,
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (f.badgeText != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              f.badgeText!,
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
                      f.significanceTelugu,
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

  // --- STICKY BOTTOM SHARE BAR ---
  Widget _buildBottomShareBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF131E3A),
        border: Border(top: BorderSide(color: Color(0xFF334155))),
      ),
      child: SafeArea(
        top: false,
        child: ElevatedButton.icon(
          onPressed: _shareWhatsAppStatusPoster,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 4,
          ),
          icon: _isSharing
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.share, size: 20),
          label: Text(
            context.strings.localized(
              telugu: '📲 వాట్సాప్ స్టేటస్ పోస్టర్ చేయండి (1-Click Share)',
              english: 'Share WhatsApp Status Poster',
              hindi: 'व्हाट्सएप स्टेटस पोस्टर शेयर करें',
              tamil: 'வாட்ஸ்அப் ஸ்டேட்டஸ் போஸ்டர் பகிரவும்',
              kannada: 'ವಾಟ್ಸಾಪ್ ಸ್ಟೇಟಸ್ ಪೋಸ್ಟರ್ ಹಂಚಿಕೊಳ್ಳಿ',
              malayalam: 'വാട്ട്സ്ആപ്പ് സ്റ്റാറ്റസ് പോസ്റ്റർ പങ്കിടുക',
              marathi: 'व्हॉट्सॲप स्टेटस पोस्टर शेअर करा',
              gujarati: 'વોટ્સએપ સ્ટેટસ પોસ્ટર શેર કરો',
              bengali: 'হোয়াটসঅ্যাপ স্ট্যাটাস পোস্টার শেয়ার করুন',
              punjabi: 'ਵ੍ਹਟਸਐਪ ਸਟੇਟਸ ਪੋਸਟਰ ਸਾਂਝਾ ਕਰੋ',
              odia: 'ହ୍ୱାଟ୍ସଆପ୍ ଷ୍ଟାଟସ୍ ପୋଷ୍ଟର ସେୟାର କରନ୍ତୁ',
              assamese: 'হোৱাটছএপ ষ্টেটাছ পষ্টাৰ শ্বেয়াৰ কৰক',
              konkani: 'व्हॉट्सॲप स्टेटस पोस्टर शेअर करा',
              nepali: 'ह्वाट्सएप स्टेटस पोस्टर सेयर गर्नुहोस्',
              meitei: 'ৱাটসএপ স্তেতস পোস্তর শেয়র তৌবীয়ু',
              mizo: 'WhatsApp Status Poster sem rawh',
              kashmiri: 'واٹس ایپ سٹیٹس پوسٹر شیر کٔرو',
              ladakhi: 'ཝ་ཊས་ཨེབ་གནས་བབས་པར་བྱང་བགོ་བཤའ་བྱེད',
            ),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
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
                  '${rasi.symbol} ${PanchangamLocalization.rasiDailyHoroscope(context, rasi.rasiTelugu)}',
                  style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  rasi.generalOverview,
                  style: const TextStyle(color: Colors.white, fontSize: 11.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  '${PanchangamLocalization.luckyNumber(context)}: ${rasi.luckyNumber}  |  ${PanchangamLocalization.luckyColor(context)}: ${rasi.luckyColor}',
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
