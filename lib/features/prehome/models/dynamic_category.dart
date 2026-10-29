import 'package:mana_poster/app/localization/app_language.dart';

enum DynamicCategoryType {
  festival,
  birthday,
  jayanthi,
  vardhanthi,
  importantDay,
  weekdaySpecial,
  regionalSpecial,
}

enum DynamicEventScope {
  india,
  andhraPradesh,
  telangana,
  bothTeluguStates,
  global,
}

enum DynamicCalendarType { gregorian, lunarPlaceholder }

class DynamicLocalizedTitle {
  const DynamicLocalizedTitle({
    required this.telugu,
    required this.english,
    required this.hindi,
    this.tamil,
    this.kannada,
    this.malayalam,
    this.marathi,
    this.gujarati,
    this.bengali,
    this.punjabi,
    this.odia,
    this.assamese,
    this.konkani,
    this.nepali,
    this.meitei,
    this.mizo,
    this.kashmiri,
    this.ladakhi,
  });

  final String telugu;
  final String english;
  final String hindi;
  final String? tamil;
  final String? kannada;
  final String? malayalam;
  final String? marathi;
  final String? gujarati;
  final String? bengali;
  final String? punjabi;
  final String? odia;
  final String? assamese;
  final String? konkani;
  final String? nepali;
  final String? meitei;
  final String? mizo;
  final String? kashmiri;
  final String? ladakhi;

  String resolve(AppLanguage language) => AppStrings(
    language,
  ).localized(
    telugu: telugu,
    english: english,
    hindi: hindi,
    tamil: tamil,
    kannada: kannada,
    malayalam: malayalam,
    marathi: marathi,
    gujarati: gujarati,
    bengali: bengali,
    punjabi: punjabi,
    odia: odia,
    assamese: assamese,
    konkani: konkani,
    nepali: nepali,
    meitei: meitei,
    mizo: mizo,
    kashmiri: kashmiri,
    ladakhi: ladakhi,
  );
}

class DynamicCategory {
  const DynamicCategory({
    required this.id,
    required this.slug,
    required this.label,
    required this.type,
    required this.scope,
    this.priority = 0,
    this.sortOrder = 0,
    this.tags = const <String>[],
    this.isBlinking = true,
    this.iconAssetPath,
    this.regionIds = const <String>{},
    this.eventStartDate,
    this.eventEndDate,
    this.allowPoliticalProtocol = false,
    this.labelsByLanguage = const <String, String>{},
  });

  final String id;
  final String slug;
  final String label;
  final DynamicCategoryType type;
  final DynamicEventScope scope;
  final int priority;
  final int sortOrder;
  final List<String> tags;
  final bool isBlinking;
  final String? iconAssetPath;
  final Set<String> regionIds;
  final DateTime? eventStartDate;
  final DateTime? eventEndDate;
  final bool allowPoliticalProtocol;
  final Map<String, String> labelsByLanguage;

  String labelFor(AppLanguage language) {
    final direct = labelsByLanguage[language.name]?.trim();
    if (direct != null && direct.isNotEmpty) {
      return direct;
    }
    final supported = labelsByLanguage[language.supportedUiLanguage.name]
        ?.trim();
    if (supported != null && supported.isNotEmpty) {
      return supported;
    }
    return label;
  }
}

class DynamicCalendarEvent {
  const DynamicCalendarEvent({
    required this.id,
    required this.slug,
    required this.type,
    required this.scope,
    required this.priority,
    required this.title,
    this.startMonth,
    this.startDay,
    this.weekOfMonth,
    this.weekdayOfMonth,
    this.endMonth,
    this.endDay,
    this.durationDays = 1,
    this.isRecurringYearly = true,
    this.calendarType = DynamicCalendarType.gregorian,
    this.tags = const <String>[],
    this.enabled = true,
    this.sortOrder = 0,
    this.regionIds = const <String>{},
  });

  final String id;
  final String slug;
  final DynamicCategoryType type;
  final DynamicEventScope scope;
  final int priority;
  final DynamicLocalizedTitle title;
  final int? startMonth;
  final int? startDay;
  final int? weekOfMonth;
  final int? weekdayOfMonth;
  final int? endMonth;
  final int? endDay;
  final int durationDays;
  final bool isRecurringYearly;
  final DynamicCalendarType calendarType;
  final List<String> tags;
  final bool enabled;
  final int sortOrder;
  final Set<String> regionIds;
}
