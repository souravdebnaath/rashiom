import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../horoscope/providers/horoscope_providers.dart';
import '../../../panchang/data/models/panchang.dart';
import '../../../panchang/providers/panchang_providers.dart';
import '../../../profile/providers/profile_providers.dart';

class LuckySection extends ConsumerWidget {
  const LuckySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horoscope = ref.watch(todaysHoroscopeProvider);
    final panchang = ref.watch(todaysPanchangProvider).valueOrNull;
    final language = ref.watch(profileProvider).language;
    final luck = _DailyLuck.fromPanchang(
      panchang,
      fallbackNumber: horoscope.luckyNumber,
      fallbackColor: horoscope.luckyColor,
      fallbackColorHex: horoscope.luckyColorHex,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.tr('Today\'s Luck', language),
                    style: AppTextStyles.heading3(
                      color: AppColors.onBackground,
                    ).copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.26),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.tr('Vedic verified', language),
                    style: AppTextStyles.caption(
                      color: AppColors.gold,
                    ).copyWith(fontWeight: FontWeight.w900, fontSize: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: _LuckCard(
                    value: luck.numberText,
                    label: AppLocalizations.tr('Lucky Numbers', language),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _LuckCard(
                    swatches: luck.colors,
                    label: AppLocalizations.tr('Lucky colors', language),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _LuckCard(
                    value: luck.alphabetText(language),
                    label: AppLocalizations.tr('Lucky Alphabets', language),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              AppLocalizations.tr(
                'Based on today\'s tithi, nakshatra and Moon sign',
                language,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(
                color: AppColors.subtitle.withValues(alpha: 0.86),
              ).copyWith(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _LuckCard extends StatelessWidget {
  final String? value;
  final List<Color>? swatches;
  final String label;

  const _LuckCard({this.value, this.swatches, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94,
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.purpleGlow.withValues(alpha: 0.58),
            AppColors.surfaceLight.withValues(alpha: 0.88),
            AppColors.background.withValues(alpha: 0.72),
          ],
        ),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.42)),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (swatches == null)
            Text(
              value ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.heading3(
                color: AppColors.onBackground,
              ).copyWith(fontWeight: FontWeight.w900, fontSize: 22),
            )
          else
            Row(
              children: [
                for (final color in swatches!)
                  Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      border: Border.all(
                        color: AppColors.champagne.withValues(alpha: 0.72),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.30),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          const Spacer(),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(
              color: AppColors.cream.withValues(alpha: 0.92),
            ).copyWith(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _DailyLuck {
  final List<int> numbers;
  final List<Color> colors;
  final List<String> syllables;

  const _DailyLuck({
    required this.numbers,
    required this.colors,
    required this.syllables,
  });

  String get numberText => numbers.join(', ');

  String alphabetText(String language) {
    final letters = <String>{};
    for (final value in syllables) {
      if (value.trim().isEmpty) continue;
      letters.add(value.trim()[0].toUpperCase());
      if (letters.length == 2) break;
    }
    return letters.join(', ');
  }

  static _DailyLuck fromPanchang(
    Panchang? panchang, {
    required int fallbackNumber,
    required String fallbackColor,
    required String fallbackColorHex,
  }) {
    final tithiNumber = _tithiNumber[panchang?.tithi] ?? fallbackNumber;
    final nakshatraNumber = _nakshatraNumber[panchang?.nakshatra] ?? 1;
    final weekdayNumber = _weekdayNumber[panchang?.weekday] ?? 1;
    final moonSignNumber = _moonSignNumber[panchang?.moonSign] ?? 5;

    final seedNumbers = <int>{
      _singleDigit(nakshatraNumber),
      _singleDigit(tithiNumber + weekdayNumber),
      _singleDigit(nakshatraNumber + moonSignNumber + tithiNumber),
    }.toList();

    final syllables =
        _moonSignSyllables[panchang?.moonSign] ??
        _nakshatraSyllables[panchang?.nakshatra] ??
        const ['L', 'M'];

    return _DailyLuck(
      numbers: seedNumbers,
      colors: [
        _weekdayColor[panchang?.weekday] ?? _parseColor(fallbackColorHex),
        _moonSignColor[panchang?.moonSign] ?? _namedColor(fallbackColor),
      ],
      syllables: syllables,
    );
  }

  static int _singleDigit(int value) {
    var n = value.abs();
    while (n > 9) {
      n = n
          .toString()
          .split('')
          .map(int.parse)
          .fold<int>(0, (sum, digit) => sum + digit);
    }
    return n == 0 ? 9 : n;
  }

  static Color _parseColor(String hex) {
    final normalized = hex.replaceFirst('#', '');
    final value = int.tryParse('FF$normalized', radix: 16);
    return value == null ? AppColors.primary : Color(value);
  }

  static Color _namedColor(String name) {
    return switch (name.toLowerCase()) {
      'gold' => AppColors.gold,
      'red' || 'deep red' => AppColors.rose,
      'green' || 'sea green' => AppColors.mint,
      'yellow' => AppColors.saffron,
      'silver' => const Color(0xFFC9C8D2),
      'pink' => const Color(0xFFE574B6),
      'purple' => AppColors.primary,
      'brown' => const Color(0xFFB8794A),
      'navy blue' || 'electric blue' => AppColors.royalBlue,
      _ => AppColors.gold,
    };
  }

  static const _tithiNumber = {
    'Pratipada': 1,
    'Dwitiya': 2,
    'Tritiya': 3,
    'Chaturthi': 4,
    'Panchami': 5,
    'Shashthi': 6,
    'Saptami': 7,
    'Ashtami': 8,
    'Navami': 9,
    'Dashami': 10,
    'Ekadashi': 11,
    'Dwadashi': 12,
    'Trayodashi': 13,
    'Chaturdashi': 14,
    'Purnima': 15,
    'Amavasya': 30,
  };

  static const _nakshatraNumber = {
    'Ashwini': 1,
    'Bharani': 2,
    'Krittika': 3,
    'Kritika': 3,
    'Rohini': 4,
    'Mrigashira': 5,
    'Ardra': 6,
    'Punarvasu': 7,
    'Pushya': 8,
    'Ashlesha': 9,
    'Magha': 10,
    'Purva Phalguni': 11,
    'Uttara Phalguni': 12,
    'Hasta': 13,
    'Chitra': 14,
    'Swati': 15,
    'Vishakha': 16,
    'Anuradha': 17,
    'Jyeshtha': 18,
    'Mula': 19,
    'Purva Ashadha': 20,
    'Uttara Ashadha': 21,
    'Shravana': 22,
    'Dhanishta': 23,
    'Shatabhisha': 24,
    'Purva Bhadrapada': 25,
    'Uttara Bhadrapada': 26,
    'Revati': 27,
  };

  static const _weekdayNumber = {
    'Sunday': 1,
    'Monday': 2,
    'Tuesday': 9,
    'Wednesday': 5,
    'Thursday': 3,
    'Friday': 6,
    'Saturday': 8,
  };

  static const _moonSignNumber = {
    'Aries': 1,
    'Taurus': 2,
    'Gemini': 3,
    'Cancer': 4,
    'Leo': 5,
    'Virgo': 6,
    'Libra': 7,
    'Scorpio': 8,
    'Sagittarius': 9,
    'Capricorn': 10,
    'Aquarius': 11,
    'Pisces': 12,
  };

  static const _weekdayColor = {
    'Sunday': AppColors.gold,
    'Monday': Color(0xFFC9C8D2),
    'Tuesday': AppColors.rose,
    'Wednesday': AppColors.mint,
    'Thursday': AppColors.saffron,
    'Friday': Color(0xFFF7E7B5),
    'Saturday': AppColors.royalBlue,
  };

  static const _moonSignColor = {
    'Aries': AppColors.rose,
    'Taurus': AppColors.mint,
    'Gemini': AppColors.saffron,
    'Cancer': Color(0xFFC9C8D2),
    'Leo': AppColors.gold,
    'Virgo': AppColors.royalBlue,
    'Libra': Color(0xFFE574B6),
    'Scorpio': Color(0xFF991B1B),
    'Sagittarius': AppColors.primary,
    'Capricorn': Color(0xFFB8794A),
    'Aquarius': AppColors.royalBlue,
    'Pisces': Color(0xFF2DD4BF),
  };

  static const _nakshatraSyllables = {
    'Ashwini': ['Chu', 'Che', 'Cho', 'La'],
    'Bharani': ['Li', 'Lu', 'Le', 'Lo'],
    'Krittika': ['A', 'Ee', 'U', 'E'],
    'Kritika': ['A', 'Ee', 'U', 'E'],
    'Rohini': ['O', 'Va', 'Vi', 'Vu'],
    'Mrigashira': ['Ve', 'Vo', 'Ka', 'Ki'],
    'Ardra': ['Ku', 'Gha', 'Na', 'Cha'],
    'Punarvasu': ['Ke', 'Ko', 'Ha', 'Hi'],
    'Pushya': ['Hu', 'He', 'Ho', 'Da'],
    'Ashlesha': ['De', 'Du', 'De', 'Do'],
    'Magha': ['Ma', 'Me', 'Mu', 'Me'],
    'Purva Phalguni': ['Mo', 'Ta', 'Ti', 'Tu'],
    'Uttara Phalguni': ['Te', 'To', 'Pa', 'Pi'],
    'Hasta': ['Pu', 'Sha', 'Na', 'Tha'],
    'Chitra': ['Pe', 'Po', 'Ra', 'Ri'],
    'Swati': ['Ru', 'Re', 'Ro', 'Ta'],
    'Vishakha': ['Ti', 'Tu', 'Te', 'To'],
    'Anuradha': ['Na', 'Ni', 'Nu', 'Ne'],
    'Jyeshtha': ['No', 'Ya', 'Yi', 'Yu'],
    'Mula': ['Ye', 'Yo', 'Ba', 'Bi'],
    'Purva Ashadha': ['Bhu', 'Dha', 'Pha', 'Dha'],
    'Uttara Ashadha': ['Bhe', 'Bho', 'Ja', 'Ji'],
    'Shravana': ['Ju', 'Je', 'Jo', 'Gha'],
    'Dhanishta': ['Ga', 'Gi', 'Gu', 'Ge'],
    'Shatabhisha': ['Go', 'Sa', 'Si', 'Su'],
    'Purva Bhadrapada': ['Se', 'So', 'Da', 'Di'],
    'Uttara Bhadrapada': ['Du', 'Tha', 'Jha', 'Na'],
    'Revati': ['De', 'Do', 'Cha', 'Chi'],
  };

  static const _moonSignSyllables = {
    'Aries': ['A', 'L'],
    'Taurus': ['B', 'V'],
    'Gemini': ['K', 'C'],
    'Cancer': ['D', 'H'],
    'Leo': ['M', 'T'],
    'Virgo': ['P', 'Th'],
    'Libra': ['R', 'T'],
    'Scorpio': ['N', 'Y'],
    'Sagittarius': ['B', 'D'],
    'Capricorn': ['Kh', 'J'],
    'Aquarius': ['G', 'S'],
    'Pisces': ['D', 'Ch'],
  };
}
