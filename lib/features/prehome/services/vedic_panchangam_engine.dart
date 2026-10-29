// ---------------------------------------------------------------------------
// ASTRONOMICAL COMPUTATION ENGINE FOR VEDIC PANCHANGAM
// Based on algorithms from Astronomy Engine v2.1.8 (C/JS) by Don Cross.
// Source: https://github.com/cosinekitty/astronomy (Tag: v2.1.8, Commit: 7e9e51c8e1e793910cbeec737aa43171f11e975a)
// License: MIT License (See THIRD_PARTY_LICENSES.md)
//
// Classical Vedic Tables & Calculations:
// - Muhurtha Chintamani (1599 CE) by Daivajna Ramada: Canonical 27-Nakshatra Varjyam
//   starting from Nakshatra Entry Time (ప్రవేశ సమయం) with 4-ghatika (~96 min) duration,
//   and Amrita Kalam starting 42 ghatikas from Varjyam beginning.
// - Report of the Calendar Reform Committee (CSIR, Government of India, 1955):
//   Chitrapaksha Lahiri Ayanamsa definition (Spica at 180° sidereal).
// - IANA Timezone Database: Dynamic DST-aware local time <-> UTC conversions.
// ---------------------------------------------------------------------------

import 'dart:math' as math;
import 'package:mana_poster/features/prehome/models/vedic_panchangam_data.dart';
import 'astronomy_engine_full.dart';
import 'timezone_helper.dart';

class SolarLunarPosition {
  const SolarLunarPosition({
    required this.sunTropicalLon,
    required this.sunSiderealLon,
    required this.moonTropicalLon,
    required this.moonSiderealLon,
    required this.ayanamsa,
  });

  final double sunTropicalLon;
  final double sunSiderealLon;
  final double moonTropicalLon;
  final double moonSiderealLon;
  final double ayanamsa;
}

class VedicPanchangamEngine {
  VedicPanchangamEngine._();

  static const List<String> _samvatsarasTelugu = [
    'ప్రభవ', 'విభవ', 'శుక్ల', 'ప్రమోదూత', 'ప్రజోత్పత్తి', 'ఆంగీరస', 'శ్రీముఖ',
    'భావ', 'యువ', 'ధాత', 'ఈశ్వర', 'బహుధాన్య', 'ప్రమాది', 'విక్రమ', 'వృష',
    'చిత్రభాను', 'స్వభాను', 'తారణ', 'పార్థివ', 'వ్యయ', 'సర్వజిత్', 'సర్వధారి',
    'విరోధి', 'వికృతి', 'ఖర', 'నందన', 'విజయ', 'జయ', 'మన్మథ', 'దుర్ముఖి',
    'హేవిళంబి', 'విళంబి', 'వికారి', 'శార్వరి', 'ప్లవ', 'శుభకృత్', 'శోభకృత్',
    'క్రోధి', 'విశ్వావసు', 'పరాభవ', 'ప్లవంగ', 'కీలక', 'సౌమ్య', 'సాధారణ',
    'విరోధికృత్', 'పరీధావి', 'ప్రమాదీచ', 'ఆనంద', 'రాక్షస', 'నల', 'పింగళ',
    'కాళయుక్తి', 'సిద్ధార్థి', 'రౌద్రి', 'దుర్మతి', 'దుందుభి', 'రుధిరోద్గారి',
    'రక్తాక్షి', 'క్రోధన', 'క్షయ'
  ];

  static const List<String> _teluguMonths = [
    'చైత్రం', 'వైశాఖం', 'జ్యేష్ఠం', 'ఆషాఢం', 'శ్రావణం', 'భాద్రపదం',
    'ఆశ్వయుజం', 'కార్తీకం', 'మార్గశిరం', 'పుష్యం', 'మాఘం', 'ఫాల్గుణం'
  ];

  static const List<String> _ruthuvulu = [
    'వసంత ఋతువు', 'గ్రీష్మ ఋతువు', 'వర్ష ఋతువు',
    'శరద్ ఋతువు', 'హేమంత ఋతువు', 'శిశిర ఋతువు'
  ];

  static const List<String> _tithisTelugu = [
    'శుక్ల పాడ్యమి', 'శుక్ల విదియ', 'శుక్ల తదియ', 'శుక్ల చవితి', 'శుక్ల పంచమి',
    'శుక్ల షష్ఠి', 'శుక్ల సప్తమి', 'శుక్ల అష్టమి', 'శుక్ల నవమి', 'శుక్ల దశమి',
    'శుక్ల ఏకాదశి', 'శుక్ల ద్వాదశి', 'శుక్ల త్రయోదశి', 'శుక్ల చతుర్దశి', 'పౌర్ణమి',
    'కృష్ణ పాడ్యమి', 'కృష్ణ విదియ', 'కృష్ణ తదియ', 'కృష్ణ చవితి', 'కృష్ణ పంచమి',
    'కృష్ణ షష్ఠి', 'కృష్ణ సప్తమి', 'కృష్ణ అష్టమి', 'కృష్ణ నవమి', 'కృష్ణ దశమి',
    'కృష్ణ ఏకాదశి', 'కృష్ణ ద్వాదశి', 'కృష్ణ త్రయోదశి', 'కృష్ణ చతుర్దశి', 'అమావాస్య'
  ];

