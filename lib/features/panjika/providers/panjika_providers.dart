import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../profile/providers/profile_providers.dart';
import '../data/india_hindu_calendar_service.dart';
import '../data/models/panjika_event_item.dart';
import '../data/tithi_list_service.dart';

final tithiListProvider = FutureProvider.autoDispose
    .family<List<PanjikaEventItem>, PanjikaTithiKind>((ref, kind) async {
      final profile = ref.watch(profileProvider);
      return TithiListService.instance.fetchEvents(
        kind: kind,
        profile: profile,
        language: profile.language,
      );
    });

final eclipseListProvider = FutureProvider.autoDispose<List<PanjikaEventItem>>((
  ref,
) async {
  final language = ref.watch(profileProvider).language;
  return IndiaHinduCalendarService.instance.loadEclipses(language);
});

final pujaListProvider = FutureProvider.autoDispose<List<PanjikaEventItem>>((
  ref,
) async {
  final language = ref.watch(profileProvider).language;
  return IndiaHinduCalendarService.instance.loadPujaEvents(language);
});

final holidayListProvider =
    FutureProvider.autoDispose<Map<HolidayRegion, List<PanjikaEventItem>>>((
      ref,
    ) async {
      final language = ref.watch(profileProvider).language;
      return IndiaHinduCalendarService.instance.loadHolidays(language);
    });

final ageProfilesProvider =
    StateNotifierProvider<AgeProfilesController, List<AgeProfile>>((ref) {
      return AgeProfilesController();
    });

class AgeProfilesController extends StateNotifier<List<AgeProfile>> {
  AgeProfilesController() : super(const []) {
    _restore();
  }

  static const _storageKey = 'panjika_age_profiles_v1';

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      state = list
          .map((e) => AgeProfile.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      state = const [];
    }
  }

  Future<void> add(AgeProfile profile) async {
    state = [...state, profile];
    await _persist();
  }

  Future<void> updateAt(int index, AgeProfile profile) async {
    final next = [...state];
    if (index < 0 || index >= next.length) return;
    next[index] = profile;
    state = next;
    await _persist();
  }

  Future<void> removeAt(int index) async {
    final next = [...state]..removeAt(index);
    state = next;
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(state.map((p) => p.toJson()).toList()),
    );
  }
}
