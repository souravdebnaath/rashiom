import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/localization/app_localizations.dart';
import '../../../../../core/theme/panjika_colors.dart';
import '../../../../calendar/data/mock/festival_data.dart';
import '../../../../calendar/data/models/festival.dart';
import '../../../../calendar/providers/calendar_providers.dart';
import '../../../../horoscope/providers/horoscope_providers.dart';
import '../../../../profile/providers/profile_providers.dart';

class PanjikaFeaturedCard extends ConsumerWidget {
  const PanjikaFeaturedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final festivals = ref.watch(festivalsProvider).valueOrNull ?? festivalData;
    final horoscope = ref.watch(todaysHoroscopeProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final todayFestivals = festivals
        .where(
          (Festival f) =>
              f.date.year == today.year &&
              f.date.month == today.month &&
              f.date.day == today.day,
        )
        .toList();

    final headline = todayFestivals.isNotEmpty
        ? AppLocalizations.tr(todayFestivals.first.name, language)
        : AppLocalizations.tr('Today\'s Horoscope', language);

    final body = todayFestivals.isNotEmpty
        ? AppLocalizations.tr(todayFestivals.first.description, language)
        : horoscope.prediction;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
      child: Container(
        decoration: BoxDecoration(
          color: PanjikaColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                _featuredImage(todayFestivals),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: PanjikaColors.purple.withValues(alpha: .12),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.temple_hindu_rounded,
                    size: 48,
                    color: PanjikaColors.purple.withValues(alpha: .55),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headline,
                    style: const TextStyle(
                      color: PanjikaColors.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: PanjikaColors.muted,
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _featuredImage(List<Festival> festivals) {
    if (festivals.isEmpty) {
      return 'https://images.unsplash.com/photo-1604608672513-48c12a3a8f4e?auto=format&fit=crop&w=900&q=80';
    }
    return 'https://images.unsplash.com/photo-1564507592333-c60657eea423?auto=format&fit=crop&w=900&q=80';
  }
}

class PanjikaShortcutRow extends ConsumerWidget {
  const PanjikaShortcutRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final shortcuts = [
      (
        AppLocalizations.tr('Premium', language),
        Icons.workspace_premium_rounded,
      ),
      (AppLocalizations.tr('Remedies', language), Icons.spa_rounded),
      (AppLocalizations.tr('Kundli', language), Icons.donut_large_rounded),
      (
        AppLocalizations.tr('Notifications', language),
        Icons.notifications_rounded,
      ),
      (AppLocalizations.tr('Privacy', language), Icons.privacy_tip_outlined),
      (AppLocalizations.tr('Profile', language), Icons.person_rounded),
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: shortcuts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (label, icon) = shortcuts[index];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: PanjikaColors.cream,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: PanjikaColors.gold.withValues(alpha: .4),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 14, color: PanjikaColors.purple),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    color: PanjikaColors.ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
