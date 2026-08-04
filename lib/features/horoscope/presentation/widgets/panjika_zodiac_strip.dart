import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/panjika_colors.dart';
import '../../../horoscope/data/models/zodiac_sign.dart';
import '../../../horoscope/providers/horoscope_providers.dart';
import '../../../profile/providers/profile_providers.dart';

class PanjikaZodiacStrip extends ConsumerWidget {
  const PanjikaZodiacStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signs = ref.watch(zodiacSignsProvider);
    final selected = ref.watch(selectedSignProvider);
    final language = ref.watch(profileProvider).language;

    return Container(
      color: PanjikaColors.purpleDeep,
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 14),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: signs.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final sign = signs[index];
              final active = sign.name == selected.name;
              return _PanjikaZodiacItem(
                sign: sign,
                active: active,
                language: language,
                onTap: () {
                  ref.read(selectedSignProvider.notifier).state = sign;
                  ref.invalidate(dailyLuckyForecastProvider);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PanjikaZodiacItem extends StatelessWidget {
  final ZodiacSign sign;
  final bool active;
  final String language;
  final VoidCallback onTap;

  const _PanjikaZodiacItem({
    required this.sign,
    required this.active,
    required this.language,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 62,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(color: Colors.transparent),
        child: Column(
          children: [
            Image.asset(
              sign.iconAsset,
              width: 32,
              height: 32,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 2),
            Text(
              AppLocalizations.zodiac(sign.name, language),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? PanjikaColors.activeOrange : Colors.white70,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              height: 2,
              width: active ? 28 : 0,
              decoration: BoxDecoration(
                color: PanjikaColors.activeOrange,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
