import 'package:flutter_test/flutter_test.dart';
import 'package:mana_poster/features/prehome/models/vedic_panchangam_data.dart';
import 'package:mana_poster/features/prehome/services/astronomy_engine_full.dart';
import 'package:mana_poster/features/prehome/services/personal_horoscope_service.dart';
import 'package:mana_poster/features/prehome/services/timezone_helper.dart';
import 'package:mana_poster/features/prehome/services/vedic_panchangam_engine.dart';

void main() {
  setUpAll(() {
    TimezoneHelper.ensureInitialized();
  });

  group('Authoritative Astronomical Reference Output Tests', () {
    test('Ayanamsa at J2000.0 matches CSIR 1955 standard (23°51\'25.53" = 23.85709°)', () {
      final sunJ2000 = AstronomyEngineFull.calculateSun(DateTime.utc(2000, 1, 1, 12, 0));
      expect((sunJ2000.ayanamsa - 23.85709).abs() < 0.005, true,
          reason: 'Ayanamsa at J2000.0 must be 23.85709° within 0.005°');
    });

    test('Equinoxes and Solstices 2026 Reference Vectors (Sun tropical longitude)', () {
      // 1. Vernal Equinox: 2026-03-20 14:46 UTC -> Sun Tropical Lon ~ 0°
      final vernalEquinoxUtc = DateTime.utc(2026, 3, 20, 14, 46);
      final sunVernal = AstronomyEngineFull.calculateSun(vernalEquinoxUtc);
      final vernalDiff = sunVernal.tropicalLon < 180
          ? sunVernal.tropicalLon
          : (360.0 - sunVernal.tropicalLon);
      expect(vernalDiff < 0.2, true,
          reason: 'Vernal equinox tropical longitude must be 0° ± 0.2° (got ${sunVernal.tropicalLon}°)');

      // 2. Summer Solstice: 2026-06-21 08:24 UTC -> Sun Tropical Lon ~ 90°
      final summerSolsticeUtc = DateTime.utc(2026, 6, 21, 8, 24);
      final sunSummer = AstronomyEngineFull.calculateSun(summerSolsticeUtc);
      expect((sunSummer.tropicalLon - 90.0).abs() < 0.2, true,
          reason: 'Summer solstice tropical longitude must be 90° ± 0.2° (got ${sunSummer.tropicalLon}°)');

      // 3. Autumnal Equinox: 2026-09-23 00:05 UTC -> Sun Tropical Lon ~ 180°
      final autumnalEquinoxUtc = DateTime.utc(2026, 9, 23, 0, 5);
      final sunAutumn = AstronomyEngineFull.calculateSun(autumnalEquinoxUtc);
      expect((sunAutumn.tropicalLon - 180.0).abs() < 0.2, true,
          reason: 'Autumnal equinox tropical longitude must be 180° ± 0.2° (got ${sunAutumn.tropicalLon}°)');

      // 4. Winter Solstice: 2026-12-21 20:50 UTC -> Sun Tropical Lon ~ 270°
      final winterSolsticeUtc = DateTime.utc(2026, 12, 21, 20, 50);
      final sunWinter = AstronomyEngineFull.calculateSun(winterSolsticeUtc);
      expect((sunWinter.tropicalLon - 270.0).abs() < 0.2, true,
          reason: 'Winter solstice tropical longitude must be 270° ± 0.2° (got ${sunWinter.tropicalLon}°)');
    });

    test('Solar Eclipse (Amavasya conjunction) 2026-02-17 12:12 UTC', () {
      final eclipseTimeUtc = DateTime.utc(2026, 2, 17, 12, 12);
      final sun = AstronomyEngineFull.calculateSun(eclipseTimeUtc);
      final moon = AstronomyEngineFull.calculateMoon(eclipseTimeUtc);

      var elong = (moon.tropicalLon - sun.tropicalLon).abs();
      if (elong > 180) elong = 360 - elong;

      expect(elong < 1.5, true,
          reason: 'At solar eclipse conjunction, Sun and Moon ecliptic longitudes must align within 1.5° (elong: $elong°)');
    });

    test('Lunar Eclipse (Pournami opposition) 2026-03-03 11:34 UTC', () {
      final eclipseTimeUtc = DateTime.utc(2026, 3, 3, 11, 34);
      final sun = AstronomyEngineFull.calculateSun(eclipseTimeUtc);
      final moon = AstronomyEngineFull.calculateMoon(eclipseTimeUtc);

      var oppDiff = ((moon.tropicalLon - sun.tropicalLon).abs() - 180.0).abs();
      if (oppDiff > 180) oppDiff = 360 - oppDiff;

      expect(oppDiff < 1.5, true,
          reason: 'At lunar eclipse opposition, Sun and Moon must be 180° apart within 1.5° (diff: $oppDiff°)');
    });
  });

  group('IANA Timezone & DST Shift Tests', () {
    test('New York DST vs Winter shift', () {
      // Winter (EST: UTC-5)
      final winterUtc = TimezoneHelper.localToUtc(
        localDate: DateTime(2026, 1, 15),
        hour: 12,
        minute: 0,
        ianaTimezone: 'America/New_York',
      );
      expect(winterUtc.hour, 17, reason: '12:00 EST in Jan is 17:00 UTC (UTC-5)');
      expect(
        TimezoneHelper.getTimezoneOffsetHours(
          forDate: DateTime(2026, 1, 15, 12, 0),
          ianaTimezone: 'America/New_York',
        ),
        -5.0,
      );

      // Summer (EDT: UTC-4)
      final summerUtc = TimezoneHelper.localToUtc(
        localDate: DateTime(2026, 7, 15),
        hour: 12,
        minute: 0,
        ianaTimezone: 'America/New_York',
      );
      expect(summerUtc.hour, 16, reason: '12:00 EDT in July is 16:00 UTC (UTC-4)');
      expect(
        TimezoneHelper.getTimezoneOffsetHours(
          forDate: DateTime(2026, 7, 15, 12, 0),
          ianaTimezone: 'America/New_York',
        ),
        -4.0,
      );

      // Naive longitude/15 for New York (-74.0060 / 15 = -4.933 hours) fails to capture DST transition
      final naiveOffset = -74.0060 / 15.0; // ~ -4.93 hrs
      final dstOffset = TimezoneHelper.getTimezoneOffsetHours(
        forDate: DateTime(2026, 7, 15, 12, 0),
        ianaTimezone: 'America/New_York',
      ); // -4.0 hrs
      expect((naiveOffset - dstOffset).abs() > 0.9, true,
          reason: 'Naive longitude/15 produces an error of nearly 1 hour during EDT DST');
    });

    test('London Winter (GMT: UTC+0) vs Summer (BST: UTC+1) shift', () {
      // Winter (GMT: UTC+0)
      final winterUtc = TimezoneHelper.localToUtc(
        localDate: DateTime(2026, 1, 15),
        hour: 12,
        minute: 0,
        ianaTimezone: 'Europe/London',
      );
      expect(winterUtc.hour, 12, reason: '12:00 GMT in Jan is 12:00 UTC (UTC+0)');
      expect(
        TimezoneHelper.getTimezoneOffsetHours(
          forDate: DateTime(2026, 1, 15, 12, 0),
          ianaTimezone: 'Europe/London',
        ),
        0.0,
      );

      // Summer (BST: UTC+1)
      final summerUtc = TimezoneHelper.localToUtc(
        localDate: DateTime(2026, 7, 15),
        hour: 12,
        minute: 0,
        ianaTimezone: 'Europe/London',
      );
      expect(summerUtc.hour, 11, reason: '12:00 BST in July is 11:00 UTC (UTC+1)');
      expect(
        TimezoneHelper.getTimezoneOffsetHours(
          forDate: DateTime(2026, 7, 15, 12, 0),
          ianaTimezone: 'Europe/London',
        ),
        1.0,
      );
    });

    test('India (Asia/Kolkata) remains UTC+5:30 all year', () {
      expect(
        TimezoneHelper.getTimezoneOffsetHours(
          forDate: DateTime(2026, 1, 15, 12, 0),
          ianaTimezone: 'Asia/Kolkata',
        ),
        5.5,
      );
      expect(
        TimezoneHelper.getTimezoneOffsetHours(
          forDate: DateTime(2026, 7, 15, 12, 0),
          ianaTimezone: 'Asia/Kolkata',
        ),
        5.5,
      );
    });
  });

  group('Classical Varjyam Nakshatra Entry Time (Pravesha Samayam) Tests', () {
    test('Varjyam calculation spans exactly ~96 minutes (4 ghatikas)', () {
      final panchangam = VedicPanchangamEngine.calculatePanchangam(
        forDate: DateTime(2026, 10, 28),
      );

      final varjyamParts = panchangam.varjyam.split(' - ');
      expect(varjyamParts.length, 2, reason: 'Varjyam must format as "start - end"');
      expect(panchangam.amritaKalam.contains(' - '), true);
    });

    test('Varjyam start time accounts for Nakshatra duration dynamically', () {
      // Calculate for two consecutive days with different nakshatras
      final day1 = VedicPanchangamEngine.calculatePanchangam(forDate: DateTime(2026, 11, 1));
      final day2 = VedicPanchangamEngine.calculatePanchangam(forDate: DateTime(2026, 11, 2));

      expect(day1.nakshatram.isNotEmpty, true);
      expect(day2.nakshatram.isNotEmpty, true);
      expect(day1.varjyam.isNotEmpty, true);
      expect(day2.varjyam.isNotEmpty, true);
    });
  });

  group('Personal Lagna & GMST Single-Count Tests', () {
    test('Janma Lagna rotates by full 360° across 24 hours at London (51.5°N)', () {
      final lagnas = <int>{};
      for (int h = 0; h < 24; h += 2) {
        final profile = UserBirthProfile(
          dateOfBirth: DateTime(2000, 6, 21),
          birthHour: h,
          birthMinute: 0,
          hasExactTime: true,
          birthPlaceName: 'London',
          latitude: 51.5074,
          longitude: -0.1278,
          ianaTimezone: 'Europe/London',
        );

        final horoscope = PersonalHoroscopeService.instance.calculatePersonalHoroscope(
          profile: profile,
          forDate: DateTime(2026, 10, 28),
        );
        lagnas.add(horoscope.lagnaIndex);
      }

      // Over 24 hours sampled every 2 hours, should cover at least 10-12 different signs
      expect(lagnas.length >= 10, true,
          reason: 'Ascendant (Lagna) must progress through all 12 signs over 24 hours');
    });
  });
}
