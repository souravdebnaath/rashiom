import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../calendar/data/mock/festival_data.dart';
import '../../calendar/data/models/festival.dart';
import '../../profile/data/models/user_profile.dart';
import '../../panchang/data/models/panchang.dart';
import 'india_hindu_calendar_service.dart';
import 'models/panjika_event_item.dart';
import 'panjika_tithi_reference.dart';

class TithiListService {
  TithiListService._();

  static final instance = TithiListService._();
  static const _cacheVersion = 'v4';

  Future<List<PanjikaEventItem>> fetchEvents({
    required PanjikaTithiKind kind,
    required UserProfile profile,
    required String language,
  }) async {
    final jsonEvents = await IndiaHinduCalendarService.instance.loadTithiEvents(
      kind,
      language,
    );
    if (jsonEvents.isNotEmpty) return jsonEvents;

    final cacheKey =
        'panjika_tithi_${_cacheVersion}_${kind.name}_${profile.placeOfBirth ?? 'kolkata'}';
    final prefs = await SharedPreferences.getInstance();
    final cachedAt = prefs.getInt('${cacheKey}_at');
    final cachedRaw = prefs.getString(cacheKey);
    if (cachedAt != null &&
        cachedRaw != null &&
        DateTime.now().millisecondsSinceEpoch - cachedAt <
            const Duration(hours: 24).inMilliseconds) {
      return _decodeList(cachedRaw);
    }

    final ist = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final today = DateTime(ist.year, ist.month, ist.day);
    final startYear = today.year - 1;
    final endYear = today.year + 2;

    final referenceEvents = <PanjikaEventItem>[];
    for (var year = startYear; year <= endYear; year++) {
      referenceEvents.addAll(
        PanjikaTithiReference.eventsFor(
          kind: kind,
          year: year,
          language: language,
        ),
      );
    }

    final festivalType = switch (kind) {
      PanjikaTithiKind.ekadashi => FestivalType.ekadashi,
      PanjikaTithiKind.amavasya => FestivalType.amavasya,
      PanjikaTithiKind.purnima => FestivalType.purnima,
    };

    final namedFestivals = festivalData
        .where((f) => f.type == festivalType)
        .map((f) => _fromFestival(f, language))
        .toList();

    final start = DateTime(today.year - 1, today.month, today.day);
    final end = DateTime(today.year + 2, today.month, today.day);
    final apiEvents = await _scanPanchang(
      profile: profile,
      kind: kind,
      start: start,
      end: end,
      language: language,
    );

    final merged = _mergeByDate(
      primary: [...referenceEvents, ...namedFestivals],
      secondary: apiEvents,
    );

    await prefs.setString(cacheKey, jsonEncode(merged.map(_encode).toList()));
    await prefs.setInt('${cacheKey}_at', DateTime.now().millisecondsSinceEpoch);
    return merged;
  }

