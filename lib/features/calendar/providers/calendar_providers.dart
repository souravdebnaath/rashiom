import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/festival.dart';
import '../data/mock/festival_data.dart';
import '../../panjika/data/india_hindu_calendar_service.dart';

final festivalsProvider = FutureProvider<List<Festival>>(
  (ref) => IndiaHinduCalendarService.instance.loadFestivals(),
);

final upcomingFestivalProvider = FutureProvider<Festival?>((ref) async {
  final festivals = await ref.watch(festivalsProvider.future);
  return _upcomingFestival(festivals);
});

final selectedMonthProvider = StateProvider<int>((ref) => DateTime.now().month);
final selectedYearProvider = StateProvider<int>((ref) => DateTime.now().year);
final filterTypeProvider = StateProvider<FestivalType>(
  (ref) => FestivalType.all,
);

final filteredFestivalsProvider = FutureProvider<List<Festival>>((ref) async {
  final allFestivals = await ref.watch(festivalsProvider.future);
  final type = ref.watch(filterTypeProvider);
  final month = ref.watch(selectedMonthProvider);
  final year = ref.watch(selectedYearProvider);

  List<Festival> festivals;
  if (type != FestivalType.all) {
    festivals = allFestivals.where((f) => f.type == type).toList();
    festivals = festivals
        .where((f) => f.date.month == month && f.date.year == year)
        .toList();
  } else {
    festivals = allFestivals
        .where((f) => f.date.month == month && f.date.year == year)
        .toList();
  }
  return festivals;
});

Festival? _upcomingFestival(List<Festival> festivals) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final upcoming =
      festivals
          .where(
            (f) => !DateTime(
              f.date.year,
              f.date.month,
              f.date.day,
            ).isBefore(today),
          )
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
  if (upcoming.isNotEmpty) return upcoming.first;
  return getUpcomingFestival();
}
