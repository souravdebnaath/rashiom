import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/models/panchang.dart';
import '../data/mock/panchang_data.dart';

final todaysPanchangProvider = FutureProvider<Panchang>((ref) async {
  final profile = ref.watch(profileProvider);
  try {
    return await FreeAstrologyApiService.instance.fetchTodaysPanchang(profile);
  } catch (_) {
    return getTodaysPanchang();
  }
});

final todaysPanchangFallbackProvider = Provider<Panchang>((ref) {
  return ref.watch(todaysPanchangProvider).valueOrNull ?? getTodaysPanchang();
});
