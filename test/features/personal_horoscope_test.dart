import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mana_poster/features/prehome/models/vedic_panchangam_data.dart';
import 'package:mana_poster/features/prehome/services/personal_horoscope_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PersonalHoroscopeService Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
    });

    test('Calculates authentic Kundali from DOB, Time, and Place', () {
      final profile = UserBirthProfile(
        dateOfBirth: DateTime(1995, 8, 15),
        birthHour: 7,
        birthMinute: 30,
        hasExactTime: true,
        birthPlaceName: 'Hyderabad',
        latitude: 17.3850,
        longitude: 78.4867,
      );

      final data = PersonalHoroscopeService.instance.calculatePersonalHoroscope(
        profile: profile,
        forDate: DateTime(2026, 10, 28),
      );

      // Verify Lagna, Rasi, Nakshatra
      expect(data.lagnaNameTelugu.isNotEmpty, true);
      expect(data.lagnaNameEnglish.isNotEmpty, true);
      expect(data.janmaRasiTelugu.isNotEmpty, true);
      expect(data.janmaRasiEnglish.isNotEmpty, true);
      expect(data.janmaNakshatraTelugu.isNotEmpty, true);
      expect(data.janmaNakshatraEnglish.isNotEmpty, true);
      expect(data.nakshatraPada >= 1 && data.nakshatraPada <= 4, true);

      // Verify Vimshottari Mahadasha & Antardasha
      expect(data.runningMahaDashaLordTelugu.contains('మహాదశ'), true);
      expect(data.runningMahaDashaLordEnglish.contains('Maha Dasha'), true);
      expect(data.runningAntarDashaLordTelugu.contains('అంతర్దశ'), true);
      expect(data.runningAntarDashaLordEnglish.contains('Antar Dasha'), true);
      expect(data.dashaYearsRemaining >= 0.0, true);

      // Verify Gochara & Transit
      expect(data.sadeSatiStatusTelugu.isNotEmpty, true);
      expect(data.guruBalamStatusTelugu.isNotEmpty, true);

      // Verify Daily Score is reasonable and clamped
      expect(data.dailyAuspiciousScore >= 20 && data.dailyAuspiciousScore <= 95, true);

      // Verify 4 Life Spheres
      expect(data.careerWorkTelugu.isNotEmpty, true);
      expect(data.wealthFinanceTelugu.isNotEmpty, true);
      expect(data.healthWellnessTelugu.isNotEmpty, true);
      expect(data.familyRelationshipsTelugu.isNotEmpty, true);

      // Verify Remedy & Disclaimer
      expect(data.remedyDevataTelugu.isNotEmpty, true);
      expect(data.remedyMantraTelugu.isNotEmpty, true);
      expect(data.disclaimerTelugu.contains('జ్యోతిష్య ఫలితాలు'), true);
      expect(data.isBirthTimeEstimated, false);
    });

    test('Gracefully handles unknown birth time with Chandra Lagna fallback', () {
      final profile = UserBirthProfile(
        dateOfBirth: DateTime(1998, 12, 25),
        hasExactTime: false,
        birthPlaceName: 'Visakhapatnam',
        latitude: 17.6868,
        longitude: 83.2185,
      );

      final data = PersonalHoroscopeService.instance.calculatePersonalHoroscope(
        profile: profile,
        forDate: DateTime(2026, 10, 28),
      );

      expect(data.isBirthTimeEstimated, true);
      expect(data.lagnaNameTelugu, data.janmaRasiTelugu); // Falls back to Chandra Lagna
    });

    test('Privacy & Erasure: Save, load, and delete profile locally', () async {
      final profile = UserBirthProfile(
        dateOfBirth: DateTime(1990, 1, 1),
        birthHour: 10,
        birthMinute: 15,
        birthPlaceName: 'Vijayawada',
        latitude: 16.5062,
        longitude: 80.6480,
      );

      // Save
      final saved = await PersonalHoroscopeService.instance.saveBirthProfile(profile);
      expect(saved, true);

      // Load
      final loaded = await PersonalHoroscopeService.instance.loadBirthProfile();
      expect(loaded, isNotNull);
      expect(loaded!.birthPlaceName, 'Vijayawada');
      expect(loaded.birthHour, 10);
      expect(loaded.birthMinute, 15);

      // Delete (Right to Erasure)
      final deleted = await PersonalHoroscopeService.instance.deleteBirthProfile();
      expect(deleted, true);

      final afterDelete = await PersonalHoroscopeService.instance.loadBirthProfile();
      expect(afterDelete, isNull);
    });
  });
}

