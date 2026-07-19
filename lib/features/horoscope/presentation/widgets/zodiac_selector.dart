import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_art.dart';
import '../../../horoscope/data/models/zodiac_sign.dart';
import '../../../horoscope/providers/horoscope_providers.dart';
import '../../../profile/providers/profile_providers.dart';

class ZodiacSelector extends ConsumerWidget {
  final bool compact;

  const ZodiacSelector({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signs = ref.watch(zodiacSignsProvider);
    final selected = ref.watch(selectedSignProvider);
    final language = ref.watch(profileProvider).language;
    final selectedIndex = signs.indexWhere(
      (sign) => sign.name == selected.name,
    );
    final displaySigns = List.generate(signs.length, (index) {
      final offset = selectedIndex < 0 ? 0 : selectedIndex - 2;
      return signs[(offset + index + signs.length) % signs.length];
    });
    final itemWidth = compact ? 58.0 : 64.0;
    final itemHeight = compact ? 70.0 : 82.0;

    return SizedBox(
      height: itemHeight + 8,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: displaySigns.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final sign = displaySigns[index];
          final isSelected = sign.name == selected.name;
          return _ZodiacItem(
            sign: sign,
            isSelected: isSelected,
            width: itemWidth,
            height: itemHeight,
            compact: compact,
            language: language,
            onTap: () => ref.read(selectedSignProvider.notifier).state = sign,
          );
        },
      ),
    );
  }
}

class _ZodiacItem extends StatelessWidget {
  final ZodiacSign sign;
  final bool isSelected;
  final double width;
  final double height;
  final bool compact;
  final String language;
  final VoidCallback onTap;

  const _ZodiacItem({
    required this.sign,
    required this.isSelected,
    required this.width,
    required this.height,
    required this.compact,
    required this.language,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RashiIcon(
              symbol: sign.symbol,
              assetPath: sign.iconAsset,
              size: compact ? 42 : 50,
              filled: isSelected,
              foreground: isSelected ? AppColors.gold : AppColors.primary,
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.zodiac(sign.name, language),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  AppTextStyles.caption(
                    color: isSelected ? AppColors.primary : AppColors.subtitle,
                  ).copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
