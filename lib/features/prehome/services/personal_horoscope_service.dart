import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/vedic_panchangam_data.dart';
import 'astronomy_engine_full.dart';
import 'timezone_helper.dart';
import 'vedic_panchangam_engine.dart';

/// Privacy-safe, 100% on-device Vedic Kundali and Personalized Horoscope calculation service.
/// Complies with Google Play Policies and DPDP Act:
/// - Zero external network transmission
/// - Sensitive birth details stored with platform-managed Keystore encryption via flutter_secure_storage
/// - Sensitive birth details never logged to analytics or crashlytics
/// - User data can be edited or deleted anytime with 1-tap (Right to Erasure)
class PersonalHoroscopeService {
  PersonalHoroscopeService._();

  static final PersonalHoroscopeService instance = PersonalHoroscopeService._();

  static const String _secureKeyBirthProfile = 'mana_poster_user_birth_profile_secure_v2';
  static const String _legacyKeyBirthProfile = 'mana_poster_user_birth_profile_v1';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Vimshottari Dasha rulers and durations in years (Total = 120 years)
  static const List<(String, String, int)> _dashaRulers = [
    ('కేతు', 'Ketu', 7),
    ('శుక్ర', 'Venus', 20),
    ('రవి (సూర్య)', 'Sun', 6),
    ('చంద్ర', 'Moon', 10),
    ('కుజ', 'Mars', 7),
    ('రాహు', 'Rahu', 18),
    ('గురు (బృహస్పతి)', 'Jupiter', 16),
    ('శని', 'Saturn', 19),
    ('బుధ', 'Mercury', 17),
  ];

  static const List<String> _nakshatrasTelugu = [
    'అశ్విని', 'భరణి', 'కృతిక', 'రోహిణి', 'మృగశిర', 'ఆరుద్ర',
    'పునర్వసు', 'పుష్యమి', 'ఆశ్లేష', 'మఖ', 'పుబ్బ', 'ఉత్తర',
    'హస్త', 'చిత్త', 'స్వాతి', 'విశాఖ', 'అనూరాధ', 'జ్యేష్ఠ',
    'మూల', 'పూర్వాషాఢ', 'ఉత్తరాషాఢ', 'శ్రవణం', 'ధనిష్ఠ', 'శతభిషం',
    'పూర్వాభాద్ర', 'ఉత్తరాభాద్ర', 'రేవతి'
  ];

  static const List<String> _nakshatrasEnglish = [
    'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira', 'Ardra',
    'Punarvasu', 'Pushya', 'Ashlesha', 'Magha', 'Purva Phalguni', 'Uttara Phalguni',
    'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha',
    'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta', 'Shatabhisha',
    'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati'
  ];

  static const List<String> _rasisTelugu = [
    'మేషం', 'వృషభం', 'మిథునం', 'కర్కాటకం', 'సింహం', 'కన్య',
    'తుల', 'వృశ్చికం', 'ధనుస్సు', 'మకరం', 'కుంభం', 'మీనం'
  ];

  static const List<String> _rasisEnglish = [
    'Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo',
    'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces'
  ];

  // -------------------------------------------------------------
  // User Profile Persistence (Privacy First with flutter_secure_storage)
  // -------------------------------------------------------------

