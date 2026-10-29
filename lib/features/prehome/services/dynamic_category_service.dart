import 'dart:convert';

import 'package:mana_poster/app/localization/app_language.dart';
import 'package:mana_poster/features/prehome/models/dynamic_category.dart';
import 'package:mana_poster/features/prehome/services/dynamic_event_repository.dart';
import 'package:mana_poster/features/prehome/services/dynamic_lunar_event_dates.dart';

const Map<String, Map<AppLanguage, String>>
_birthdayFallbackLabels = <String, Map<AppLanguage, String>>{
  'nara_lokesh_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c28\u0c3e\u0c30\u0c3e \u0c32\u0c4b\u0c15\u0c47\u0c37\u0c4d \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'Nara Lokesh Birthday',
    AppLanguage.hindi: 'Nara Lokesh Birthday',
  },
  'n_chandrababu_naidu_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c0e\u0c28\u0c4d. \u0c1a\u0c02\u0c26\u0c4d\u0c30\u0c2c\u0c3e\u0c2c\u0c41 \u0c28\u0c3e\u0c2f\u0c41\u0c21\u0c41 \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'N. Chandrababu Naidu Birthday',
    AppLanguage.hindi: 'N. Chandrababu Naidu Birthday',
  },
  'pawan_kalyan_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c2a\u0c35\u0c28\u0c4d \u0c15\u0c33\u0c4d\u0c2f\u0c3e\u0c23\u0c4d \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'Pawan Kalyan Birthday',
    AppLanguage.hindi: 'Pawan Kalyan Birthday',
  },
  'k_chandrashekar_rao_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c15\u0c46. \u0c1a\u0c02\u0c26\u0c4d\u0c30\u0c36\u0c47\u0c16\u0c30\u0c4d \u0c30\u0c3e\u0c35\u0c41 \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'K. Chandrashekar Rao Birthday',
    AppLanguage.hindi: 'K. Chandrashekar Rao Birthday',
  },
  'k_t_rama_rao_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c15\u0c46.\u0c1f\u0c3f. \u0c30\u0c3e\u0c2e\u0c3e\u0c30\u0c3e\u0c35\u0c41 \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'K.T. Rama Rao Birthday',
    AppLanguage.hindi: 'K.T. Rama Rao Birthday',
  },
  'a_revanth_reddy_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c0e. \u0c30\u0c47\u0c35\u0c02\u0c24\u0c4d \u0c30\u0c46\u0c21\u0c4d\u0c21\u0c3f \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'A. Revanth Reddy Birthday',
    AppLanguage.hindi: 'A. Revanth Reddy Birthday',
  },
  'y_s_jagan_mohan_reddy_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c35\u0c48.\u0c0e\u0c38\u0c4d. \u0c1c\u0c17\u0c28\u0c4d \u0c2e\u0c4b\u0c39\u0c28\u0c4d \u0c30\u0c46\u0c21\u0c4d\u0c21\u0c3f \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'Y.S. Jagan Mohan Reddy Birthday',
    AppLanguage.hindi: 'Y.S. Jagan Mohan Reddy Birthday',
  },
  'nandamuri_balakrishna_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c28\u0c02\u0c26\u0c2e\u0c42\u0c30\u0c3f \u0c2c\u0c3e\u0c32\u0c15\u0c43\u0c37\u0c4d\u0c23 \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'Nandamuri Balakrishna Birthday',
    AppLanguage.hindi: 'Nandamuri Balakrishna Birthday',
  },
  'nandamuri_taraka_rama_rao_jr_birthday': <AppLanguage, String>{
    AppLanguage.telugu:
        '\u0c28\u0c02\u0c26\u0c2e\u0c42\u0c30\u0c3f \u0c24\u0c3e\u0c30\u0c15 \u0c30\u0c3e\u0c2e\u0c3e\u0c30\u0c3e\u0c35\u0c41 \u0c1c\u0c42\u0c28\u0c3f\u0c2f\u0c30\u0c4d \u0c2a\u0c41\u0c1f\u0c4d\u0c1f\u0c3f\u0c28\u0c30\u0c4b\u0c1c\u0c41',
    AppLanguage.english: 'Nandamuri Taraka Rama Rao Jr. Birthday',
    AppLanguage.hindi: 'Nandamuri Taraka Rama Rao Jr. Birthday',
  },
};