  static const List<String> _nakshatrasTelugu = [
    'అశ్విని', 'భరణి', 'కృత్తిక', 'రోహిణి', 'మృగశిర', 'ఆర్ద్ర',
    'పునర్వసు', 'పుష్యమి', 'ఆశ్లేష', 'మఖ', 'పుబ్బ (పూర్వఫల్గుణి)', 'ఉత్తర (ఉత్తరఫల్గుణి)',
    'హస్త', 'చిత్త', 'స్వాతి', 'విశాఖ', 'అనూరాధ', 'జ్యేష్ఠ',
    'మూల', 'పూర్వాషాఢ', 'ఉత్తరాషాఢ', 'శ్రవణం', 'ధనిష్ఠ', 'శతభిషం',
    'పూర్వాభాద్ర', 'ఉత్తరాభాద్ర', 'రేవతి'
  ];

  static const List<String> _yogasTelugu = [
    'విష్కంభం', 'ప్రీతి', 'ఆయుష్మాన్', 'సౌభాగ్యం', 'శోభనం', 'అతిగండం', 'సుకర్మ',
    'ధృతి', 'శూలం', 'గండం', 'వృద్ధి', 'ధ్రువం', 'వ్యాఘాతం', 'హర్షణం', 'వజ్రం',
    'సిద్ధి', 'వ్యతీపాతం', 'వరీయాన్', 'పరిఘం', 'శివం', 'సిద్ధం', 'సాధ్యం',
    'శుభం', 'శుక్లం', 'బ్రహ్మం', 'ఐంద్రం', 'వైధృతి'
  ];

  static const List<String> _karanasTelugu = [
    'బవ', 'బాలవ', 'కౌలవ', 'తైతిల', 'గరిజ', 'వణిజ', 'విష్టి (భద్ర)',
    'శకుని', 'చతుష్పాత్', 'నాగ', 'కింస్తుఘ్న'
  ];

  static const List<String> _weekdaysTelugu = [
    'సోమవారం', 'మంగళవారం', 'బుధవారం', 'గురువారం', 'శుక్రవారం', 'శనివారం', 'ఆదివారం'
  ];

  static const List<String> _rasisTelugu = [
    'మేషం', 'వృషభం', 'మిథునం', 'కర్కాటకం', 'సింహం', 'కన్య',
    'తుల', 'వృశ్చికం', 'ధనుస్సు', 'మకరం', 'కుంభం', 'మీనం'
  ];

  static const List<String> _rasisEnglish = [
    'Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo',
    'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces'
  ];

  static const List<String> _rasiSymbols = [
    '♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐', '♑', '♒', '♓'
  ];

  /// Canonical 27-Nakshatra Varjyam Starting Ghatikas (Muhurtha Chintamani, 1599 CE)
  /// Applied from the exact Nakshatra Entry Time (ప్రవేశ సమయం).
  static const List<int> _varjyamStartingGhatikas = [
    50, // 0: Ashwini
    24, // 1: Bharani
    30, // 2: Krittika
    40, // 3: Rohini
    14, // 4: Mrigashira
    21, // 5: Ardra
    30, // 6: Punarvasu
    20, // 7: Pushya
    32, // 8: Ashlesha
    30, // 9: Magha
    20, // 10: Purva Phalguni
    18, // 11: Uttara Phalguni
    21, // 12: Hasta
    20, // 13: Chitra
    14, // 14: Swati
    14, // 15: Vishakha
    10, // 16: Anuradha
    14, // 17: Jyeshtha
    56, // 18: Mula
    24, // 19: Purva Ashadha
    20, // 20: Uttara Ashadha
    10, // 21: Shravana
    10, // 22: Dhanishta
    18, // 23: Shatabhisha
    16, // 24: Purva Bhadrapada
    24, // 25: Uttara Bhadrapada
    30, // 26: Revati
  ];

  /// Calculates astronomical solar and lunar positions using the complete Astronomy Engine
  static SolarLunarPosition calculatePositionsAt(DateTime utcTime) {
    final sun = AstronomyEngineFull.calculateSun(utcTime);
    final moon = AstronomyEngineFull.calculateMoon(utcTime);

    return SolarLunarPosition(
      sunTropicalLon: sun.tropicalLon,
      sunSiderealLon: sun.siderealLon,
      moonTropicalLon: moon.tropicalLon,
      moonSiderealLon: moon.siderealLon,
      ayanamsa: sun.ayanamsa,
    );
  }

