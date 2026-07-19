import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rashiom_design.dart';
import 'widgets/greeting_bar.dart';
import 'widgets/daily_horoscope_card.dart';
import 'widgets/rashiom_native_ad.dart';
import 'widgets/lucky_section.dart';
import 'widgets/festival_banner.dart';
import '../../panchang/providers/panchang_providers.dart';
import '../../profile/providers/profile_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: rashiOmCream,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF160035), Color(0xFF210047)],
                ),
              ),
              child: const Column(
                children: [
                  RashiOmTopBar(dark: true),
                  GreetingBar(),
                  SizedBox(height: 8),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: rashiOmCream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 16, bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const DailyHoroscopeCard(),
                      const SizedBox(height: AppDecorations.cardGap),
                      const LuckySection(),
                      const SizedBox(height: AppDecorations.cardGap),
                      _panchangPreview(context, ref),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: RashiOmNativeAd.square(),
                      ),
                      const SizedBox(height: AppDecorations.cardGap),
                      const FestivalBanner(),
                      const SizedBox(height: AppDecorations.cardGap + 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panchangPreview(BuildContext context, WidgetRef ref) {
    final panchangAsync = ref.watch(todaysPanchangProvider);
    final panchang = panchangAsync.valueOrNull;
    final language = ref.watch(profileProvider).language;
    if (panchang == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 108,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.glassBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
          ),
          child: panchangAsync.hasError
              ? Text(
                  AppLocalizations.tr(
                    'Panchang data is not available right now',
                    language,
                  ),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption(color: AppColors.onSurface),
                )
              : const CircularProgressIndicator(color: AppColors.gold),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.tr('Today\'s Panchang', language),
                  style: const TextStyle(
                    color: AppColors.onBackground,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/panchang'),
                child: Text(AppLocalizations.tr('View All', language)),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => context.go('/panchang'),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.purpleMid.withValues(alpha: 0.86),
                    AppColors.saffron.withValues(alpha: 0.22),
                    AppColors.glassBackground,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.34),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.saffron.withValues(alpha: 0.12),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [AppColors.champagne, AppColors.gold],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.gold.withValues(alpha: 0.24),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.temple_hindu_rounded,
                              color: Color(0xFF16082E),
                              size: 29,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.tr(
                                    'Panchang Snapshot',
                                    language,
                                  ),
                                  style: const TextStyle(
                                    color: AppColors.onBackground,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${AppLocalizations.tr(panchang.paksha, language)} • ${AppLocalizations.tr(panchang.lunarMonth, language)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.champagne.withValues(
                                      alpha: 0.84,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.gold,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _PanchangLine(
                        items: [
                          _PanchangItem(
                            icon: Icons.brightness_6_rounded,
                            label: AppLocalizations.tr('Tithi', language),
                            value: AppLocalizations.tr(
                              panchang.tithi,
                              language,
                            ),
                            color: AppColors.gold,
                          ),
                          _PanchangItem(
                            icon: Icons.auto_awesome_rounded,
                            label: AppLocalizations.tr('Nakshatra', language),
                            value: AppLocalizations.tr(
                              panchang.nakshatra,
                              language,
                            ),
                            color: AppColors.primary,
                          ),
                          _PanchangItem(
                            icon: Icons.spa_rounded,
                            label: AppLocalizations.tr('Yoga', language),
                            value: AppLocalizations.tr(panchang.yoga, language),
                            color: AppColors.success,
                          ),
                          _PanchangItem(
                            icon: Icons.warning_amber_rounded,
                            label: AppLocalizations.tr('Rahu Kaal', language),
                            value:
                                '${panchang.rahuKaal} - ${panchang.rahuKaalEnd}',
                            color: AppColors.saffron,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PanchangItem {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _PanchangItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}

class _PanchangLine extends StatelessWidget {
  final List<_PanchangItem> items;

  const _PanchangLine({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < items.length; index++)
          _PanchangLineRow(
            item: items[index],
            isLast: index == items.length - 1,
          ),
      ],
    );
  }
}

class _PanchangLineRow extends StatelessWidget {
  final _PanchangItem item;
  final bool isLast;

  const _PanchangLineRow({required this.item, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.color.withValues(alpha: 0.17),
                  border: Border.all(color: item.color.withValues(alpha: 0.36)),
                ),
                child: Icon(item.icon, color: item.color, size: 18),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    color: AppColors.gold.withValues(alpha: 0.22),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: item.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.onBackground,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: isLast ? 0 : 13),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