class DynamicCategoryService {
  const DynamicCategoryService({
    DynamicEventRepository repository = const LocalDynamicEventRepository(),
    this.daysBeforeEvent = 0,
  }) : _repository = repository;

  final DynamicEventRepository _repository;
  final int daysBeforeEvent;

  static final Map<String, List<DynamicCategory>> _categoriesForDateCache =
      <String, List<DynamicCategory>>{};

  List<DynamicCategory> categoriesForDate(
    DateTime now, {
    AppLanguage language = AppLanguage.telugu,
    Set<DynamicEventScope>? allowedScopes,
    String? selectedRegionId,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final scopes = allowedScopes ?? DynamicEventScope.values.toSet();
    final regionId = _normalizeToken(selectedRegionId ?? '');
    final cacheKey =
        '${today.year}-${today.month}-${today.day}-${language.name}-$daysBeforeEvent-$regionId-${scopes.map((s) => s.name).join(",")}';
    final cached = _categoriesForDateCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final seenSlugs = <String>{};
    final output = <DynamicCategory>[];

    _addUnique(output, seenSlugs, _weekdayCategory(today.weekday, language));

    final activeEvents =
        _repository
            .loadEvents()
            .where(_canEvaluateEvent)
            .where((event) => scopes.contains(event.scope))
            .where((event) => _eventMatchesRegion(event, regionId))
            .where((event) => _isEventActive(event, today))
            .toList(growable: false)
          ..sort(_compareEvents);

    for (final event in activeEvents) {
      _addUnique(output, seenSlugs, _toCategory(event, language));
    }

    output.sort(_compareCategories);
    final unmodifiableOutput = List<DynamicCategory>.unmodifiable(output);
    _categoriesForDateCache[cacheKey] = unmodifiableOutput;
    return unmodifiableOutput;
  }

  List<DynamicCategory> categoriesForSlugs(
    Iterable<String> slugs, {
    AppLanguage language = AppLanguage.telugu,
  }) {
    final normalizedSlugs = slugs
        .map(_normalizeToken)
        .where((item) => item.isNotEmpty)
        .toSet();
    if (normalizedSlugs.isEmpty) {
      return const <DynamicCategory>[];
    }

    final seenSlugs = <String>{};
    final output = <DynamicCategory>[];
    for (final event in _repository.loadEvents()) {
      final eventKeys = <String>{
        _normalizeToken(event.id),
        _normalizeToken(event.slug),
        ...event.tags.map(_normalizeToken),
      };
      if (eventKeys.any(normalizedSlugs.contains)) {
        _addUnique(output, seenSlugs, _toCategory(event, language));
      }
    }

    output.sort(_compareCategories);
    return output;
  }

  bool _canEvaluateEvent(DynamicCalendarEvent event) {
    return event.enabled ||
        event.calendarType == DynamicCalendarType.lunarPlaceholder;
  }

  bool _isEventActive(DynamicCalendarEvent event, DateTime today) {
    if (!event.enabled &&
        event.calendarType != DynamicCalendarType.lunarPlaceholder) {
      return false;
    }
    switch (event.calendarType) {
      case DynamicCalendarType.gregorian:
        return _isGregorianEventActive(event, today);
      case DynamicCalendarType.lunarPlaceholder:
        return _isResolvedLunarEventActive(event, today);
    }
  }

  bool _isResolvedLunarEventActive(DynamicCalendarEvent event, DateTime today) {
    final resolved = resolvedLunarEventDatesForYear(today.year)[event.slug];
    if (resolved == null) {
      return false;
    }

    final eventStart = DateTime(today.year, resolved.month, resolved.day);
    final visibleStart = eventStart.subtract(Duration(days: daysBeforeEvent));
    final eventEnd = switch ((resolved.endMonth, resolved.endDay)) {
      (final int endMonth, final int endDay) => DateTime(
        today.year,
        endMonth,
        endDay,
      ),
      _ => eventStart.add(Duration(days: resolved.durationDays - 1)),
    };

    return !today.isBefore(visibleStart) && !today.isAfter(eventEnd);
  }

  bool _isGregorianEventActive(DynamicCalendarEvent event, DateTime today) {
    final eventStart = _resolveGregorianStartDate(event, today.year);
    if (eventStart == null) {
      return false;
    }
    final visibleStart = eventStart.subtract(Duration(days: daysBeforeEvent));
    final eventEnd = switch ((event.endMonth, event.endDay)) {
      (final int endMonth, final int endDay) => DateTime(
        today.year,
        endMonth,
        endDay,
      ),
      _ => eventStart.add(Duration(days: event.durationDays - 1)),
    };

    if (eventEnd.isBefore(eventStart)) {
      return !today.isBefore(visibleStart) ||
          !today.isAfter(DateTime(today.year, 12, 31)) ||
          !today.isBefore(DateTime(today.year, 1, 1)) &&
              !today.isAfter(eventEnd);
    }

    return !today.isBefore(visibleStart) && !today.isAfter(eventEnd);
  }

  DateTime? _resolveGregorianStartDate(DynamicCalendarEvent event, int year) {
    if (event.startMonth != null && event.startDay != null) {
      return DateTime(year, event.startMonth!, event.startDay!);
    }

    final weekOfMonth = event.weekOfMonth;
    final weekdayOfMonth = event.weekdayOfMonth;
    final startMonth = event.startMonth;
    if (startMonth == null || weekOfMonth == null || weekdayOfMonth == null) {
      return null;
    }

    final firstDay = DateTime(year, startMonth, 1);
    final offset = (weekdayOfMonth - firstDay.weekday + 7) % 7;
    final day = 1 + offset + ((weekOfMonth - 1) * 7);
    final resolved = DateTime(year, startMonth, day);
    return resolved.month == startMonth ? resolved : null;
  }

  int _compareEvents(DynamicCalendarEvent a, DynamicCalendarEvent b) {
    final priorityCompare = b.priority.compareTo(a.priority);
    if (priorityCompare != 0) {
      return priorityCompare;
    }
    final sortOrderCompare = a.sortOrder.compareTo(b.sortOrder);
    if (sortOrderCompare != 0) {
      return sortOrderCompare;
    }
    return a.slug.compareTo(b.slug);
  }

  int _compareCategories(DynamicCategory a, DynamicCategory b) {
    final priorityCompare = b.priority.compareTo(a.priority);
    if (priorityCompare != 0) {
      return priorityCompare;
    }
    final sortOrderCompare = a.sortOrder.compareTo(b.sortOrder);
    if (sortOrderCompare != 0) {
      return sortOrderCompare;
    }
    return a.slug.compareTo(b.slug);
  }

  void _addUnique(
    List<DynamicCategory> output,
    Set<String> seenSlugs,
    DynamicCategory category,
  ) {
    if (seenSlugs.add(category.slug)) {
      output.add(category);
    }
  }

  DynamicCategory _weekdayCategory(int weekday, AppLanguage language) {
    final slug = switch (weekday) {
      DateTime.monday => 'weekday_monday_special',
      DateTime.tuesday => 'weekday_tuesday_special',
      DateTime.wednesday => 'weekday_wednesday_special',
      DateTime.thursday => 'weekday_thursday_special',
      DateTime.friday => 'weekday_friday_special',
      DateTime.saturday => 'weekday_saturday_special',
      _ => 'weekday_sunday_special',
    };

    return DynamicCategory(
      id: slug,
      slug: slug,
      label: _weekdayLabel(weekday, language),
      type: DynamicCategoryType.weekdaySpecial,
      scope: DynamicEventScope.global,
      priority: 10,
      sortOrder: 10000,
      tags: <String>['weekday_special', slug],
      regionIds: const <String>{},
    );
  }

  DynamicCategory _toCategory(
    DynamicCalendarEvent event,
    AppLanguage language,
  ) {
    final label = _resolveEventTitle(event, language);
    final rawTags = <String>{
      event.slug,
      _normalizeToken(event.slug),
      ..._categoryTypeTags(event.type),
      ..._scopeTags(event.scope),
      ...event.tags.expand((tag) => <String>{tag, _normalizeToken(tag)}),
      ..._titleTags(event.title),
    }.where((value) => value.isNotEmpty).toList(growable: false);
    final tags = event.type == DynamicCategoryType.birthday
        ? rawTags.where((tag) => !tag.contains('jayanthi')).toList()
        : rawTags;

    return DynamicCategory(
      id: event.id,
      slug: event.slug,
      label: label,
      type: event.type,
      scope: event.scope,
      priority: event.priority,
      sortOrder: event.sortOrder,
      tags: tags,
      regionIds: event.regionIds,
    );
  }

  String _resolveEventTitle(DynamicCalendarEvent event, AppLanguage language) {
    final exactBirthdayLabel =
        _birthdayFallbackLabels[event.slug]?[language] ??
        _birthdayFallbackLabels[event.id]?[language];
    if (exactBirthdayLabel != null) {
      return exactBirthdayLabel;
    }
    final label = event.title.resolve(language).trim();
    if (!_looksCorruptLabel(label)) {
      return label;
    }
    final repairedLabel = _repairMojibakeTelugu(label);
    if (repairedLabel != null && !_looksCorruptLabel(repairedLabel)) {
      return repairedLabel;
    }
    return label;
  }

  bool _looksCorruptLabel(String label) {
    return label.isEmpty ||
        label.contains('?') ||
        label.contains('\u00C3') ||
        label.contains('\u00E0');
  }

  String? _repairMojibakeTelugu(String label) {
    if (!label.contains('\u00C3') && !label.contains('\u00E0')) {
      return null;
    }
    var repaired = label;
    try {
      for (var index = 0; index < 3; index++) {
        final decoded = utf8.decode(
          latin1.encode(repaired),
          allowMalformed: true,
        );
        if (decoded == repaired || decoded.trim().isEmpty) {
          break;
        }
        repaired = decoded.trim();
      }
      return repaired;
    } on FormatException {
      return null;
    }
  }

  bool _eventMatchesRegion(DynamicCalendarEvent event, String regionId) {
    if (regionId.isEmpty) {
      return true;
    }
    const teluguSharedRegionIds = <String>{'andhra_pradesh', 'telangana'};
    const hindiSharedRegionIds = <String>{
      'bihar',
      'chhattisgarh',
      'haryana',
      'himachal_pradesh',
      'jharkhand',
      'madhya_pradesh',
      'rajasthan',
      'uttar_pradesh',
      'uttarakhand',
      'delhi',
      'andaman_nicobar',
    };
    final sharedRegionIds = teluguSharedRegionIds.contains(regionId)
        ? teluguSharedRegionIds
        : hindiSharedRegionIds.contains(regionId)
        ? hindiSharedRegionIds
        : <String>{regionId};
    if (event.regionIds.isNotEmpty) {
      final eventRegions = event.regionIds.map(_normalizeToken).toSet();
      if (eventRegions.intersection(sharedRegionIds).isNotEmpty) {
        return true;
      }
      return eventRegions.contains(regionId);
    }
    final isTeluguSharedRegion = teluguSharedRegionIds.contains(regionId);
    return switch (event.scope) {
      DynamicEventScope.global || DynamicEventScope.india => true,
      DynamicEventScope.andhraPradesh ||
      DynamicEventScope.telangana => isTeluguSharedRegion,
      DynamicEventScope.bothTeluguStates =>
        regionId == 'andhra_pradesh' || regionId == 'telangana',
    };
  }

  String _weekdayLabel(int weekday, AppLanguage language) {
    switch (language.supportedUiLanguage) {
      case SupportedUiLanguage.telugu:
        return switch (weekday) {
          DateTime.monday => 'సోమవారం స్పెషల్',
          DateTime.tuesday => 'మంగళవారం స్పెషల్',
          DateTime.wednesday => 'బుధవారం స్పెషల్',
          DateTime.thursday => 'గురువారం స్పెషల్',
          DateTime.friday => 'శుక్రవారం స్పెషల్',
          DateTime.saturday => 'శనివారం స్పెషల్',
          _ => 'ఆదివారం స్పెషల్',
        };
      case SupportedUiLanguage.hindi:
        return switch (weekday) {
          DateTime.monday => 'सोमवार स्पेशल',
          DateTime.tuesday => 'मंगलवार स्पेशल',
          DateTime.wednesday => 'बुधवार स्पेशल',
          DateTime.thursday => 'गुरुवार स्पेशल',
          DateTime.friday => 'शुक्रवार स्पेशल',
          DateTime.saturday => 'शनिवार स्पेशल',
          _ => 'रविवार स्पेशल',
        };
      case SupportedUiLanguage.tamil:
        return switch (weekday) {
          DateTime.monday => 'திங்கட்கிழமை சிறப்பு',
          DateTime.tuesday => 'செவ்வாய்க்கிழமை சிறப்பு',
          DateTime.wednesday => 'புதன்கிழமை சிறப்பு',
          DateTime.thursday => 'வியாழக்கிழமை சிறப்பு',
          DateTime.friday => 'வெள்ளிக்கிழமை சிறப்பு',
          DateTime.saturday => 'சனிக்கிழமை சிறப்பு',
          _ => 'ஞாயிற்றுக்கிழமை சிறப்பு',
        };
      case SupportedUiLanguage.kannada:
        return switch (weekday) {
          DateTime.monday => 'ಸೋಮವಾರ ವಿಶೇಷ',
          DateTime.tuesday => 'ಮಂಗಳವಾರ ವಿಶೇಷ',
          DateTime.wednesday => 'ಬುಧವಾರ ವಿಶೇಷ',
          DateTime.thursday => 'ಗುರುವಾರ ವಿಶೇಷ',
          DateTime.friday => 'ಶುಕ್ರವಾರ ವಿಶೇಷ',
          DateTime.saturday => 'ಶನಿವಾರ ವಿಶೇಷ',
          _ => 'ಭಾನುವಾರ ವಿಶೇಷ',
        };
      case SupportedUiLanguage.malayalam:
        return switch (weekday) {
          DateTime.monday => 'തിങ്കളാഴ്ച സ്പെഷ്യൽ',
          DateTime.tuesday => 'ചൊവ്വാഴ്ച സ്പെഷ്യൽ',
          DateTime.wednesday => 'ബുധനാഴ്ച സ്പെഷ്യൽ',
          DateTime.thursday => 'വ്യാഴാഴ്ച സ്പെഷ്യൽ',
          DateTime.friday => 'വെള്ളിയാഴ്ച സ്പെഷ്യൽ',
          DateTime.saturday => 'ശനിയാഴ്ച സ്പെഷ്യൽ',
          _ => 'ഞായറാഴ്ച സ്പെഷ്യൽ',
        };
      case SupportedUiLanguage.english:
        return switch (weekday) {
          DateTime.monday => 'Monday Special',
          DateTime.tuesday => 'Tuesday Special',
          DateTime.wednesday => 'Wednesday Special',
          DateTime.thursday => 'Thursday Special',
          DateTime.friday => 'Friday Special',
          DateTime.saturday => 'Saturday Special',
          _ => 'Sunday Special',
        };
      case SupportedUiLanguage.marathi:
        return switch (weekday) {
          DateTime.monday => 'सोमवार स्पेशल',
          DateTime.tuesday => 'मंगळवार स्पेशल',
          DateTime.wednesday => 'बुधवार स्पेशल',
          DateTime.thursday => 'गुरुवार स्पेशल',
          DateTime.friday => 'शुक्रवार स्पेशल',
          DateTime.saturday => 'शनिवार स्पेशल',
          _ => 'रविवार स्पेशल',
        };
      case SupportedUiLanguage.gujarati:
        return switch (weekday) {
          DateTime.monday => 'સોમવાર સ્પેશિયલ',
          DateTime.tuesday => 'મંગળવાર સ્પેશિયલ',
          DateTime.wednesday => 'બુધવાર સ્પેશિયલ',
          DateTime.thursday => 'ગુરુવાર સ્પેશિયલ',
          DateTime.friday => 'શુક્રવાર સ્પેશિયલ',
          DateTime.saturday => 'શનિવાર સ્પેશિયલ',
          _ => 'રવિવાર સ્પેશિયલ',
        };
      case SupportedUiLanguage.bengali:
        return switch (weekday) {
          DateTime.monday => 'সোমবার বিশেষ',
          DateTime.tuesday => 'মঙ্গলবার বিশেষ',
          DateTime.wednesday => 'বুধবার বিশেষ',
          DateTime.thursday => 'বৃহস্পতিবার বিশেষ',
          DateTime.friday => 'শুক্রবার বিশেষ',
          DateTime.saturday => 'শনিবার বিশেষ',
          _ => 'রবিবার বিশেষ',
        };
      case SupportedUiLanguage.punjabi:
        return switch (weekday) {
          DateTime.monday => 'ਸੋਮਵਾਰ ਵਿਸ਼ੇਸ਼',
          DateTime.tuesday => 'ਮੰਗਲਵਾਰ ਵਿਸ਼ੇਸ਼',
          DateTime.wednesday => 'ਬੁੱਧਵਾਰ ਵਿਸ਼ੇਸ਼',
          DateTime.thursday => 'ਵੀਰਵਾਰ ਵਿਸ਼ੇਸ਼',
          DateTime.friday => 'ਸ਼ੁੱਕਰਵਾਰ ਵਿਸ਼ੇਸ਼',
          DateTime.saturday => 'ਸ਼ਨੀਵਾਰ ਵਿਸ਼ੇਸ਼',
          _ => 'ਐਤਵਾਰ ਵਿਸ਼ੇਸ਼',
        };
      case SupportedUiLanguage.odia:
        return switch (weekday) {
          DateTime.monday => 'ସୋମବାର ସ୍ପେଶାଲ୍',
          DateTime.tuesday => 'ମଙ୍ଗଳବାର ସ୍ପେଶାଲ୍',
          DateTime.wednesday => 'ବୁଧବାର ସ୍ପେଶାଲ୍',
          DateTime.thursday => 'ଗୁରୁବାର ସ୍ପେଶାଲ୍',
          DateTime.friday => 'ଶୁକ୍ରବାର ସ୍ପେଶାଲ୍',
          DateTime.saturday => 'ଶନିବାର ସ୍ପେଶାଲ୍',
          _ => 'ରବିବାର ସ୍ପେଶାଲ୍',
        };
      case SupportedUiLanguage.assamese:
        return switch (weekday) {
          DateTime.monday => 'সোমবাৰ বিশেষ',
          DateTime.tuesday => 'মঙলবাৰ বিশেষ',
          DateTime.wednesday => 'বুধবাৰ বিশেষ',
          DateTime.thursday => 'বৃহস্পতিবাৰ বিশেষ',
          DateTime.friday => 'শুক্ৰবাৰ বিশেষ',
          DateTime.saturday => 'শনিবাৰ বিশেষ',
          _ => 'দেওবাৰ বিশেষ',
        };
      case SupportedUiLanguage.konkani:
        return switch (weekday) {
          DateTime.monday => 'सोमार खाशेलो',
          DateTime.tuesday => 'मंगळार खाशेलो',
          DateTime.wednesday => 'बुधवार खाशेलो',
          DateTime.thursday => 'गुरुवार खाशेलो',
          DateTime.friday => 'शुक्रवार खाशेलो',
          DateTime.saturday => 'शनिवार खाशेलो',
          _ => 'आयतार खाशेलो',
        };
      case SupportedUiLanguage.nepali:
        return switch (weekday) {
          DateTime.monday => 'सोमबार विशेष',
          DateTime.tuesday => 'मङ्गलबार विशेष',
          DateTime.wednesday => 'बुधबार विशेष',
          DateTime.thursday => 'बिहीबार विशेष',
          DateTime.friday => 'शुक्रबार विशेष',
          DateTime.saturday => 'शनिबार विशेष',
          _ => 'आइतबार विशेष',
        };
      case SupportedUiLanguage.meitei:
        return switch (weekday) {
          DateTime.monday => 'ꯅꯤꯡꯊꯧꯀꯥꯕ ꯑꯈꯟꯅꯕ',
          DateTime.tuesday => 'ꯂꯩꯄꯥꯛꯄꯣꯛꯄ ꯑꯈꯟꯅꯕ',
          DateTime.wednesday => 'ꯌꯨꯝꯁꯀꯩꯁꯥ ꯑꯈꯟꯅꯕ',
          DateTime.thursday => 'ꯁꯒꯣꯜꯁꯦꯟ ꯑꯈꯟꯅꯕ',
          DateTime.friday => 'ꯏꯔꯥꯏ ꯑꯈꯟꯅꯕ',
          DateTime.saturday => 'ꯊꯥꯡꯖ ꯑꯈꯟꯅꯕ',
          _ => 'ꯅꯣꯡꯃꯥꯏꯖꯤꯡ ꯑꯈꯟꯅꯕ',
        };
      case SupportedUiLanguage.mizo:
        return switch (weekday) {
          DateTime.monday => 'Thawhtanni Bik',
          DateTime.tuesday => 'Thawhlehni Bik',
          DateTime.wednesday => 'Nilaini Bik',
          DateTime.thursday => 'Ningani Bik',
          DateTime.friday => 'Zirtawpni Bik',
          DateTime.saturday => 'Inrinni Bik',
          _ => 'Pathianni Bik',
        };
      case SupportedUiLanguage.kashmiri:
        return switch (weekday) {
          DateTime.monday => 'ژٔندرٕروار خاص',
          DateTime.tuesday => 'بوموار خاص',
          DateTime.wednesday => 'بودوار خاص',
          DateTime.thursday => 'برٛسوار خاص',
          DateTime.friday => 'جُمہ خاص',
          DateTime.saturday => 'بَٹہٕ وار خاص',
          _ => 'آتھوار خاص',
        };
      case SupportedUiLanguage.ladakhi:
        return switch (weekday) {
          DateTime.monday => 'གཟའ་ཟླ་བའི་དམིགས་བསལ',
          DateTime.tuesday => 'གཟའ་མིག་དམར་གྱི་དམིགས་བསལ',
          DateTime.wednesday => 'གཟའ་ལྷག་པའི་དམིགས་བསལ',
          DateTime.thursday => 'གཟའ་ཕུར་བུའི་དམིགས་བསལ',
          DateTime.friday => 'གཟའ་པ་སངས་ཀྱི་དམིགས་བསལ',
          DateTime.saturday => 'གཟའ་སྤེན་པའི་དམིགས་བསལ',
          _ => 'གཟའ་ཉི་མའི་དམིགས་བསལ',
        };
    }
  }

  String _normalizeToken(String value) {
    return value
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (match) => '${match.group(1)}_${match.group(2)}',
        )
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  Iterable<String> _categoryTypeTags(DynamicCategoryType type) {
    return switch (type) {
      DynamicCategoryType.festival => const <String>['festival'],
      DynamicCategoryType.birthday => const <String>['birthday', 'birthdays'],
      DynamicCategoryType.jayanthi => const <String>['jayanthi'],
      DynamicCategoryType.vardhanthi => const <String>['vardhanthi'],
      DynamicCategoryType.importantDay => const <String>['important_day'],
      DynamicCategoryType.weekdaySpecial => const <String>['weekday_special'],
      DynamicCategoryType.regionalSpecial => const <String>['regional_special'],
    };
  }

  Iterable<String> _scopeTags(DynamicEventScope scope) {
    return switch (scope) {
      DynamicEventScope.india => const <String>['india'],
      DynamicEventScope.andhraPradesh => const <String>[
        'andhra_pradesh',
        'regional_special',
      ],
      DynamicEventScope.telangana => const <String>[
        'telangana',
        'regional_special',
      ],
      DynamicEventScope.bothTeluguStates => const <String>[
        'both_telugu_states',
        'regional_special',
      ],
      DynamicEventScope.global => const <String>['global'],
    };
  }

  Iterable<String> _titleTags(DynamicLocalizedTitle title) sync* {
    for (final value in <String>[title.telugu, title.english, title.hindi]) {
      final normalized = _normalizeToken(value);
      if (normalized.isNotEmpty) {
        yield normalized;
      }

      final words = value
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
          .trim()
          .split(RegExp(r'\s+'))
          .where((item) => item.isNotEmpty);
      for (final word in words) {
        final normalizedWord = _normalizeToken(word);
        if (normalizedWord.isNotEmpty) {
          yield normalizedWord;
        }
      }
    }
  }
}