  /// Calculate full authentic Vedic Panchangam for given date and location
  static PanchangamDayData calculatePanchangam({
    DateTime? forDate,
    PanchangamLocation location = const PanchangamLocation(
      id: 'hyderabad',
      nameTelugu: 'హైదరాబాద్',
      nameEnglish: 'Hyderabad',
      latitude: 17.3850,
      longitude: 78.4867,
      ianaTimezone: 'Asia/Kolkata',
    ),
  }) {
    final date = forDate ?? DateTime.now();
    final year = date.year;

    // 1. Calculate Sunrise & Sunset for the given location using IANA timezone
    final sunTimes = _calculateSunTimes(date, location);
    final sunrise = sunTimes.$1;
    final sunset = sunTimes.$2;

    // Convert sunrise local time to UTC using IANA timezone
    final sunriseUtc = TimezoneHelper.localToUtc(
      localDate: sunrise,
      hour: sunrise.hour,
      minute: sunrise.minute,
      ianaTimezone: location.ianaTimezone,
      fallbackLatitude: location.latitude,
      fallbackLongitude: location.longitude,
    );

    final posAtSunrise = calculatePositionsAt(sunriseUtc);
    final sunLon = posAtSunrise.sunTropicalLon;
    final moonLon = posAtSunrise.moonTropicalLon;
    final sunSidereal = posAtSunrise.sunSiderealLon;
    final moonSidereal = posAtSunrise.moonSiderealLon;

    // 2. Tithi at Sunrise: Angular distance between Moon and Sun / 12 degrees
    final diff = (moonLon - sunLon + 360.0) % 360.0;
    final tithiIndex = (diff / 12.0).floor().clamp(0, 29);

    // 3. Nakshatra at Sunrise: Sidereal Moon / 13°20'
    const nakSpan = 360.0 / 27.0; // 13.3333333°
    final nakIndex = (moonSidereal / nakSpan).floor().clamp(0, 26);
    final nakPada = (((moonSidereal % nakSpan) / (nakSpan / 4.0)).floor() % 4) + 1;

    // 4. Yoga at Sunrise: (Sidereal Sun + Sidereal Moon) / 13°20'
    final yogaIndex = (((moonSidereal + sunSidereal) % 360.0) / nakSpan).floor().clamp(0, 26);

    // 5. Karana at Sunrise: (diff / 6°)
    final rawKarana = (diff / 6.0).floor() % 60;
    final karanaIndex = _mapKarana(rawKarana);

    // 6. Moon Rasi (0=Mesha, 1=Vrishabha...)
    final moonRasi = (moonSidereal / 30.0).floor().clamp(0, 11);

    // 7. Samvatsara: 60 year cycle in Telugu calendar
    final samvatsaraIndex = (year - 1987 + 60) % 60;
    final samvatsaram = 'శ్రీ ${_samvatsarasTelugu[samvatsaraIndex]} నామ సంవత్సరం';

    // 8. Ayanam: Uttarayanam vs Dakshinayanam
    final isUttarayanam = (date.month > 1 || (date.month == 1 && date.day >= 15)) &&
        (date.month < 7 || (date.month == 7 && date.day < 16));
    final ayanam = isUttarayanam ? 'ఉత్తరాయణం' : 'దక్షిణాయనం';

    // 9. Ruthu & Masam
    final solarMonthIndex = (sunSidereal / 30.0).floor().clamp(0, 11);
    final masam = _teluguMonths[solarMonthIndex];
    final ruthu = _ruthuvulu[(solarMonthIndex ~/ 2) % 6];
    final paksham = tithiIndex < 15 ? 'శుక్ల పక్షం' : 'కృష్ణ పక్షం';

    // 10. Accurate Root-Finding for Tithi and Nakshatra Transition End-Times
    final tithiResult = _findTithiEndTime(sunrise, location, tithiIndex);
    final nakResult = _findNakshatraEndTime(sunrise, location, nakIndex);

    // 11. Muhurthams & Timings
    final rahu = _calculateRahuKalam(date.weekday, sunrise, sunset);
    final yama = _calculateYamagandam(date.weekday, sunrise, sunset);
    final gulika = _calculateGulikaKalam(date.weekday, sunrise, sunset);
    final abhijit = _calculateAbhijitMuhurtham(sunrise, sunset);
    final durmuhurtham = _calculateDurmuhurtham(date.weekday, sunrise, sunset);
    final brahma = _formatTime(sunrise.subtract(const Duration(minutes: 96)));

    // Classical Varjyam & Amrita Kalam calculated strictly from Nakshatra Pravesha Samayam (Entry Time)
    final varjyamTimings = _calculateCanonicalVarjyamAndAmrita(sunrise, location, nakIndex);
    final varjyam = varjyamTimings.$1;
    final amrita = varjyamTimings.$2;

    // 12. Special Occasion / Festival Detection
    final occasion = _detectFestival(tithiIndex, date, masam, paksham);

    return PanchangamDayData(
      date: date,
      location: location,
      samvatsaram: samvatsaram,
      ayanam: ayanam,
      ruthu: ruthu,
      masam: masam,
      paksham: paksham,
      tithi: _tithisTelugu[tithiIndex],
      tithiEndTime: tithiResult.$4,
      vaaram: _weekdaysTelugu[date.weekday - 1],
      nakshatram: _nakshatrasTelugu[nakIndex],
      nakshatraEndTime: nakResult.$4,
      nakshatraPada: nakPada,
      yogam: _yogasTelugu[yogaIndex],
      karanam: _karanasTelugu[karanaIndex],
      sunriseTime: _formatTime(sunrise),
      sunsetTime: _formatTime(sunset),
      rahuKalam: rahu,
      yamagandam: yama,
      gulikaKalam: gulika,
      abhijitMuhurtham: abhijit,
      amritaKalam: amrita,
      durmuhurtham: durmuhurtham,
      varjyam: varjyam,
      brahmaMuhurtham: brahma,
      moonRasiIndex: moonRasi,
      specialOccasion: occasion,
      samvatsaraIndex: samvatsaraIndex,
      isUttarayanam: isUttarayanam,
      solarMonthIndex: solarMonthIndex,
      ruthuIndex: (solarMonthIndex ~/ 2) % 6,
      masamIndex: solarMonthIndex,
      isShukla: tithiIndex < 15,
      tithiIndex: tithiIndex,
      tithiEndDateTime: tithiResult.$1,
      isTithiNextDaySunrise: tithiResult.$2,
      isTithiTomorrow: tithiResult.$3,
      nakshatraIndex: nakIndex,
      nakshatraEndDateTime: nakResult.$1,
      isNakshatraNextDaySunrise: nakResult.$2,
      isNakshatraTomorrow: nakResult.$3,
      yogaIndex: yogaIndex,
      karanaIndex: karanaIndex,
      weekdayIndex: date.weekday,
    );
  }

