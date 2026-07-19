import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/festival.dart';
import '../data/mock/festival_data.dart';

final festivalsProvider = Provider<List<Festival>>((ref) => festivalData);

final upcomingFestivalProvider = Provider<Festival?>(
  (ref) => getUpcomingFestival(),
);

final selectedMonthProvider = StateProvider<int>((ref) => DateTime.now().month);
final selectedYearProvider = StateProvider<int>((ref) => DateTime.now().year);
final filterTypeProvider = StateProvider<FestivalType>(
  (ref) => FestivalType.all,
);

final filteredFestivalsProvider = Provider<List<Festival>>((ref) {
  final type = ref.watch(filterTypeProvider);
  final month = ref.watch(selectedMonthProvider);
  final year = ref.watch(selectedYearProvider);

  List<Festival> festivals;
  if (type != FestivalType.all) {
    festivals = getFestivalsByType(type);
    festivals = festivals
        .where((f) => f.date.month == month && f.date.year == year)
        .toList();
  } else {
    festivals = getFestivalsByMonth(month, year);
  }
  return festivals;
});
