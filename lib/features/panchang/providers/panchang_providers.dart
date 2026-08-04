import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/models/panchang.dart';
import '../data/mock/panchang_data.dart';

/// Refreshes at midnight IST so panchang, sunrise, and sunset roll over daily.
final kolkataCalendarDayProvider = Provider<DateTime>((ref) {
  final timer = Timer.periodic(const Duration(minutes: 1), (_) {
    ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);

  final ist = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
  return DateTime(ist.year, ist.month, ist.day);
});

final todaysPanchangProvider = FutureProvider<Panchang>((ref) async {
  ref.watch(kolkataCalendarDayProvider);
  final profile = ref.watch(profileProvider);
  return FreeAstrologyApiService.instance.fetchTodaysPanchang(profile);
});

final todaysPanchangFallbackProvider = Provider<Panchang>((ref) {
  return ref.watch(todaysPanchangProvider).valueOrNull ?? getTodaysPanchang();
});