  /// Calculates Varjyam and Amrita Kalam strictly from Nakshatra Pravesha Samayam (Entry Time)
  /// per classical Jyotish Shastra (Muhurtha Chintamani, 1599 CE).
  static (String, String) _calculateCanonicalVarjyamAndAmrita(
    DateTime sunrise,
    PanchangamLocation loc,
    int nakIndex,
  ) {
    const nakSpan = 360.0 / 27.0;
    final targetStart = (nakIndex * nakSpan) % 360.0;
    final targetEnd = ((nakIndex + 1) * nakSpan) % 360.0;

    final sunriseUtc = TimezoneHelper.localToUtc(
      localDate: sunrise,
      hour: sunrise.hour,
      minute: sunrise.minute,
      ianaTimezone: loc.ianaTimezone,
      fallbackLatitude: loc.latitude,
      fallbackLongitude: loc.longitude,
    );

    // 1. Find Nakshatra Entry Time (T_entry) by searching backwards up to 30 hours from sunrise
    DateTime entryTime = sunrise.subtract(const Duration(hours: 12)); // fallback
    for (int m = 0; m <= 30 * 60; m += 20) {
      final t1 = sunriseUtc.subtract(Duration(minutes: m + 20));
      final t2 = sunriseUtc.subtract(Duration(minutes: m));

      final p1 = calculatePositionsAt(t1);
      final p2 = calculatePositionsAt(t2);

      if (_angleCrosses(p1.moonSiderealLon, p2.moonSiderealLon, targetStart)) {
        final span = _angleDistance(p1.moonSiderealLon, p2.moonSiderealLon);
        final toTarget = _angleDistance(p1.moonSiderealLon, targetStart);
        final fraction = span > 0.0001 ? (toTarget / span).clamp(0.0, 1.0) : 0.5;
        final minOffset = m + 20 - (fraction * 20.0).round();
        entryTime = sunrise.subtract(Duration(minutes: minOffset));
        break;
      }
    }

    // 2. Find Nakshatra Exit Time (T_exit) by searching forwards up to 30 hours from sunrise
    DateTime exitTime = sunrise.add(const Duration(hours: 12)); // fallback
    for (int m = 0; m <= 30 * 60; m += 20) {
      final t1 = sunriseUtc.add(Duration(minutes: m));
      final t2 = sunriseUtc.add(Duration(minutes: m + 20));

      final p1 = calculatePositionsAt(t1);
      final p2 = calculatePositionsAt(t2);

      if (_angleCrosses(p1.moonSiderealLon, p2.moonSiderealLon, targetEnd)) {
        final span = _angleDistance(p1.moonSiderealLon, p2.moonSiderealLon);
        final toTarget = _angleDistance(p1.moonSiderealLon, targetEnd);
        final fraction = span > 0.0001 ? (toTarget / span).clamp(0.0, 1.0) : 0.5;
        final minOffset = m + (fraction * 20.0).round();
        exitTime = sunrise.add(Duration(minutes: minOffset));
        break;
      }
    }

    // 3. Exact Nakshatra Total Duration
    var nakDurationMinutes = exitTime.difference(entryTime).inMinutes;
    if (nakDurationMinutes < 1000 || nakDurationMinutes > 1800) {
      nakDurationMinutes = 1440; // 60 ghatikas (24 hours) standard fallback
    }

    final startGhatika = _varjyamStartingGhatikas[nakIndex.clamp(0, 26)];

    // Varjyam begins: Entry Time + (Total Duration * Start Ghatika / 60)
    final varjyamStartOffsetMinutes = (nakDurationMinutes * (startGhatika / 60.0)).round();
    final varjyamDurationMinutes = (nakDurationMinutes * (4.0 / 60.0)).round(); // 4 ghatikas (~96 min)

    final varjyamStart = entryTime.add(Duration(minutes: varjyamStartOffsetMinutes));
    final varjyamEnd = varjyamStart.add(Duration(minutes: varjyamDurationMinutes));

    // Amrita Kalam begins: Varjyam Start + (Total Duration * 42 / 60)
    final amritaOffsetMinutes = (nakDurationMinutes * (42.0 / 60.0)).round();
    final amritaStart = varjyamStart.add(Duration(minutes: amritaOffsetMinutes));
    final amritaEnd = amritaStart.add(Duration(minutes: varjyamDurationMinutes));

    return (
      '${_formatTime(varjyamStart)} - ${_formatTime(varjyamEnd)}',
      '${_formatTime(amritaStart)} - ${_formatTime(amritaEnd)}',
    );
  }

