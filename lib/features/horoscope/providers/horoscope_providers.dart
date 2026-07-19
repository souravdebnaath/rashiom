import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/zodiac_signs.dart';
import '../data/models/zodiac_sign.dart';
import '../data/models/daily_horoscope.dart';
import '../data/models/period_horoscope.dart';
import '../data/mock/daily_horoscope_data.dart';
import '../data/mock/period_horoscope_data.dart';
import '../../profile/providers/profile_providers.dart';

final zodiacSignsProvider = Provider<List<ZodiacSign>>((ref) => zodiacSigns);

final selectedSignProvider = StateProvider<ZodiacSign>((ref) {
  return ref.watch(profileProvider).zodiacSign;
});

final dailyHoroscopeProvider = Provider.family<DailyHoroscope, String>((
  ref,
  signName,
) {
  return dailyHoroscopeData[signName] ?? dailyHoroscopeData['Leo']!;
});

final todaysHoroscopeProvider = Provider<DailyHoroscope>((ref) {
  final sign = ref.watch(selectedSignProvider);
  return ref.watch(dailyHoroscopeProvider(sign.name));
});

final periodHoroscopeProvider =
    Provider.family<PeriodHoroscope, ({String sign, String period})>((
      ref,
      params,
    ) {
      return getPeriodHoroscope(params.sign, params.period);
    });

final selectedPeriodProvider = StateProvider<String>((ref) => 'weekly');
final selectedHoroscopeTabProvider = StateProvider<int>(
  (ref) => 0,
); // 0: Career, 1: Love, 2: Health, 3: Finance
