import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/zodiac_signs.dart';
import '../data/models/zodiac_sign.dart';
import '../data/models/daily_horoscope.dart';
import '../data/models/period_horoscope.dart';
import '../data/mock/daily_horoscope_data.dart';
import '../data/mock/period_horoscope_data.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../profile/providers/profile_providers.dart';

final zodiacSignsProvider = Provider<List<ZodiacSign>>((ref) => zodiacSigns);

final selectedSignProvider = StateProvider<ZodiacSign>((ref) {
  return ref.watch(profileProvider).zodiacSign;
});

final dailyHoroscopeProvider = Provider.family<DailyHoroscope, String>((
  ref,
  signName,
) {
  final base = dailyHoroscopeData[signName] ?? dailyHoroscopeData['Leo']!;
  return _dailyUpdatedHoroscope(base, DateTime.now());
});

final todaysHoroscopeProvider = Provider<DailyHoroscope>((ref) {
  final sign = ref.watch(selectedSignProvider);
  return ref.watch(dailyHoroscopeProvider(sign.name));
});

final dailyHoroscopeForDateProvider =
    Provider.family<DailyHoroscope, ({String signName, int dayOffset})>((
      ref,
      params,
    ) {
      final base =
          dailyHoroscopeData[params.signName] ?? dailyHoroscopeData['Leo']!;
      return _dailyUpdatedHoroscope(
        base,
        _kolkataDateForOffset(params.dayOffset),
      );
    });

final dailyLuckyForecastProvider = FutureProvider<DailyLuckyForecast>((
  ref,
) async {
  final sign = ref.watch(selectedSignProvider);
  final language = ref.watch(profileProvider).language;
  // Fetches Free Astrology once per day (Kolkata) per selected app language.
  return FreeAstrologyApiService.instance.fetchDailyLuckyForecast(
    sign: sign,
    locale: language,
  );
});

final dailyLuckyForecastForDateProvider =
    FutureProvider.family<
      DailyLuckyForecast,
      ({ZodiacSign sign, String locale, int dayOffset})
    >((ref, params) async {
      return FreeAstrologyApiService.instance.fetchDailyLuckyForecast(
        sign: params.sign,
        locale: params.locale,
        date: _kolkataDateForOffset(params.dayOffset),
      );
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

DailyHoroscope _dailyUpdatedHoroscope(DailyHoroscope base, DateTime date) {
  final seed = date.year * 10000 + date.month * 100 + date.day;
  final offset =
      (seed + base.sign.name.codeUnits.fold<int>(0, (a, b) => a + b));
  final luckyNumber = _singleDigit(base.luckyNumber + offset);
  final color = _dailyColors[offset % _dailyColors.length];
  final mood = _dailyMoods[offset % _dailyMoods.length];
  final hour = 6 + (offset % 12);
  final rating = 3.5 + ((offset % 3) * .5);

  return DailyHoroscope(
    sign: base.sign,
    date: DateTime(date.year, date.month, date.day),
    rating: rating.clamp(3.0, 4.5),
    mood: mood,
    luckyNumber: luckyNumber,
    luckyColor: color.label,
    luckyColorHex: color.hex,
    luckyTime: '${_timeLabel(hour)} - ${_timeLabel(hour == 12 ? 1 : hour + 1)}',
    advice: _dailyAdvice[offset % _dailyAdvice.length],
    dont: _dailyDont[offset % _dailyDont.length],
    affirmation: _dailyAffirmations[offset % _dailyAffirmations.length],
    prediction:
        '${base.sign.name}, ${_dailyPredictions[offset % _dailyPredictions.length]}',
  );
}

DateTime _kolkataDateForOffset(int dayOffset) {
  final utc = DateTime.now().toUtc();
  final kolkata = utc.add(const Duration(hours: 5, minutes: 30));
  final target = kolkata.add(Duration(days: dayOffset));
  return DateTime(target.year, target.month, target.day);
}

int _singleDigit(int value) {
  var result = value.abs();
  while (result > 9) {
    result = result
        .toString()
        .split('')
        .map(int.parse)
        .fold<int>(0, (sum, digit) => sum + digit);
  }
  return result == 0 ? 9 : result;
}

String _timeLabel(int hour) {
  final normalized = ((hour - 1) % 12) + 1;
  final suffix = hour >= 12 ? 'PM' : 'AM';
  return '$normalized:00 $suffix';
}

const _dailyColors = [
  (label: 'Saffron', hex: '#F97316'),
  (label: 'Gold', hex: '#F59E0B'),
  (label: 'Pearl White', hex: '#F8FAFC'),
  (label: 'Royal Blue', hex: '#2563EB'),
  (label: 'Rose Pink', hex: '#EC4899'),
  (label: 'Emerald', hex: '#10B981'),
];

const _dailyMoods = [
  'Focused & Blessed',
  'Calm & Productive',
  'Confident & Grounded',
  'Creative & Positive',
  'Patient & Magnetic',
  'Balanced & Hopeful',
];

const _dailyAdvice = [
  'Start with the most important task and keep your communication simple.',
  'Take one practical step toward a pending goal before noon.',
  'Listen carefully before deciding; one useful detail can change the outcome.',
  'Choose steady progress over hurry, especially in work and money matters.',
  'Give time to health, hydration, and a short break between responsibilities.',
  'Share appreciation with someone close; support returns when you need it.',
];

const _dailyDont = [
  'Avoid reacting quickly to messages or small disagreements.',
  'Do not overspend on comfort purchases; keep the budget clear.',
  'Avoid delaying a necessary conversation at work or home.',
  'Do not compare your pace with others; your timing is different today.',
  'Avoid skipping meals, rest, or small health routines.',
  'Do not promise more than you can complete today.',
];

const _dailyAffirmations = [
  'I move with patience, clarity, and divine support.',
  'Today I attract useful opportunities through steady action.',
  'My mind is calm, my heart is strong, and my path is guided.',
  'I choose discipline, kindness, and positive results.',
  'Every small step I take today creates better fortune.',
  'I am protected, focused, and ready for the blessings of today.',
];

const _dailyPredictions = [
  'today favors clean decisions, steady work, and warm communication. A small improvement in routine can bring visible progress.',
  'the day brings a useful chance to correct something that was pending. Stay practical and avoid unnecessary arguments.',
  'your energy is better when you focus on one priority at a time. Support from someone close can make the day lighter.',
  'a patient approach will help in career, money, and relationships. Trust facts more than assumptions today.',
  'fresh movement is possible in a stuck matter. Keep your words soft and your plans realistic.',
  'your intuition is active today. Use it with discipline, and avoid rushing financial or emotional decisions.',
];