  /// Numerical root-finding for exact minute of Tithi transition
  static (DateTime?, bool, bool, String) _findTithiEndTime(DateTime sunrise, PanchangamLocation loc, int currentTithi) {
    final targetAngle = ((currentTithi + 1) * 12.0) % 360.0;
    final sunriseUtc = TimezoneHelper.localToUtc(
      localDate: sunrise,
      hour: sunrise.hour,
      minute: sunrise.minute,
      ianaTimezone: loc.ianaTimezone,
      fallbackLatitude: loc.latitude,
      fallbackLongitude: loc.longitude,
    );

    DateTime? crossingTime;

    for (int m = 0; m <= 28 * 60; m += 20) {
      final t1 = sunriseUtc.add(Duration(minutes: m));
      final t2 = sunriseUtc.add(Duration(minutes: m + 20));

      final p1 = calculatePositionsAt(t1);
      final p2 = calculatePositionsAt(t2);

      final diff1 = (p1.moonTropicalLon - p1.sunTropicalLon + 360.0) % 360.0;
      final diff2 = (p2.moonTropicalLon - p2.sunTropicalLon + 360.0) % 360.0;

      if (_angleCrosses(diff1, diff2, targetAngle)) {
        final span = _angleDistance(diff1, diff2);
        final toTarget = _angleDistance(diff1, targetAngle);
        final fraction = span > 0.0001 ? (toTarget / span).clamp(0.0, 1.0) : 0.5;
        final exactMinOffset = m + (fraction * 20.0).round();
        crossingTime = sunrise.add(Duration(minutes: exactMinOffset));
        break;
      }
    }

    if (crossingTime == null) {
      return (null, true, false, 'మరుసటి రోజు సూర్యోదయం వరకు');
    }

    if (crossingTime.day != sunrise.day) {
      return (crossingTime, false, true, 'రేపు ${_formatTime(crossingTime)} వరకు');
    }
    return (crossingTime, false, false, '${_formatTime(crossingTime)} వరకు');
  }

  /// Numerical root-finding for exact minute of Nakshatra transition
  static (DateTime?, bool, bool, String) _findNakshatraEndTime(DateTime sunrise, PanchangamLocation loc, int currentNak) {
    const nakSpan = 360.0 / 27.0;
    final targetAngle = ((currentNak + 1) * nakSpan) % 360.0;
    final sunriseUtc = TimezoneHelper.localToUtc(
      localDate: sunrise,
      hour: sunrise.hour,
      minute: sunrise.minute,
      ianaTimezone: loc.ianaTimezone,
      fallbackLatitude: loc.latitude,
      fallbackLongitude: loc.longitude,
    );

    DateTime? crossingTime;

    for (int m = 0; m <= 28 * 60; m += 20) {
      final t1 = sunriseUtc.add(Duration(minutes: m));
      final t2 = sunriseUtc.add(Duration(minutes: m + 20));

      final p1 = calculatePositionsAt(t1);
      final p2 = calculatePositionsAt(t2);

      final diff1 = p1.moonSiderealLon;
      final diff2 = p2.moonSiderealLon;

      if (_angleCrosses(diff1, diff2, targetAngle)) {
        final span = _angleDistance(diff1, diff2);
        final toTarget = _angleDistance(diff1, targetAngle);
        final fraction = span > 0.0001 ? (toTarget / span).clamp(0.0, 1.0) : 0.5;
        final exactMinOffset = m + (fraction * 20.0).round();
        crossingTime = sunrise.add(Duration(minutes: exactMinOffset));
        break;
      }
    }

    if (crossingTime == null) {
      return (null, true, false, 'మరుసటి రోజు సూర్యోదయం వరకు');
    }

    if (crossingTime.day != sunrise.day) {
      return (crossingTime, false, true, 'రేపు ${_formatTime(crossingTime)} వరకు');
    }
    return (crossingTime, false, false, '${_formatTime(crossingTime)} వరకు');
  }

  static bool _angleCrosses(double a1, double a2, double target) {
    if (a2 < a1) a2 += 360.0;
    var t = target;
    if (t < a1) t += 360.0;
    return t >= a1 && t <= a2;
  }

  static double _angleDistance(double from, double to) {
    var diff = (to - from) % 360.0;
    if (diff < 0) diff += 360.0;
    return diff;
  }