  static List<PanjikaEventItem> _mergeByDate({
    required List<PanjikaEventItem> primary,
    required List<PanjikaEventItem> secondary,
  }) {
    String dateKey(DateTime date) =>
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final merged = <String, PanjikaEventItem>{};

    for (final item in primary) {
      merged[dateKey(item.date)] = item;
    }

    for (final item in secondary) {
      final key = dateKey(item.date);
      final existing = merged[key];
      if (existing == null) {
        merged[key] = item;
        continue;
      }
      if (_isGenericTitle(existing.title) && !_isGenericTitle(item.title)) {
        merged[key] = item.copyWith(
          startLabel: item.startLabel ?? existing.startLabel,
          endLabel: item.endLabel ?? existing.endLabel,
          paranLabel: item.paranLabel ?? existing.paranLabel,
        );
      } else if (existing.paranLabel == null && item.paranLabel != null) {
        merged[key] = existing.copyWith(
          startLabel: item.startLabel ?? existing.startLabel,
          endLabel: item.endLabel ?? existing.endLabel,
          paranLabel: item.paranLabel,
        );
      }
    }

    return merged.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  static bool _isGenericTitle(String title) {
    final lower = title.toLowerCase();
    return lower.contains('ekadashi •') ||
        lower.contains('amavasya •') ||
        lower.contains('purnima •') ||
        lower == 'ekadashi' ||
        lower == 'amavasya' ||
        lower == 'purnima';
  }

  Future<List<PanjikaEventItem>> _scanPanchang({
    required UserProfile profile,
    required PanjikaTithiKind kind,
    required DateTime start,
    required DateTime end,
    required String language,
  }) async {
    final items = <PanjikaEventItem>[];
    final dates = <DateTime>[];
    var cursor = start;
    while (!cursor.isAfter(end)) {
      dates.add(cursor);
      cursor = cursor.add(const Duration(days: 1));
    }

    const batchSize = 8;
    for (var i = 0; i < dates.length; i += batchSize) {
      final batch = dates.skip(i).take(batchSize);
      final results = await Future.wait(
        batch.map((date) async {
          try {
            final panchang = await FreeAstrologyApiService.instance
                .fetchPanchangForDate(
                  profile,
                  date,
                  time: const TimeOfDay(hour: 5, minute: 45),
                );
            if (_matchesKind(kind, panchang)) {
              return _fromPanchang(panchang, kind, language);
            }
          } catch (_) {}
          return null;
        }),
      );
      items.addAll(results.whereType<PanjikaEventItem>());
    }
    return items;
  }

  static bool _matchesKind(PanjikaTithiKind kind, Panchang panchang) {
    final name = panchang.tithi.toLowerCase();
    final paksha = panchang.paksha.toLowerCase();
    final isKrishna = paksha.contains('krishna') || paksha.contains('কৃষ্ণ');
    final isShukla = paksha.contains('shukla') || paksha.contains('শুক্ল');

    return switch (kind) {
      PanjikaTithiKind.ekadashi =>
        panchang.tithiNumber == 11 ||
            name.contains('ekadashi') ||
            name.contains('একাদশ'),
      PanjikaTithiKind.amavasya =>
        name.contains('amavasya') ||
            name.contains('amabarsha') ||
            name.contains('অমাবস্য') ||
            (panchang.tithiNumber == 15 && isKrishna) ||
            panchang.lunarDay == 30,
      PanjikaTithiKind.purnima =>
        name.contains('purnima') ||
            name.contains('purnima') ||
            name.contains('পূর্ণিম') ||
            (panchang.tithiNumber == 15 && isShukla) ||
            panchang.lunarDay == 15,
    };
  }

  static PanjikaEventItem _fromPanchang(
    Panchang panchang,
    PanjikaTithiKind kind,
    String language,
  ) {
    final label = switch (kind) {
      PanjikaTithiKind.ekadashi => AppLocalizations.tr('Ekadashi', language),
      PanjikaTithiKind.amavasya => AppLocalizations.tr('Amavasya', language),
      PanjikaTithiKind.purnima => AppLocalizations.tr('Purnima', language),
    };
    final id =
        '${kind.name}_${panchang.date.toIso8601String().split('T').first}';
    return PanjikaEventItem(
      id: id,
      title: '${panchang.tithi} • $label',
      subtitle: '${panchang.paksha} • ${panchang.weekday}',
      date: panchang.date,
      description: '${panchang.tithi} (${panchang.paksha})',
      startLabel: panchang.tithi,
      endLabel: panchang.tithiEndTime,
      paranLabel: panchang.tithiEndTime,
    );
  }

  static PanjikaEventItem _fromFestival(Festival festival, String language) {
    return PanjikaEventItem(
      id: 'festival_${festival.date.toIso8601String().split('T').first}_${festival.name}',
      title: AppLocalizations.tr(festival.name, language),
      subtitle: AppLocalizations.tr('Fast', language),
      date: festival.date,
      description: AppLocalizations.tr(festival.description, language),
    );
  }

  static Map<String, dynamic> _encode(PanjikaEventItem item) => {
    'id': item.id,
    'title': item.title,
    'subtitle': item.subtitle,
    'date': item.date.toIso8601String(),
    'description': item.description,
    'extraLine': item.extraLine,
    'startLabel': item.startLabel,
    'endLabel': item.endLabel,
    'paranLabel': item.paranLabel,
  };

  static List<PanjikaEventItem> _decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((entry) {
      final map = entry as Map<String, dynamic>;
      return PanjikaEventItem(
        id: map['id'] as String,
        title: map['title'] as String,
        subtitle: map['subtitle'] as String?,
        date: DateTime.parse(map['date'] as String),
        description: map['description'] as String? ?? '',
        extraLine: map['extraLine'] as String?,
        startLabel: map['startLabel'] as String?,
        endLabel: map['endLabel'] as String?,
        paranLabel: map['paranLabel'] as String?,
      );
    }).toList();
  }
}
