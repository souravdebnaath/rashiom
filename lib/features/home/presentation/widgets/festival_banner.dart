import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_art.dart';
import '../../../calendar/providers/calendar_providers.dart';
import '../../../profile/providers/profile_providers.dart';

class FestivalBanner extends ConsumerWidget {
  const FestivalBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingFestivalProvider).valueOrNull;
    final language = ref.watch(profileProvider).language;
    if (upcoming == null) return const SizedBox.shrink();
    final formattedDate = MaterialLocalizations.of(
      context,
    ).formatMediumDate(upcoming.date);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => context.go('/calendar'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.surfaceLight.withValues(alpha: 0.94),
                AppColors.purpleMid.withValues(alpha: 0.78),
                AppColors.saffron.withValues(alpha: 0.22),
                AppColors.glassBackground,
              ],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.34)),
            boxShadow: [
              BoxShadow(
                color: AppColors.saffron.withValues(alpha: 0.15),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -28,
                child: Opacity(
                  opacity: 0.14,
                  child: SizedBox(
                    width: 170,
                    child: TempleSilhouette(height: 98),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.champagne,
                          AppColors.saffron,
                          AppColors.purpleGlow,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.25),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: FestivalGlyph(
                      name: upcoming.name,
                      type: upcoming.type,
                      size: 64,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.tr('Upcoming Festival', language),
                          style: AppTextStyles.caption(color: AppColors.gold)
                              .copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.tr(upcoming.name, language),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.heading2(
                            color: AppColors.onBackground,
                          ).copyWith(fontSize: 22, height: 1.05),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              color: AppColors.onSurface,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              formattedDate,
                              style: AppTextStyles.bodySmall(
                                color: AppColors.onSurface,
                              ).copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          AppLocalizations.tr('Tap to open calendar', language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption(
                            color: AppColors.subtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.tr('Soon', language),
                      style: AppTextStyles.caption(
                        color: AppColors.success,
                      ).copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