  /// Calculates Daily Rasi Phalalu for all 12 signs based on Gochara transit
  static List<RasiPhalamData> calculateAllRasiPhalalu(PanchangamDayData panchangam) {
    final transitMoonRasi = panchangam.moonRasiIndex;

    return List.generate(12, (index) {
      final house = ((transitMoonRasi - index + 12) % 12) + 1;
      final isChandrashtamam = house == 8;
      final info = _generateVedicRasiDetails(index, house, panchangam.date.weekday);

      return RasiPhalamData(
        rasiIndex: index,
        rasiTelugu: _rasisTelugu[index],
        rasiEnglish: _rasisEnglish[index],
        symbol: _rasiSymbols[index],
        generalOverview: info.$1,
        careerWork: info.$2,
        wealthFinance: info.$3,
        healthFamily: info.$4,
        luckyNumber: info.$5,
        luckyColor: info.$6,
        favorableDirection: info.$7,
        isChandrashtamam: isChandrashtamam,
        remedyDevata: info.$8,
        favorableRating: isChandrashtamam ? 2 : (house == 1 || house == 11 || house == 6 || house == 10 ? 5 : 4),
        houseCategory: info.$9,
        luckyColorIndex: info.$10,
        favorableDirectionIndex: info.$11,
        remedyDevataIndex: info.$12,
      );
    });
  }

  /// Calculates upcoming popular festivals
  static List<FestivalEventData> getUpcomingFestivals(DateTime fromDate) {
    final list = <FestivalEventData>[];
    for (int i = 0; i < 30; i++) {
      final checkDate = fromDate.add(Duration(days: i));
      final p = calculatePanchangam(forDate: checkDate);
      if (p.specialOccasion != null) {
        final fIdx = _detectFestivalIndex(p.tithiIndex, checkDate, p.masamIndex);
        list.add(FestivalEventData(
          titleTelugu: p.specialOccasion!,
          titleEnglish: p.specialOccasion!,
          date: checkDate,
          significanceTelugu: 'వ్రతములు, పూజలకు మరియు దానధర్మాలకు అత్యంత పవిత్రమైన పుణ్యదినం.',
          significanceEnglish: 'Highly auspicious day for prayer, temple visits and charity.',
          badgeText: i == 0 ? 'ఈరోజు' : (i == 1 ? 'రేపు' : '$i రోజుల్లో'),
          festivalIndex: fIdx,
          daysAway: i,
        ));
      }
    }
    return list;
  }

  // --- INTERNAL MATHEMATICAL & ASTRONOMICAL HELPERS ---

  static double _degToRad(double deg) => deg * (math.pi / 180.0);
  static double _radToDeg(double rad) => rad * (180.0 / math.pi);

  static int _mapKarana(int raw) {
    if (raw == 0) return 10; // Kinstughna
    if (raw >= 57) {
      if (raw == 57) return 7; // Shakuni
      if (raw == 58) return 8; // Chatushpada
      return 9; // Naga
    }
    return (raw - 1) % 7; // 7 movable karanas (Bava to Vishti)
  }

  /// Astronomical Sunrise and Sunset with -50' atmospheric refraction + semi-diameter
  /// and dynamic IANA timezone offset
  static (DateTime, DateTime) _calculateSunTimes(DateTime date, PanchangamLocation loc) {
    final doy = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    final b = _degToRad(360.0 * (doy - 81) / 365.0);
    final decl = _degToRad(23.45 * math.sin(b));
    final e = 9.87 * math.sin(2 * b) - 7.53 * math.cos(b) - 1.5 * math.sin(b);

    final latR = _degToRad(loc.latitude);
    // -0.8333 degrees = -50 arcminutes (refraction 34' + solar disc 16')
    final cosHa = (math.sin(_degToRad(-0.8333)) - math.sin(latR) * math.sin(decl)) /
        (math.cos(latR) * math.cos(decl));

    final clampedCosHa = cosHa.clamp(-1.0, 1.0);
    final ha = _radToDeg(math.acos(clampedCosHa));

    final tzOffset = TimezoneHelper.getTimezoneOffsetHours(
      forDate: date,
      ianaTimezone: loc.ianaTimezone,
      fallbackLatitude: loc.latitude,
      fallbackLongitude: loc.longitude,
    );

    final solarNoon = 12.0 - (loc.longitude / 15.0) + tzOffset - (e / 60.0);

    final sunriseHours = solarNoon - (ha / 15.0);
    final sunsetHours = solarNoon + (ha / 15.0);

    final srMin = (sunriseHours * 60).round();
    final ssMin = (sunsetHours * 60).round();

    final sunriseDt = DateTime(date.year, date.month, date.day, srMin ~/ 60, srMin % 60);
    final sunsetDt = DateTime(date.year, date.month, date.day, ssMin ~/ 60, ssMin % 60);

    return (sunriseDt, sunsetDt);
  }

  static String _calculateRahuKalam(int weekday, DateTime sunrise, DateTime sunset) {
    final dayMinutes = sunset.difference(sunrise).inMinutes;
    final partMinutes = dayMinutes / 8.0;

    final partIndex = switch (weekday) {
      7 => 7, // Sun
      1 => 1, // Mon
      2 => 6, // Tue
      3 => 4, // Wed
      4 => 5, // Thu
      5 => 3, // Fri
      6 => 2, // Sat
      _ => 1,
    };

    final start = sunrise.add(Duration(minutes: (partIndex * partMinutes).round()));
    final end = start.add(Duration(minutes: partMinutes.round()));
    return '${_formatTime(start)} - ${_formatTime(end)}';
  }

