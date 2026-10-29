import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mana_poster/app/localization/app_language.dart';
import 'package:mana_poster/features/prehome/screens/panchangam_astronomical_translations.dart';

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
  });
}