  /// Loads saved birth profile from platform Keystore-backed secure storage.
  /// Includes graceful error recovery and automatic migration from legacy storage.
  Future<UserBirthProfile?> loadBirthProfile() async {
    try {
      final raw = await _storage.read(key: _secureKeyBirthProfile);
      if (raw != null && raw.trim().isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return UserBirthProfile.fromMap(decoded);
        }
      }

      // Check legacy fallback for seamless migration
      final prefs = await SharedPreferences.getInstance();
      final legacyRaw = prefs.getString(_legacyKeyBirthProfile);
      if (legacyRaw != null && legacyRaw.trim().isNotEmpty) {
        final decoded = jsonDecode(legacyRaw);
        if (decoded is Map<String, dynamic>) {
          final profile = UserBirthProfile.fromMap(decoded);
          // Migrate to secure storage and remove from plaintext prefs
          await saveBirthProfile(profile);
          await prefs.remove(_legacyKeyBirthProfile);
          return profile;
        }
      }
    } catch (_) {
      // Graceful error recovery: platform keystore state changes never crash app
      return null;
    }
    return null;
  }

  /// Saves birth profile locally in encrypted secure storage.
  /// Never sends over network or logs to telemetry.
  Future<bool> saveBirthProfile(UserBirthProfile profile) async {
    try {
      final raw = jsonEncode(profile.toMap());
      await _storage.write(key: _secureKeyBirthProfile, value: raw);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Deletes user birth profile completely per privacy regulations (DPDP Right to Erasure / GDPR)
  Future<bool> deleteBirthProfile() async {
    try {
      await _storage.delete(key: _secureKeyBirthProfile);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_legacyKeyBirthProfile);
      return true;
    } catch (_) {
      return false;
    }
  }

  // -------------------------------------------------------------
  // Astronomical & Parashara Calculations
  // -------------------------------------------------------------

  /// Calculates personalized horoscope report for today based on UserBirthProfile
  PersonalKundaliData calculatePersonalHoroscope({
    required UserBirthProfile profile,
    DateTime? forDate,
  }) {
    final targetDate = forDate ?? DateTime.now();

    // 1. Timezone-aware local birth time -> UTC conversion via IANA Timezone with DST
    final birthDateUtc = TimezoneHelper.localToUtc(
      localDate: profile.dateOfBirth,
      hour: profile.hasExactTime ? profile.birthHour : 12,
      minute: profile.hasExactTime ? profile.birthMinute : 0,
      ianaTimezone: profile.ianaTimezone,
      fallbackLatitude: profile.latitude,
      fallbackLongitude: profile.longitude,
    );

    // 2. High-precision astronomical positions at birth (Astronomy Engine full ELP-2000 theory)
    final moonCoords = AstronomyEngineFull.calculateMoon(birthDateUtc);
    final siderealMoonLong = moonCoords.siderealLon;

    // Janma Rasi (0..11)
    final janmaRasiIndex = (siderealMoonLong / 30.0).floor().clamp(0, 11);

    // Janma Nakshatra (each 13°20' = 13.333333°)
    const nakshatraSpan = 360.0 / 27.0; // 13.3333333°
    final janmaNakshatraIndex = (siderealMoonLong / nakshatraSpan).floor().clamp(0, 26);

    // Pada (each 3°20' = 3.333333°)
    final degreeInNakshatra = siderealMoonLong % nakshatraSpan;
    final pada = (degreeInNakshatra / (nakshatraSpan / 4.0)).floor().clamp(0, 3) + 1;

    // 3. Janma Lagna (Ascendant) Calculation with GMST single-counting and true obliquity
    int lagnaIndex = janmaRasiIndex; // fallback if time unknown
    double lagnaDegree = 0.0;
    final isBirthTimeEstimated = !profile.hasExactTime;

    if (profile.hasExactTime) {
      final lagnaResult = AstronomyEngineFull.calculateLagna(
        birthDateUtc,
        profile.latitude,
        profile.longitude,
      );
      lagnaIndex = lagnaResult.$1;
      lagnaDegree = lagnaResult.$2;
    }
    // 4. Vimshottari Mahadasha & Antardasha Calculation
    // Total cycle: 120 years. 9 rulers map to (nakshatraIndex % 9)
    final birthRulerIndex = janmaNakshatraIndex % 9;
    final totalRulerYears = _dashaRulers[birthRulerIndex].$3;

    // Remaining fraction of the birth nakshatra
    final fractionRemaining = (nakshatraSpan - degreeInNakshatra) / nakshatraSpan;
    final birthDashaBalanceYears = totalRulerYears * fractionRemaining;

    // Age of user today in tropical years (365.2425 days)
    final ageDays = targetDate.difference(profile.dateOfBirth).inDays;
    final ageYears = math.max(0.0, ageDays / 365.2425);

    // Advance through dashas
    var currentMahaIndex = birthRulerIndex;
    var dashaElapsed = 0.0;
    var currentDashaDuration = birthDashaBalanceYears;

    if (ageYears <= birthDashaBalanceYears) {
      currentDashaDuration = birthDashaBalanceYears;
      dashaElapsed = ageYears;
    } else {
      var remainingAge = ageYears - birthDashaBalanceYears;
      currentMahaIndex = (currentMahaIndex + 1) % 9;
      while (remainingAge > _dashaRulers[currentMahaIndex].$3) {
        remainingAge -= _dashaRulers[currentMahaIndex].$3;
        currentMahaIndex = (currentMahaIndex + 1) % 9;
      }
      currentDashaDuration = _dashaRulers[currentMahaIndex].$3.toDouble();
      dashaElapsed = remainingAge;
    }

    final dashaYearsRemaining = math.max(0.0, currentDashaDuration - dashaElapsed);

    // Antar Dasha calculation (sub-period)
    var currentAntarIndex = currentMahaIndex;
    var antarAccumulated = 0.0;

    for (int i = 0; i < 9; i++) {
      final subLordIndex = (currentMahaIndex + i) % 9;
      final subDurationYears = (_dashaRulers[currentMahaIndex].$3 * _dashaRulers[subLordIndex].$3) / 120.0;
      if (antarAccumulated + subDurationYears >= dashaElapsed || i == 8) {
        currentAntarIndex = subLordIndex;
        break;
      }
      antarAccumulated += subDurationYears;
    }

    final mahaLordTelugu = '${_dashaRulers[currentMahaIndex].$1} మహాదశ';
    final mahaLordEnglish = '${_dashaRulers[currentMahaIndex].$2} Maha Dasha';
    final antarLordTelugu = '${_dashaRulers[currentAntarIndex].$1} అంతర్దశ';
    final antarLordEnglish = '${_dashaRulers[currentAntarIndex].$2} Antar Dasha';

    // 5. Today's Gochara (Transit) Calculations
    final todayPanchangam = VedicPanchangamEngine.calculatePanchangam(forDate: targetDate);
    final transitMoonRasi = todayPanchangam.moonRasiIndex;

    // Chandrashtamam: Moon in 8th house from Janma Rasi
    final moonHouseFromJanma = ((transitMoonRasi - janmaRasiIndex + 12) % 12) + 1;
    final isChandrashtamam = moonHouseFromJanma == 8;

    // Saturn Gochara
    final transitSaturnRasi = _approxTransitSaturnRasi(targetDate);
    final saturnHouseFromJanma = ((transitSaturnRasi - janmaRasiIndex + 12) % 12) + 1;

    String sadeSatiTelugu;
    String sadeSatiEnglish;
    if (saturnHouseFromJanma == 12) {
      sadeSatiTelugu = 'ఏలినాటి శని (మొదటి భాగం - వ్యయ శని)';
      sadeSatiEnglish = 'Sade Sati (1st Phase - Expenses)';
    } else if (saturnHouseFromJanma == 1) {
      sadeSatiTelugu = 'జన్మ శని (రెండవ భాగం - ప్రధాన దశ)';
      sadeSatiEnglish = 'Sade Sati (2nd Phase - Peak)';
    } else if (saturnHouseFromJanma == 2) {
      sadeSatiTelugu = 'ఏలినాటి శని (ముగింపు భాగం)';
      sadeSatiEnglish = 'Sade Sati (3rd Phase - Resolution)';
    } else if (saturnHouseFromJanma == 8) {
      sadeSatiTelugu = 'అష్టమ శని (జాగ్రత్త అవసరం)';
      sadeSatiEnglish = 'Ashtama Shani (Patience Advised)';
    } else if (saturnHouseFromJanma == 4) {
      sadeSatiTelugu = 'అర్ధాష్టమ శని';
      sadeSatiEnglish = 'Ardhashtama Shani';
    } else {
      sadeSatiTelugu = 'ఏలినాటి శని ప్రభావం లేదు';
      sadeSatiEnglish = 'No Sade Sati Influence';
    }

    // Jupiter Gochara
    final transitJupiterRasi = _approxTransitJupiterRasi(targetDate);
    final jupiterHouseFromJanma = ((transitJupiterRasi - janmaRasiIndex + 12) % 12) + 1;
    final hasGuruBalam = (jupiterHouseFromJanma == 2 ||
        jupiterHouseFromJanma == 5 ||
        jupiterHouseFromJanma == 7 ||
        jupiterHouseFromJanma == 9 ||
        jupiterHouseFromJanma == 11);

    final guruBalamTelugu = hasGuruBalam
        ? 'అనుకూల గురు బలం ($jupiterHouseFromJanma వ ఇల్లు)'
        : 'సాధారణ గురు గోచారం ($jupiterHouseFromJanma వ ఇల్లు)';
    final guruBalamEnglish = hasGuruBalam
        ? 'Favorable Jupiter Transit (House $jupiterHouseFromJanma)'
        : 'Moderate Jupiter Transit (House $jupiterHouseFromJanma)';

    final sadeSatiStatusIndex = (saturnHouseFromJanma == 12 || saturnHouseFromJanma == 1 || saturnHouseFromJanma == 2)
        ? 1
        : (saturnHouseFromJanma == 8 || saturnHouseFromJanma == 4 ? 2 : 0);
    final guruBalamStatusIndex = hasGuruBalam ? 0 : 1;
    final remedyDevataIndex = isChandrashtamam ? 0 : (sadeSatiStatusIndex != 0 ? 0 : (hasGuruBalam ? 1 : 2));

    // 6. Daily Auspicious Score
    var score = 72;
    if (hasGuruBalam) score += 12;
    if (isChandrashtamam) score -= 22;
    if (saturnHouseFromJanma == 1 || saturnHouseFromJanma == 8) score -= 10;
    if (moonHouseFromJanma == 1 || moonHouseFromJanma == 3 || moonHouseFromJanma == 6 || moonHouseFromJanma == 10 || moonHouseFromJanma == 11) {
      score += 8;
    }
    score = score.clamp(25, 92);

    // 7. Detailed Guidance based on Vedic Shastra
    final highlights = _generateDailyHighlights(
      isChandrashtamam: isChandrashtamam,
      hasGuruBalam: hasGuruBalam,
      mahaLord: _dashaRulers[currentMahaIndex].$1,
      janmaRasiTelugu: _rasisTelugu[janmaRasiIndex],
      score: score,
    );

    final remedies = _getPersonalRemedy(currentMahaIndex);

    const disclaimerTe =
        'జ్యోతిష్య ఫలితాలు సంప్రదాయ వైదిక జ్యోతిష్య విశ్వాసాల ఆధారంగా అందించబడుతున్నాయి. ఇవి ఖచ్చితమైన భవిష్యత్తు హామీలు కావు. ముఖ్యమైన ఆరోగ్య, ఆర్థిక లేదా వ్యక్తిగత నిర్ణయాలకు వీటిని ఏకైక ఆధారంగా ఉపయోగించవద్దు.';
    const disclaimerEn =
        'Astrological insights are provided based on traditional Vedic astrology principles for spiritual and guidance purposes only. They are not guaranteed predictions. Do not rely on them as the sole basis for critical medical, financial, or legal decisions.';

    return PersonalKundaliData(
      lagnaIndex: lagnaIndex,
      lagnaNameTelugu: _rasisTelugu[lagnaIndex],
      lagnaNameEnglish: _rasisEnglish[lagnaIndex],
      lagnaDegree: lagnaDegree,
      janmaRasiIndex: janmaRasiIndex,
      janmaRasiTelugu: _rasisTelugu[janmaRasiIndex],
      janmaRasiEnglish: _rasisEnglish[janmaRasiIndex],
      janmaNakshatraIndex: janmaNakshatraIndex,
      janmaNakshatraTelugu: _nakshatrasTelugu[janmaNakshatraIndex],
      janmaNakshatraEnglish: _nakshatrasEnglish[janmaNakshatraIndex],
      nakshatraPada: pada,
      runningMahaDashaLordTelugu: mahaLordTelugu,
      runningMahaDashaLordEnglish: mahaLordEnglish,
      runningAntarDashaLordTelugu: antarLordTelugu,
      runningAntarDashaLordEnglish: antarLordEnglish,
      dashaYearsRemaining: dashaYearsRemaining,
      isChandrashtamam: isChandrashtamam,
      sadeSatiStatusTelugu: sadeSatiTelugu,
      sadeSatiStatusEnglish: sadeSatiEnglish,
      guruBalamStatusTelugu: guruBalamTelugu,
      guruBalamStatusEnglish: guruBalamEnglish,
      dailyAuspiciousScore: score,
      dailyHighlightTelugu: highlights.$1,
      dailyHighlightEnglish: highlights.$2,
      careerWorkTelugu: highlights.$3,
      careerWorkEnglish: highlights.$4,
      wealthFinanceTelugu: highlights.$5,
      wealthFinanceEnglish: highlights.$6,
      healthWellnessTelugu: highlights.$7,
      healthWellnessEnglish: highlights.$8,
      familyRelationshipsTelugu: highlights.$9,
      familyRelationshipsEnglish: highlights.$10,
      favorableHoursTelugu: todayPanchangam.abhijitMuhurtham,
      favorableHoursEnglish: todayPanchangam.abhijitMuhurtham,
      cautionHoursTelugu: isChandrashtamam ? '${todayPanchangam.rahuKalam}, ${todayPanchangam.varjyam}' : todayPanchangam.rahuKalam,
      cautionHoursEnglish: isChandrashtamam ? '${todayPanchangam.rahuKalam} and ${todayPanchangam.varjyam}' : todayPanchangam.rahuKalam,
      remedyDevataTelugu: remedies.$1,
      remedyDevataEnglish: remedies.$2,
      remedyMantraTelugu: remedies.$3,
      remedyMantraEnglish: remedies.$4,
      isBirthTimeEstimated: isBirthTimeEstimated,
      disclaimerTelugu: disclaimerTe,
      disclaimerEnglish: disclaimerEn,
      runningMahaDashaLordIndex: currentMahaIndex,
      runningAntarDashaLordIndex: currentAntarIndex,
      sadeSatiStatusIndex: sadeSatiStatusIndex,
      guruBalamStatusIndex: guruBalamStatusIndex,
      remedyDevataIndex: remedyDevataIndex,
    );
  }

  static int _approxTransitSaturnRasi(DateTime date) {
    final year = date.year;
    if (year <= 2024) return 10; // Kumbha
    if (year <= 2027) return 11; // Meena
    return 0; // Mesha
  }

  static int _approxTransitJupiterRasi(DateTime date) {
    final year = date.year;
    final month = date.month;
    if (year == 2025) return month < 6 ? 1 : 2;
    if (year == 2026) return month < 6 ? 2 : 3;
    if (year == 2027) return month < 6 ? 3 : 4;
    return (year - 2026 + 3) % 12;
  }

  static (String, String, String, String, String, String, String, String, String, String) _generateDailyHighlights({
    required bool isChandrashtamam,
    required bool hasGuruBalam,
    required String mahaLord,
    required String janmaRasiTelugu,
    required int score,
  }) {
    if (isChandrashtamam) {
      return (
        'నేడు చంద్రాష్టమ ప్రభావం ఉంది. ముఖ్యమైన నిర్ణయాలలో సంయమనం పాటించండి.',
        'Chandrashtama is active today. Exercise patience and avoid major confrontations.',
        'ఆఫీసులో కొత్త ప్రాజెక్టులు మొదలుపెట్టకుండా సాధారణ విధులకు ప్రాధాన్యత ఇవ్వండి.',
        'Maintain routine tasks at work; defer sensitive negotiations to another day.',
        'ఆకస్మిక ఖర్చులకు అవకాశం ఉంది, రుణాలు ఇవ్వడం లేదా తీసుకోవడం వాయిదా వేయండి.',
        'Watch unexpected expenditures; avoid lending or borrowing money today.',
        'మానసిక ఒత్తిడికి గురికాకుండా ప్రాణాయామం లేదా ధ్యానం చేయండి.',
        'Practice calm mindfulness or light walks to maintain mental peace.',
        'కుటుంబసభ్యులతో మాట్లాడేటప్పుడు నెమ్మదిగా స్పందించండి, వాదనలకు తావివ్వకండి.',
        'Communicate gently with loved ones; steer clear of avoidable arguments.',
      );
    }

    if (hasGuruBalam) {
      return (
        'గురు బల సంపన్నమైన రోజు. చేపట్టిన పనుల్లో దైవానుగ్రహం మరియు విజయం లభిస్తాయి.',
        'Blessed by favorable Jupiter transit. High potential for constructive outcomes.',
        'ఉద్యోగంలో గుర్తింపు, ఉన్నతాధికారుల నుండి మద్దతు మరియు వ్యాపారంలో విస్తరణ ఉంటుంది.',
        'Appreciation from superiors at work and positive momentum in business efforts.',
        'ఆర్థిక ప్రణాళికలు ఫలిస్తాయి. నూతన పెట్టుబడులు మరియు పొదుపులకు శుభప్రదం.',
        'Sound financial planning yields steady benefits; good for balanced savings.',
        'ఉత్సాహం మరియు చురుకుదనం పెరుగుతాయి. ఆరోగ్యం స్థిరంగా ఉంటుంది.',
        'High vitality and positive physical energy throughout the day.',
        'గృహంలో ఆనందం, శుభకార్యాల చర్చలు మరియు బంధుమిత్రుల సానుకూల సహకారం.',
        'Harmony at home, productive discussions, and cordial relationships.',
      );
    }

    return (
      'సాధారణ గ్రహబలంతో కూడిన అనుకూల దినం. ప్రణాళికాబద్ధమైన కృషి ఫలిస్తుంది.',
      'A steady and balanced day. Dedicated effort yields dependable progress.',
      'దినవారీ విధులను నిబద్ధతతో పూర్తి చేయండి, బృంద సహకారం మేలు చేస్తుంది.',
      'Complete daily milestones diligently; collaborative teamwork brings ease.',
      'ఆర్థిక పరిస్థితి సాధారణంగా ఉంటుంది. నిత్యావసరాలకే ప్రాధాన్యత ఇవ్వండి.',
      'Stable financial outlook; prioritize essential requirements and budgeting.',
      'సమతుల్య ఆహారం మరియు తగినంత విశ్రాంతి తీసుకోవడం మంచిది.',
      'Maintain a nourishing diet, stay hydrated, and take adequate rest.',
      'స్నేహితులు మరియు కుటుంబసభ్యుల మద్దతు లభిస్తుంది, సంతోషకరమైన వాతావరణం.',
      'Comforting domestic atmosphere and good support from close friends.',
    );
  }

  static (String, String, String, String) _getPersonalRemedy(int dashaLordIndex) {
    switch (dashaLordIndex) {
      case 0: // Ketu
        return (
          'గణపతి ఆరాధన',
          'Lord Ganesha Prayer',
          'ఓం గం గణపతయే నమః (సంకటనాశన స్తోత్ర పఠనం)',
          'Om Gam Ganapataye Namaha',
        );
      case 1: // Venus
        return (
          'మహాలక్ష్మి పూజ',
          'Goddess Mahalakshmi Worship',
          'ఓం శ్రీం మహాలక్ష్మ్యై నమః (కనకధారా స్తోత్రం)',
          'Om Shreem Mahalakshmyai Namaha',
        );
      case 2: // Sun
        return (
          'సూర్య నమస్కారాలు & ఆదిత్య హృదయం',
          'Surya Namaskar & Aditya Hrudayam',
          'ఓం సూర్యాయ నమః (గాయత్రీ మంత్రం)',
          'Om Suryaya Namaha (Gayatri Mantra)',
        );
      case 3: // Moon
        return (
          'శివారాధన / పార్వతీదేవి ప్రార్థన',
          'Lord Shiva Worship',
          'ఓం నమః శివాయ (చంద్ర స్తోత్ర పఠనం)',
          'Om Namah Shivaya',
        );
      case 4: // Mars
        return (
          'సుబ్రహ్మణ్యేశ్వర స్వామి / ఆంజనేయ స్వామి',
          'Lord Kartikeya / Hanuman',
          'ఓం శరవణభవాయ నమః (హనుమాన్ చాలీసా)',
          'Om Sharavanabhavaya Namaha (Hanuman Chalisa)',
        );
      case 5: // Rahu
        return (
          'దుర్గా దేవి ప్రార్థన',
          'Goddess Durga Worship',
          'ఓం దుం దుర్గాయై నమః (లలితా సహస్రనామ పఠనం)',
          'Om Dum Durgayai Namaha',
        );
      case 6: // Jupiter
        return (
          'శ్రీ దక్షిణామూర్తి / గురు చరిత్ర పారాయణ',
          'Lord Dakshinamurthy Worship',
          'ఓం గ్రాం గ్రీం గ్రౌం సః గురవే నమః',
          'Om Gram Greem Groum Sah Gurave Namaha',
        );
      case 7: // Saturn
        return (
          'ఆంజనేయ స్వామి ఆరాధన / రుద్రాభిషేకం',
          'Lord Hanuman Worship',
          'ఓం శం శనైశ్చరాయ నమః (హనుమాన్ చాలీసా పఠనం)',
          'Om Sham Shanaishcharaya Namaha',
        );
      case 8: // Mercury
      default:
        return (
          'శ్రీమహావిష్ణు ఆరాధన / విష్ణు సహస్రనామం',
          'Lord Maha Vishnu Worship',
          'ఓం నమో భగవతే వాసుదేవాయ',
          'Om Namo Bhagavate Vasudevaya',
        );
    }
  }
}