  static String _calculateYamagandam(int weekday, DateTime sunrise, DateTime sunset) {
    final dayMinutes = sunset.difference(sunrise).inMinutes;
    final partMinutes = dayMinutes / 8.0;

    final partIndex = switch (weekday) {
      7 => 4,
      1 => 3,
      2 => 2,
      3 => 1,
      4 => 0,
      5 => 6,
      6 => 5,
      _ => 2,
    };

    final start = sunrise.add(Duration(minutes: (partIndex * partMinutes).round()));
    final end = start.add(Duration(minutes: partMinutes.round()));
    return '${_formatTime(start)} - ${_formatTime(end)}';
  }

  static String _calculateGulikaKalam(int weekday, DateTime sunrise, DateTime sunset) {
    final dayMinutes = sunset.difference(sunrise).inMinutes;
    final partMinutes = dayMinutes / 8.0;

    final partIndex = switch (weekday) {
      7 => 6,
      1 => 5,
      2 => 4,
      3 => 3,
      4 => 2,
      5 => 1,
      6 => 0,
      _ => 6,
    };

    final start = sunrise.add(Duration(minutes: (partIndex * partMinutes).round()));
    final end = start.add(Duration(minutes: partMinutes.round()));
    return '${_formatTime(start)} - ${_formatTime(end)}';
  }

  static String _calculateAbhijitMuhurtham(DateTime sunrise, DateTime sunset) {
    final dayMinutes = sunset.difference(sunrise).inMinutes;
    final muhurthaLen = dayMinutes / 15.0; // 8th Muhurtha out of 15
    final start = sunrise.add(Duration(minutes: (7 * muhurthaLen).round()));
    final end = start.add(Duration(minutes: muhurthaLen.round()));
    return '${_formatTime(start)} - ${_formatTime(end)}';
  }

  static String _calculateDurmuhurtham(int weekday, DateTime sunrise, DateTime sunset) {
    final dayMinutes = sunset.difference(sunrise).inMinutes;
    final muhurthaLen = dayMinutes / 15.0;
    final offsetIndex = switch (weekday) {
      1 => 8, // Mon: 9th muhurtha
      2 => 3, // Tue: 4th & 11th
      3 => 7, // Wed: 8th
      4 => 5, // Thu: 6th & 12th
      5 => 3, // Fri: 4th
      6 => 1, // Sat: 2nd
      7 => 13, // Sun: 14th
      _ => 8,
    };
    final start = sunrise.add(Duration(minutes: (offsetIndex * muhurthaLen).round()));
    final end = start.add(Duration(minutes: muhurthaLen.round()));
    return '${_formatTime(start)} - ${_formatTime(end)}';
  }

