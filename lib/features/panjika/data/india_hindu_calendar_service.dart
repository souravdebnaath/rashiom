import 'dart:convert';

import 'package:flutter/services.dart';

import '../../calendar/data/mock/festival_data.dart';
import '../../calendar/data/models/festival.dart';
import 'models/panjika_event_item.dart';

class IndiaHinduCalendarService {
  IndiaHinduCalendarService._();

  static final instance = IndiaHinduCalendarService._();

  static const _assetPath =
      'assets/data/india_hindu_calendar_statewise_2026_2028.json';

  Map<String, dynamic>? _cache;

  Future<List<Festival>> loadFestivals() async {
    final data = await _load();
    final items = <Festival>[
      ..._festivalList(data['major_hindu_puja_and_festivals']),
      ..._festivalList(data['purnima'], type: FestivalType.purnima),
      ..._festivalList(data['amavasya'], type: FestivalType.amavasya),
      ..._festivalList(data['ekadashi'], type: FestivalType.ekadashi),
      ..._festivalList(data['grahan_eclipses'], type: FestivalType.eclipse),
      ..._festivalList(
        data['national_holidays'],
        type: FestivalType.holiday,
        isPanIndiaHoliday: true,
      ),
      ..._festivalList(
        data['state_and_ut_public_holidays'],
        type: FestivalType.holiday,
      ),
    ];
    return _dedupeFestivals(items)..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<List<PanjikaEventItem>> loadTithiEvents(
    PanjikaTithiKind kind,
    String language,
  ) async {
    final data = await _load();
    final key = switch (kind) {
      PanjikaTithiKind.ekadashi => 'ekadashi',
      PanjikaTithiKind.amavasya => 'amavasya',
      PanjikaTithiKind.purnima => 'purnima',
    };
    final subtitle = switch (kind) {
      PanjikaTithiKind.ekadashi => 'Smarta Ekadashi',
      PanjikaTithiKind.amavasya => 'Amavasya',
      PanjikaTithiKind.purnima => 'Purnima',
    };
    return _eventList(data[key], language, subtitle: subtitle);
  }

  Future<List<PanjikaEventItem>> loadPujaEvents(String language) async {
    final data = await _load();
    return _eventList(
      data['major_hindu_puja_and_festivals'],
      language,
      subtitle: 'Puja and festival',
    );
  }

  Future<List<PanjikaEventItem>> loadEclipses(String language) async {
    final data = await _load();
    return _eventList(data['grahan_eclipses'], language);
  }

  Future<Map<HolidayRegion, List<PanjikaEventItem>>> loadHolidays(
    String language,
  ) async {
    final data = await _load();
    final national = _eventList(
      data['national_holidays'],
      language,
      subtitle: 'National holiday',
    );
    final publicHolidays = _eventList(
      data['state_and_ut_public_holidays'],
      language,
      subtitle: 'Government holiday',
    );
    return {
      HolidayRegion.india: _dedupeEvents([...national, ...publicHolidays]),
      HolidayRegion.westBengal: _dedupeEvents([
        ...national,
        ..._eventsForJurisdiction(publicHolidays, 'WB'),
      ]),
      HolidayRegion.tripura: _dedupeEvents([
        ...national,
        ..._eventsForJurisdiction(publicHolidays, 'TR'),
      ]),
    };
  }

  DateTime? nextDateForPuja(String pujaId, List<Festival> festivals) {
    final festivalName = switch (pujaId) {
      'lakshmi' => 'Diwali',
      'durga' => 'Durga Puja',
      'ganesh' => 'Ganesh Chaturthi',
      'shiv' => 'Maha Shivaratri',
      'hanuman' => 'Hanuman Jayanti',
      'kali' => 'Diwali',
      'saraswati' => 'Vasant Panchami',
      'vishnu' => 'Devshayani Ekadashi',
      'navgraha' => 'Makar Sankranti',
      _ => null,
    };
    if (festivalName == null) return null;
    return nextDateForFestival(festivalName, festivals);
  }

  DateTime? nextDateForFestival(String festivalName, List<Festival> festivals) {
    final ist = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final today = DateTime(ist.year, ist.month, ist.day);
    final query = festivalName.toLowerCase();
    final matches =
        festivals
            .where(
              (item) =>
                  item.name.toLowerCase().contains(query) &&
                  !DateTime(
                    item.date.year,
                    item.date.month,
                    item.date.day,
                  ).isBefore(today),
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return matches.isEmpty ? null : matches.first.date;
  }

  Future<Map<String, dynamic>> _load() async {
    final cached = _cache;
    if (cached != null) return cached;
    try {
      final raw = await rootBundle.loadString(_assetPath);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _cache = decoded;
      return decoded;
    } catch (_) {
      return const {};
    }
  }

  static List<Festival> _festivalList(
    Object? source, {
    FestivalType? type,
    bool isPanIndiaHoliday = false,
  }) {
    final list = source as List<dynamic>? ?? const [];
    return list
        .map((entry) {
          final map = entry as Map<String, dynamic>;
          final date = _parseDate(map['date']);
          final name = map['name']?.toString().trim();
          if (date == null || name == null || name.isEmpty) return null;
          final category = map['category']?.toString() ?? '';
          return Festival(
            name: name,
            nameHindi: name,
            date: date,
            type: type ?? _festivalType(category, name),
            description: _descriptionFor(map),
            isPanIndiaHoliday: isPanIndiaHoliday,
          );
        })
        .whereType<Festival>()
        .toList();
  }

  static List<PanjikaEventItem> _eventList(
    Object? source,
    String language, {
    String? subtitle,
  }) {
    final list = source as List<dynamic>? ?? const [];
    final items = list
        .map((entry) {
          final map = entry as Map<String, dynamic>;
          final date = _parseDate(map['date']);
          final name = map['name']?.toString().trim();
          if (date == null || name == null || name.isEmpty) return null;
          final jurisdictions = _stringList(map['jurisdiction_codes']);
          final id = map['id']?.toString() ?? '${_dateKey(date)}-$name';
          return PanjikaEventItem(
            id: id,
            title: name,
            subtitle: subtitle ?? _eventSubtitle(map, language),
            date: date,
            description: _descriptionFor(map),
            extraLine: _extraLine(map, language),
            startLabel: map['vrat_date']?.toString(),
            endLabel: map['darsha_date']?.toString(),
            paranLabel: map['tradition']?.toString(),
            jurisdictionCodes: jurisdictions,
          );
        })
        .whereType<PanjikaEventItem>()
        .toList();
    return _dedupeEvents(items);
  }

  static List<PanjikaEventItem> _eventsForJurisdiction(
    List<PanjikaEventItem> source,
    String code,
  ) {
    return source.where((item) {
      return item.jurisdictionCodes.isEmpty ||
          item.jurisdictionCodes.contains(code);
    }).toList();
  }

  static List<Festival> _dedupeFestivals(List<Festival> items) {
    final map = <String, Festival>{};
    for (final item in items) {
      final key = '${_dateKey(item.date)}_${item.name.toLowerCase()}';
      final existing = map[key];
      if (existing == null ||
          (!existing.isPanIndiaHoliday && item.isPanIndiaHoliday)) {
        map[key] = item;
      }
    }
    if (map.isEmpty) return festivalData;
    return map.values.toList();
  }

  static List<PanjikaEventItem> _dedupeEvents(List<PanjikaEventItem> items) {
    final map = <String, PanjikaEventItem>{};
    for (final item in items) {
      final key = '${_dateKey(item.date)}_${item.title.toLowerCase()}';
      map.putIfAbsent(key, () => item);
    }
    return map.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  static FestivalType _festivalType(String category, String name) {
    final lower = '$category $name'.toLowerCase();
    if (lower.contains('ekadashi')) return FestivalType.ekadashi;
    if (lower.contains('purnima')) return FestivalType.purnima;
    if (lower.contains('amavasya')) return FestivalType.amavasya;
    if (lower.contains('grahan') || lower.contains('eclipse')) {
      return FestivalType.eclipse;
    }
    if (lower.contains('holiday') || lower.contains('public')) {
      return FestivalType.holiday;
    }
    if (lower.contains('vrat') || lower.contains('fast')) {
      return FestivalType.fasting;
    }
    if (lower.contains('akshaya') || lower.contains('muhurat')) {
      return FestivalType.auspicious;
    }
    return FestivalType.festival;
  }

  static String _descriptionFor(Map<String, dynamic> map) {
    final parts = <String>[
      if (map['weekday'] != null) map['weekday'].toString(),
      if (map['category'] != null) _titleCaseWords(map['category'].toString()),
      if (map['tradition'] != null) map['tradition'].toString(),
      if (map['visibility_note'] != null) map['visibility_note'].toString(),
    ];
    return parts.where((part) => part.trim().isNotEmpty).join(' • ');
  }

  static String? _eventSubtitle(Map<String, dynamic> map, String language) {
    final category = map['category']?.toString();
    if (category == null || category.trim().isEmpty) return null;
    return _titleCaseWords(category);
  }

  static String? _extraLine(Map<String, dynamic> map, String language) {
    final visibility = map['global_visibility']?.toString();
    if (visibility != null && visibility.trim().isNotEmpty) {
      return visibility;
    }
    final scope = map['source_scope_text']?.toString();
    if (scope != null && scope.trim().isNotEmpty) {
      return 'Applies to: $scope';
    }
    return null;
  }

  static List<String> _stringList(Object? source) {
    return (source as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  static DateTime? _parseDate(Object? value) {
    final text = value?.toString();
    if (text == null || text.isEmpty) return null;
    return DateTime.tryParse(text);
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String _titleCaseWords(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
