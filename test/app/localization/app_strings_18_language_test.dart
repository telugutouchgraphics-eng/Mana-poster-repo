import 'package:flutter_test/flutter_test.dart';
import 'package:mana_poster/app/localization/app_language.dart';

void main() {
  group('AppStrings 18-Language Full Coverage Tests', () {
    test('All 18 languages produce valid localized strings for key AppStrings getters', () {
      for (final lang in AppLanguage.values) {
        final strings = AppStrings(lang);
        expect(strings.splashTagline.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on splashTagline');
        expect(strings.languageScreenTitle.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on languageScreenTitle');
        expect(strings.loginWelcome.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on loginWelcome');
        expect(strings.loginSubtitle.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on loginSubtitle');
        expect(strings.permissionsTitle.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on permissionsTitle');
        expect(strings.homeTagline.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on homeTagline');
        expect(strings.profileTitle.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on profileTitle');
        expect(strings.accountSection.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on accountSection');
        expect(strings.languageSettingsTitle.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on languageSettingsTitle');
        expect(strings.saveApply.isNotEmpty, isTrue, reason: 'Failed for ${lang.name} on saveApply');
      }
    });

    test('Marathi, Bengali, Punjabi, Gujarati, Odia, Assamese, Konkani, Nepali, Meitei, Mizo, Kashmiri, Ladakhi do not return raw English for splashTagline', () {
      final nonEnglishLanguages = [
        AppLanguage.marathi,
        AppLanguage.bengali,
        AppLanguage.punjabi,
        AppLanguage.gujarati,
        AppLanguage.odia,
        AppLanguage.assamese,
        AppLanguage.konkani,
        AppLanguage.nepali,
        AppLanguage.meitei,
        AppLanguage.mizo,
        AppLanguage.kashmiri,
        AppLanguage.ladakhi,
      ];

      for (final lang in nonEnglishLanguages) {
        final strings = AppStrings(lang);
        expect(
          strings.splashTagline != 'Choose and share with your name',
          isTrue,
          reason: '${lang.name} should not fall back to English for splashTagline',
        );
        expect(
          strings.languageScreenTitle != 'Choose your language',
          isTrue,
          reason: '${lang.name} should not fall back to English for languageScreenTitle',
        );
      }
    });
  });
}

