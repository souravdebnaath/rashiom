import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/free_astrology_api_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/rashiom_design.dart';
import '../../../horoscope/data/models/daily_horoscope.dart';
import '../../../horoscope/providers/horoscope_providers.dart';
import '../../../profile/providers/profile_providers.dart';

class LuckySection extends ConsumerWidget {
  const LuckySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horoscope = ref.watch(todaysHoroscopeProvider);
    final luckyAsync = ref.watch(dailyLuckyForecastProvider);
    final lucky =
        luckyAsync.valueOrNull ??
        (luckyAsync.hasError ? _fallbackForecast(horoscope) : _emptyForecast);
    final language = ref.watch(profileProvider).language;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _LuckyCard(
              label: AppLocalizations.tr('Lucky Numbers', language),
              child: _NumberRow(numbers: lucky.luckyNumbers),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _LuckyCard(
              label: AppLocalizations.tr('Lucky colors', language),
              child: _ColorRow(colors: lucky.luckyColors),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _LuckyCard(
              label: AppLocalizations.tr('Lucky Alphabets', language),
              child: _AlphabetRow(alphabets: lucky.luckyAlphabets),
            ),
          ),
        ],
      ),
    );
  }

  static const _emptyForecast = DailyLuckyForecast(
    luckyNumbers: [],
    luckyColors: [],
    luckyAlphabets: [],
  );

  DailyLuckyForecast _fallbackForecast(DailyHoroscope horoscope) {
    final base = horoscope.luckyNumber;
    return DailyLuckyForecast(
      luckyNumbers: [
        _singleDigit(base),
        _singleDigit(base + horoscope.sign.startDay),
        _singleDigit(base + horoscope.sign.endDay),
      ],
      luckyColors: [
        LuckyColorForecast(
          label: horoscope.luckyColor,
          hex: horoscope.luckyColorHex,
        ),
        LuckyColorForecast(
          label: horoscope.sign.rulingPlanet,
          hex: _colorToHex(horoscope.sign.elementColor),
        ),
        const LuckyColorForecast(label: 'Gold', hex: '#F59E0B'),
      ],
      luckyAlphabets: [
        horoscope.sign.name[0].toUpperCase(),
        horoscope.mood[0].toUpperCase(),
        horoscope.sign.rulingPlanet[0].toUpperCase(),
      ],
    );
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

  String _colorToHex(Color color) {
    final value = color.toARGB32() & 0x00FFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static Color _parseColor(String hex) {
    final normalized = hex.replaceFirst('#', '');
    final value = int.tryParse('FF$normalized', radix: 16);
    return value == null ? AppColors.saffron : Color(value);
  }
}

class _NumberRow extends StatelessWidget {
  final List<int> numbers;

  const _NumberRow({required this.numbers});

  @override
  Widget build(BuildContext context) {
    if (numbers.isEmpty) return const _LoadingDots();

    return _ChipStrip(
      children: numbers.take(3).map((number) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF5B1793).withValues(alpha: .10),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x335B1793)),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: rashiOmInk,
                fontSize: 14,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ColorRow extends StatelessWidget {
  final List<LuckyColorForecast> colors;

  const _ColorRow({required this.colors});

  @override
  Widget build(BuildContext context) {
    if (colors.isEmpty) return const _LoadingDots();

    return _ChipStrip(
      children: colors.take(3).map((item) {
        final color = LuckySection._parseColor(item.hex);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Tooltip(
            message: item.label,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: rashiOmInk.withValues(alpha: .10)),
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: .25), blurRadius: 8),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AlphabetRow extends StatelessWidget {
  final List<String> alphabets;

  const _AlphabetRow({required this.alphabets});

  @override
  Widget build(BuildContext context) {
    if (alphabets.isEmpty) return const _LoadingDots();

    return _ChipStrip(
      children: alphabets.take(3).map((alphabet) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: .13),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold.withValues(alpha: .34)),
            ),
            child: Text(
              alphabet,
              style: const TextStyle(
                color: rashiOmInk,
                fontSize: 13,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  const _LoadingDots();

  @override
  Widget build(BuildContext context) {
    return _ChipStrip(
      children: List.generate(3, (index) {
        return Container(
          width: 24,
          height: 24,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: .10),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.gold.withValues(alpha: .20)),
          ),
        );
      }),
    );
  }
}

class _ChipStrip extends StatelessWidget {
  final List<Widget> children;

  const _ChipStrip({required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _LuckyCard extends StatelessWidget {
  final String label;
  final Widget child;

  const _LuckyCard({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x22D99A24)),
        boxShadow: [
          BoxShadow(
            color: rashiOmInk.withValues(alpha: .05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: rashiOmInk,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          child,
          const Spacer(),
        ],
      ),
    );
  }
}
