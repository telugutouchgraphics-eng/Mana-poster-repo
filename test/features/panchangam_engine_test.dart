import 'package:flutter_test/flutter_test.dart';
import 'package:mana_poster/features/prehome/models/vedic_panchangam_data.dart';
import 'package:mana_poster/features/prehome/services/app_religion_service.dart';
import 'package:mana_poster/features/prehome/services/vedic_panchangam_engine.dart';

void main() {
  group('VedicPanchangamEngine Tests', () {
    test('Calculates authentic panchangam data for today', () {
      final now = DateTime.now();
      const location = PanchangamLocation(
        id: 'test_gps',
        nameTelugu: 'టెస్ట్ లొకేషన్',
        nameEnglish: 'Test Location',
        latitude: 17.3850,
        longitude: 78.4867,
      );
      final dayData = VedicPanchangamEngine.calculatePanchangam(
        forDate: now,
        location: location,
      );

      expect(dayData.samvatsaram.isNotEmpty, true);
      expect(dayData.ayanam.isNotEmpty, true);
      expect(dayData.masam.isNotEmpty, true);
      expect(dayData.paksham.isNotEmpty, true);
      expect(dayData.tithi.isNotEmpty, true);
      expect(dayData.nakshatram.isNotEmpty, true);
      expect(dayData.yogam.isNotEmpty, true);
      expect(dayData.karanam.isNotEmpty, true);
      expect(dayData.sunriseTime.isNotEmpty, true);
      expect(dayData.sunsetTime.isNotEmpty, true);
      expect(dayData.rahuKalam.isNotEmpty, true);
      expect(dayData.yamagandam.isNotEmpty, true);
      expect(dayData.abhijitMuhurtham.isNotEmpty, true);
      expect(dayData.durmuhurtham.isNotEmpty, true);
      expect(dayData.amritaKalam.isNotEmpty, true);
      expect(dayData.varjyam.isNotEmpty, true);
      expect(dayData.brahmaMuhurtham.isNotEmpty, true);
    });

    test('All 12 Rasis generate complete predictions and remedies', () {
      final now = DateTime.now();
      final dayData = VedicPanchangamEngine.calculatePanchangam(forDate: now);
      final rasis = VedicPanchangamEngine.calculateAllRasiPhalalu(dayData);

      expect(rasis.length, 12);
      for (final rasi in rasis) {
        expect(rasi.rasiTelugu.isNotEmpty, true);
        expect(rasi.rasiEnglish.isNotEmpty, true);
        expect(rasi.symbol.isNotEmpty, true);
        expect(rasi.generalOverview.isNotEmpty, true);
        expect(rasi.careerWork.isNotEmpty, true);
        expect(rasi.wealthFinance.isNotEmpty, true);
        expect(rasi.healthFamily.isNotEmpty, true);
        expect(rasi.luckyNumber > 0, true);
        expect(rasi.luckyColor.isNotEmpty, true);
        expect(rasi.favorableDirection.isNotEmpty, true);
        expect(rasi.remedyDevata.isNotEmpty, true);
        expect(rasi.favorableRating >= 1 && rasi.favorableRating <= 5, true);
      }
    });

    test('Upcoming festivals are detected accurately', () {
      final now = DateTime.now();
      final festivals = VedicPanchangamEngine.getUpcomingFestivals(now);
      expect(festivals.isNotEmpty, true);
      for (final f in festivals) {
        expect(f.titleTelugu.isNotEmpty, true);
        expect(f.titleEnglish.isNotEmpty, true);
        expect(f.significanceTelugu.isNotEmpty, true);
      }
    });

    test('Religion filtering strictly hides panchangam from Muslim and Christian users', () {
      final muslimHidden = AppReligionService.hiddenCategorySlugsFor(AppReligionPreference.muslim);
      final christianHidden = AppReligionService.hiddenCategorySlugsFor(AppReligionPreference.christian);
      final hinduHidden = AppReligionService.hiddenCategorySlugsFor(AppReligionPreference.hindu);
      final allHidden = AppReligionService.hiddenCategorySlugsFor(AppReligionPreference.all);

      expect(muslimHidden.contains('panchangam'), true);
      expect(muslimHidden.contains('astrology'), true);
      expect(muslimHidden.contains('rasi_phalalu'), true);

      expect(christianHidden.contains('panchangam'), true);
      expect(christianHidden.contains('astrology'), true);
      expect(christianHidden.contains('rasi_phalalu'), true);

      expect(hinduHidden.contains('panchangam'), false);
      expect(allHidden.contains('panchangam'), false);
    });
  });
}

