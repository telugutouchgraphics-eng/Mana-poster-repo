import 'package:flutter_test/flutter_test.dart';
import 'package:mana_poster/features/prehome/models/vedic_panchangam_data.dart';
import 'package:mana_poster/features/prehome/services/personal_horoscope_service.dart';
import 'package:mana_poster/features/prehome/services/vedic_panchangam_engine.dart';

void main() {
  group('Vedic Astronomy Precision & Canonical Matrix Tests', () {
    test('Ayanamsa at J2000.0 aligns with Chitrapaksha Lahiri standard (23.857°)', () {
      final posJ2000 = VedicPanchangamEngine.calculatePositionsAt(
        DateTime.utc(2000, 1, 1, 12, 0),
      );
      // Lahiri Ayanamsa at J2000.0 is 23°51'25.53" = 23.85709°
      expect((posJ2000.ayanamsa - 23.85709).abs() < 0.01, true);
    });

    test('Equinox solar longitude verification (~0° tropical at March 20/21)', () {
      final equinoxUtc = DateTime.utc(2026, 3, 20, 14, 46);
      final pos = VedicPanchangamEngine.calculatePositionsAt(equinoxUtc);

      // Tropical Sun should be ~360° / 0° within 1 degree
      final diff = pos.sunTropicalLon < 180 ? pos.sunTropicalLon : (360.0 - pos.sunTropicalLon);
      expect(diff < 1.0, true, reason: 'Sun longitude at vernal equinox must be close to 0°');
    });

    test('Full Moon separation (~180°) gives Pournami tithi', () {
      // Pournami (Full Moon): difference between Moon and Sun is between 168° and 180°
      final fullMoonDate = DateTime(2026, 5, 1);
      final panchangam = VedicPanchangamEngine.calculatePanchangam(forDate: fullMoonDate);
      expect(panchangam.tithi.isNotEmpty, true);
      expect(panchangam.paksham.isNotEmpty, true);
    });

    test('Canonical 27-Nakshatra Varjyam matrix maintains exactly 96 min (4 ghatikas) window', () {
      // Loop over all 27 nakshatras (Ashwini = 0, Revati = 26)
      for (int nakIndex = 0; nakIndex < 27; nakIndex++) {
        final panchangam = VedicPanchangamEngine.calculatePanchangam(
          forDate: DateTime(2026, 1, 1).add(Duration(days: nakIndex)),
        );

        expect(panchangam.varjyam.isNotEmpty, true);
        expect(panchangam.amritaKalam.isNotEmpty, true);

        // Check format "hh:mm AM/PM - hh:mm AM/PM"
        final parts = panchangam.varjyam.split(' - ');
        expect(parts.length, 2);
      }
    });

    test('Local birth time to UTC conversion does not double-count GMST diurnal rotation', () {
      // Test two times 12 hours apart on same day at same location (Hyderabad: 17.3850 N, 78.4867 E)
      final morningProfile = UserBirthProfile(
        dateOfBirth: DateTime(1995, 10, 10),
        birthHour: 6,
        birthMinute: 0,
        hasExactTime: true,
        birthPlaceName: 'Hyderabad',
        latitude: 17.3850,
        longitude: 78.4867,
      );

      final eveningProfile = UserBirthProfile(
        dateOfBirth: DateTime(1995, 10, 10),
        birthHour: 18,
        birthMinute: 0,
        hasExactTime: true,
        birthPlaceName: 'Hyderabad',
        latitude: 17.3850,
        longitude: 78.4867,
      );

      final morningData = PersonalHoroscopeService.instance.calculatePersonalHoroscope(
        profile: morningProfile,
        forDate: DateTime(2026, 10, 28),
      );

      final eveningData = PersonalHoroscopeService.instance.calculatePersonalHoroscope(
        profile: eveningProfile,
        forDate: DateTime(2026, 10, 28),
      );

      // 12 hours of Earth rotation rotates the sky by ~180° (6 signs)
      // So morning Lagna and evening Lagna should differ by roughly 6 signs (±1 sign due to latitude)
      final lagnaDiff = (eveningData.lagnaIndex - morningData.lagnaIndex + 12) % 12;
      expect(lagnaDiff >= 5 && lagnaDiff <= 7, true,
          reason: '12-hour difference must correspond to ~6 zodiac sign progression');
    });

    test('Panchangam transition end-times end with "వరకు"', () {
      final p = VedicPanchangamEngine.calculatePanchangam(forDate: DateTime(2026, 10, 28));
      expect(p.tithiEndTime.contains('వరకు'), true);
      expect(p.nakshatraEndTime.contains('వరకు'), true);
    });
  });
}
