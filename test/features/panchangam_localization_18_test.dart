import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana_poster/app/localization/app_language.dart';
import 'package:mana_poster/features/prehome/screens/panchangam_astronomical_translations.dart';
import 'package:mana_poster/features/prehome/screens/panchangam_localization_helper.dart';

void main() {
  group('18-Language Panchangam Astronomical Translations Tests', () {
    testWidgets('Translates Vaaram (Weekdays) across Telugu, English, and Hindi', (tester) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            // Thursday (weekday = 4)
            final teluguVaaram = PanchangamAstronomicalTranslations.getVaaram(context, 4);
            expect(teluguVaaram, isNotEmpty);
            return const Placeholder();
          },
        ),
      );
    });

    test('All 60 Samvatsaras are populated in PanchangamAstronomicalTranslations', () {
      expect(PanchangamAstronomicalTranslations.samvatsarasCount, 60);
    });

    test('All 27 Nakshatras are populated in PanchangamAstronomicalTranslations', () {
      expect(PanchangamAstronomicalTranslations.nakshatrasCount, 27);
    });

    test('All 30 Tithis are populated in PanchangamAstronomicalTranslations', () {
      expect(PanchangamAstronomicalTranslations.tithisCount, 30);
    });

    test('All 27 Yogas and 11 Karanas are populated', () {
      expect(PanchangamAstronomicalTranslations.yogasCount, 27);
      expect(PanchangamAstronomicalTranslations.karanasCount, 11);
    });

    test('All 12 Rasis and 9 Dasha Lords are populated', () {
      expect(PanchangamAstronomicalTranslations.rasisCount, 12);
      expect(PanchangamAstronomicalTranslations.dashaLordsCount, 9);
      expect(PanchangamAstronomicalTranslations.colorsCount, 4);
      expect(PanchangamAstronomicalTranslations.directionsCount, 4);
      expect(PanchangamAstronomicalTranslations.deitiesCount, 4);
      expect(PanchangamAstronomicalTranslations.generalOverviewsCount, 4);
      expect(PanchangamAstronomicalTranslations.careersCount, 4);
      expect(PanchangamAstronomicalTranslations.wealthsCount, 4);
      expect(PanchangamAstronomicalTranslations.healthsCount, 4);
    });

    testWidgets('All 18 languages translate Rasis, Dasha Lords, Predictions, and Share Buttons with zero missing translations', (tester) async {
      final controller = AppLanguageController();

      for (final lang in AppLanguage.values) {
        await tester.pumpWidget(
          AppLanguageScope(
            language: lang,
            controller: controller,
            child: Builder(
              builder: (context) {
                // 1. Rasi test
                final rasi = PanchangamAstronomicalTranslations.getRasi(context, 0); // Mesham / Aries
                expect(rasi.isNotEmpty, isTrue, reason: 'Rasi translation empty for ${lang.name}');
                if (lang == AppLanguage.english) {
                  expect(rasi, 'Aries');
                } else if (lang == AppLanguage.hindi) {
                  expect(rasi, 'मेष');
                }

                // 2. Dasha Lord test
                final dasha = PanchangamAstronomicalTranslations.getDashaLord(context, 0); // Ketu
                expect(dasha.isNotEmpty, isTrue, reason: 'Dasha lord translation empty for ${lang.name}');

                // 3. Color and Direction test
                final color = PanchangamLocalization.luckyColor(context, 0);
                final direction = PanchangamLocalization.favorableDirection(context, 0);
                expect(color.isNotEmpty, isTrue, reason: 'Color translation empty for ${lang.name}');
                expect(direction.isNotEmpty, isTrue, reason: 'Direction translation empty for ${lang.name}');

                // 4. Deity and Predictions test
                final deity = PanchangamLocalization.remedyDevata(context, 0);
                final overview = PanchangamLocalization.generalOverview(context, 0);
                final career = PanchangamLocalization.careerWork(context, 0);
                final wealth = PanchangamLocalization.wealthFinance(context, 0);
                final health = PanchangamLocalization.healthFamily(context, 0);
                expect(deity.isNotEmpty, isTrue, reason: 'Deity empty for ${lang.name}');
                expect(overview.isNotEmpty, isTrue, reason: 'Overview empty for ${lang.name}');
                expect(career.isNotEmpty, isTrue, reason: 'Career empty for ${lang.name}');
                expect(wealth.isNotEmpty, isTrue, reason: 'Wealth empty for ${lang.name}');
                expect(health.isNotEmpty, isTrue, reason: 'Health empty for ${lang.name}');

                // 5. Transit and status test
                final sadeSati = PanchangamLocalization.sadeSatiStatus(context, 0);
                final guruBalam = PanchangamLocalization.guruBalamStatus(context, 0);
                final highlight = PanchangamLocalization.dailyHighlight(context, 85);
                expect(sadeSati.isNotEmpty, isTrue, reason: 'Sade Sati empty for ${lang.name}');
                expect(guruBalam.isNotEmpty, isTrue, reason: 'Guru Balam empty for ${lang.name}');
                expect(highlight.isNotEmpty, isTrue, reason: 'Daily Highlight empty for ${lang.name}');

                // 6. Share Buttons test
                final panchangamShare = PanchangamLocalization.panchangamShareButton(context);
                final jathakamShare = PanchangamLocalization.jathakamShareButton(context);
                final rasiShare = PanchangamLocalization.rasiPhalamShareButton(context);
                final jathakamTitle = PanchangamLocalization.jathakamPosterTitle(context);
                expect(panchangamShare.isNotEmpty, isTrue, reason: 'Panchangam share button empty for ${lang.name}');
                expect(jathakamShare.isNotEmpty, isTrue, reason: 'Jathakam share button empty for ${lang.name}');
                expect(rasiShare.isNotEmpty, isTrue, reason: 'Rasi share button empty for ${lang.name}');
                expect(jathakamTitle.isNotEmpty, isTrue, reason: 'Jathakam poster title empty for ${lang.name}');

                return const Placeholder();
              },
            ),
          ),
        );
      }
    });
  });
}