  static String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute $ampm';
  }

  static int _detectFestivalIndex(int tithi, DateTime dt, int masamIndex) {
    if (tithi == 10 || tithi == 25) return 0;
    if (tithi == 12 || tithi == 27) return 1;
    if (tithi == 14) return masamIndex == 7 ? 2 : 3;
    if (tithi == 29) return masamIndex == 6 ? 4 : 5;
    if (tithi == 3 || tithi == 18) return 6;
    if (dt.month == 1 && dt.day == 14) return 7;
    if (dt.month == 1 && dt.day == 15) return 8;
    if (dt.month == 1 && dt.day == 16) return 9;
    return 0;
  }

  static String? _detectFestival(int tithi, DateTime dt, String masam, String paksham) {
    if (tithi == 10 || tithi == 25) return 'శుభ ఏకాదశి వ్రతం';
    if (tithi == 12 || tithi == 27) return 'ప్రదోష వ్రతం';
    if (tithi == 14) return masam == 'కార్తీకం' ? 'కార్తీక పౌర్ణమి / జ్వాలా తోరణం' : 'పౌర్ణమి పుణ్యదినం';
    if (tithi == 29) return masam == 'ఆశ్వయుజం' ? 'దీపావళి అమావాస్య' : 'అమావాస్య పితృదినం';
    if (tithi == 3 || tithi == 18) return 'సంకష్టహర చతుర్థి';
    if (dt.month == 1 && dt.day == 14) return 'భోగి పండగ';
    if (dt.month == 1 && dt.day == 15) return 'మకర సంక్రాంతి';
    if (dt.month == 1 && dt.day == 16) return 'కనుమ పండగ';
    return null;
  }

  static (String, String, String, String, int, String, String, String, int, int, int, int)
      _generateVedicRasiDetails(int rasiIndex, int house, int weekday) {
    if (house == 8) {
      return (
        'నేడు మీకు చంద్రాష్టమ ప్రభావం ఉంది. ముఖ్యమైన నిర్ణయాలు, నూతన ఒప్పందాలు మరియు దూర ప్రయాణాలు వాయిదా వేయడం శ్రేయస్కరం.',
        'కార్యాలయంలో అధికారులతో లేదా సహోద్యోగులతో వాదనలకు దూరంగా ఉండండి. బాధ్యతలను ఏకాగ్రతతో పూర్తి చేయండి.',
        'ఆర్థిక లావాదేవీలలో అప్రమత్తత అవసరం. అపరిచితులకు రుణాలు ఇవ్వడం లేదా అనవసర ఖర్చులు చేయడం సరికాదు.',
        'కుటుంబంలో మనశ్శాంతి కోసం సంయమనం పాటించండి. స్వల్ప మానసిక ఒత్తిడి లేదా అలసట కలగవచ్చు.',
        8,
        'తెలుపు (White)',
        'ఉత్తరం (North)',
        'శివ పంచాక్షరీ జపం లేదా హనుమాన్ చాలీసా పారాయణం శుభకరం.',
        0, // houseCategory: Chandrashtamam
        0, // luckyColorIndex: White
        2, // favorableDirectionIndex: North
        0, // remedyDevataIndex: Shiva/Hanuman
      );
    }

    if (house == 1 || house == 11) {
      return (
        'గ్రహబలం సంపూర్ణంగా అనుకూలిస్తోంది. చేపట్టిన పనులలో ఆశించిన విజయం లభిస్తుంది. ఆత్మవిశ్వాసంతో ముందడుగు వేయండి.',
        'ఉద్యోగంలో పదోన్నతి లేదా ప్రశంసలు లభించే అవకాశాలు ఉన్నాయి. వ్యాపారస్తులకు నూతన లాభదాయక ఒప్పందాలు కుదురుతాయి.',
        'ధనలాభం విశేషంగా ఉంటుంది. దీర్ఘకాలికంగా నిలిచిపోయిన బకాయిలు చేతికి అందుతాయి.',
        'కుటుంబంలో శుభకార్య చర్చలు జరుగుతాయి. ఆరోగ్యం ఉత్తమంగా ఉంటుంది.',
        (rasiIndex * 2 + 3) % 9 + 1,
        'పసుపు లేదా గోల్డ్ (Yellow/Gold)',
        'తూర్పు (East)',
        'శ్రీ వేంకటేశ్వర స్వామి లేదా శ్రీ లక్ష్మీ దేవి ఆరాధన శ్రేయస్కరం.',
        1, // houseCategory: High Success
        1, // luckyColorIndex: Yellow/Gold
        0, // favorableDirectionIndex: East
        1, // remedyDevataIndex: Venkateswara/Lakshmi
      );
    }

    if (house == 10 || house == 6) {
      return (
        'కార్యసిద్ధి మరియు ప్రత్యర్థులపై విజయం సాధిస్తారు. సమాజంలో మీ మాటకు విలువ పెరుగుతుంది.',
        'ఉద్యోగస్తులకు నూతన బాధ్యతలు వస్తాయి. వ్యాపారంలో శ్రమకు తగిన విశేష ఫలితం దక్కుతుంది.',
        'ఆదాయం సంతృప్తికరంగా ఉంటుంది. స్థిరాస్తి లేదా నూతన వస్తువుల కొనుగోలుకు అనుకూల సమయం.',
        'కుటుంబ సభ్యుల నుండి సంపూర్ణ మద్దతు లభిస్తుంది. ఉత్సాహంగా ఉంటారు.',
        (rasiIndex * 3 + 1) % 9 + 1,
        'ఎరుపు లేదా కాషాయం (Red/Orange)',
        'ఈశాన్యం (North-East)',
        'శ్రీ సుబ్రహ్మణ్య స్వామి లేదా ఆంజనేయ స్వామి దర్శనం శుభకరం.',
        2, // houseCategory: Career / Recognition
        2, // luckyColorIndex: Red/Orange
        1, // favorableDirectionIndex: North-East
        2, // remedyDevataIndex: Subrahmanya/Anjaneya
      );
    }

    return (
      'దినచర్య సాధారణంగా, ప్రశాంతంగా సాగుతుంది. ప్రణాళికాబద్ధంగా పనిచేస్తే ఫలితాలు సానుకూలంగా ఉంటాయి.',
      'ఉద్యోగంలో సాధారణ అనుకూలత ఉంటుంది. సహచరులతో సఖ్యతగా మెలగడం మంచిది.',
      'ఖర్చులు ఆదాయానికి తగినట్టుగా ఉంటాయి. పొదుపుపై దృష్టి సారించడం మంచిది.',
      'కుటుంబ సభ్యులతో ఆనందంగా గడుపుతారు. సమయానికి ఆహారం తీసుకోవడం శ్రేయస్కరం.',
      (rasiIndex + weekday) % 9 + 1,
      'ఆకుపచ్చ లేదా లేత నీలం (Green/Blue)',
      'పడమర (West)',
      'ఇష్టదేవతా దర్శనం మరియు గాయత్రీ మంత్ర జపం శాంతిని ప్రసాదిస్తాయి.',
      3, // houseCategory: Normal/Steady
      3, // luckyColorIndex: Green
      3, // favorableDirectionIndex: West
      3, // remedyDevataIndex: Navagraha/Ishta Devata
    );
  }
}
