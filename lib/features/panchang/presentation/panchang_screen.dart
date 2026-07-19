import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_art.dart';
import '../../calendar/data/models/festival.dart';
import '../../calendar/presentation/calendar_screen.dart';
import '../../calendar/providers/calendar_providers.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../panchang/providers/panchang_providers.dart';
import '../../profile/providers/profile_providers.dart';

final _panchangMonthOffsetProvider = StateProvider<int>((ref) => 0);

class PanchangScreen extends ConsumerWidget {
  const PanchangScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panchangAsync = ref.watch(todaysPanchangProvider);
    final panchang = panchangAsync.valueOrNull;
    final language = ref.watch(profileProvider).language;
    final festivals = ref.watch(festivalsProvider);
    final monthOffset = ref.watch(_panchangMonthOffsetProvider);
    if (panchang == null) {
      return Scaffold(
        body: CosmicBackground(
          child: SafeArea(
            child: Center(
              child: panchangAsync.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        AppLocalizations.tr(
                          'Panchang data is not available right now',
                          language,
                        ),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body(
                          color: AppColors.onBackground,
                        ),
                      ),
                    )
                  : const CircularProgressIndicator(color: AppColors.gold),
            ),
          ),
        ),
      );
    }
    final displayMonth = DateTime(
      panchang.date.year,
      panchang.date.month + monthOffset,
    );
    final monthFestivals =
        festivals
            .where(
              (festival) =>
                  festival.date.year == displayMonth.year &&
                  festival.date.month == displayMonth.month,
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final upcomingFestivals =
        festivals
            .where((festival) => !festival.date.isBefore(todayDate))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final festivalList = <Festival>[...monthFestivals];
    for (final festival in upcomingFestivals) {
      if (festivalList.length >= 7) break;
      final alreadyAdded = festivalList.any(
        (item) => item.name == festival.name && item.date == festival.date,
      );
      if (!alreadyAdded) festivalList.add(festival);
    }

    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            child: Column(
              children: [
                _Header(language: language),
                const SizedBox(height: 10),
                _MonthCalendar(
                  date: displayMonth,
                  festivals: monthFestivals,
                  language: language,
                  onPrevious: () {
                    ref.read(_panchangMonthOffsetProvider.notifier).state--;
                  },
                  onNext: () {
                    ref.read(_panchangMonthOffsetProvider.notifier).state++;
                  },
                  onFestivalTap: (festival) =>
                      showFestivalDetails(context, festival, language),
                ),
                const SizedBox(height: 14),
                const RashiOmNativeAd(height: 156),
                const SizedBox(height: 14),
                _FestivalList(festivals: festivalList, language: language),
                const SizedBox(height: 14),
                const RashiOmNativeAd(height: 156),
                const SizedBox(height: 14),
                _InfoGrid(panchang: panchang, language: language),
                const SizedBox(height: 14),
                const RashiOmNativeAd(height: 156),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _LargeTime(
                        title: AppLocalizations.tr('Rahu Kaal', language),
                        first: panchang.rahuKaal,
                        second: panchang.rahuKaalEnd,
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.rose,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _LargeTime(
                        title: AppLocalizations.tr('Abhijit Muhurat', language),
                        first: panchang.abhijitMuhurat,
                        second: panchang.abhijitMuhuratEnd,
                        icon: Icons.auto_awesome_rounded,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String language;

  const _Header({required this.language});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(
            Icons.chevron_left_rounded,
            color: AppColors.onBackground,
          ),
        ),
        Expanded(
          child: Text(
            AppLocalizations.tr('Panchang', language),
            textAlign: TextAlign.center,
            style: AppTextStyles.body(
              color: AppColors.onBackground,
            ).copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  final DateTime date;
  final List<Festival> festivals;
  final String language;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<Festival> onFestivalTap;

  const _MonthCalendar({
    required this.date,
    required this.festivals,
    required this.language,
    required this.onPrevious,
    required this.onNext,
    required this.onFestivalTap,
  });

  @override
  Widget build(BuildContext context) {
    final monthStart = DateTime(date.year, date.month);
    final daysInMonth = DateTime(date.year, date.month + 1, 0).day;
    final leading = monthStart.weekday % 7;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;
    final festivalByDay = {
      for (final festival in festivals) festival.date.day: festival,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.36)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceLight.withValues(alpha: 0.96),
            const Color(0xFF242313),
            AppColors.background.withValues(alpha: 0.96),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _MonthArrow(icon: Icons.chevron_left_rounded, onTap: onPrevious),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${AppLocalizations.tr(_monthName(date.month), language)} - ${date.year}',
                      style: AppTextStyles.heading2(
                        color: AppColors.gold,
                      ).copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
              _MonthArrow(icon: Icons.chevron_right_rounded, onTap: onNext),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final day in const [
                'Sun',
                'Mon',
                'Tue',
                'Wed',
                'Thu',
                'Fri',
                'Sat',
              ])
                Expanded(
                  child: Container(
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: day == 'Sun'
                          ? AppColors.rose
                          : AppColors.champagne.withValues(alpha: 0.92),
                      border: Border.all(
                        color: AppColors.background.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.tr(day, language),
                      style: AppTextStyles.caption(
                        color: day == 'Sun'
                            ? AppColors.onBackground
                            : AppColors.background,
                      ).copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
            ],
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.02,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - leading + 1;
              final inMonth = dayNumber >= 1 && dayNumber <= daysInMonth;
              final now = DateTime.now();
              final isToday =
                  inMonth &&
                  dayNumber == now.day &&
                  date.month == now.month &&
                  date.year == now.year;
              final festival = festivalByDay[dayNumber];
              return _CalendarCell(
                day: inMonth ? dayNumber : null,
                festival: festival,
                isToday: isToday,
                onTap: festival == null ? null : () => onFestivalTap(festival),
              );
            },
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[month];
  }
}

class _MonthArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MonthArrow({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.gold.withValues(alpha: 0.12),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.32)),
        ),
        child: Icon(icon, color: AppColors.gold, size: 24),
      ),
    );
  }
}

class _CalendarCell extends StatelessWidget {
  final int? day;
  final Festival? festival;
  final bool isToday;
  final VoidCallback? onTap;

  const _CalendarCell({
    required this.day,
    required this.festival,
    required this.isToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (day == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.20),
          border: Border.all(color: Colors.black.withValues(alpha: 0.42)),
        ),
      );
    }
    return InkWell(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.hardEdge,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isToday
              ? AppColors.gold.withValues(alpha: 0.20)
              : AppColors.background.withValues(alpha: 0.54),
          border: Border.all(color: Colors.black.withValues(alpha: 0.52)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (festival != null)
                  FestivalGlyph(
                    name: festival!.name,
                    type: festival!.type,
                    size: 18,
                  )
                else
                  const SizedBox(width: 18, height: 18),
                const Spacer(),
                Text(
                  '$day',
                  style: AppTextStyles.bodySmall(
                    color: AppColors.onBackground,
                  ).copyWith(fontWeight: FontWeight.w900, fontSize: 12),
                ),
              ],
            ),
            if (festival != null)
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 2,
                    width: 16,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(99),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.28),
                          blurRadius: 7,
                        ),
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
}

class _FestivalList extends StatelessWidget {
  final List<Festival> festivals;
  final String language;

  const _FestivalList({required this.festivals, required this.language});

  @override
  Widget build(BuildContext context) {
    if (festivals.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          color: AppColors.gold.withValues(alpha: 0.32),
          child: Center(
            child: Text(
              AppLocalizations.tr('Month Festivals', language),
              style: AppTextStyles.body(
                color: AppColors.onBackground,
              ).copyWith(fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (var index = 0; index < festivals.length; index++) ...[
          InkWell(
            onTap: () =>
                showFestivalDetails(context, festivals[index], language),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight.withValues(alpha: 0.84),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                children: [
                  FestivalGlyph(
                    name: festivals[index].name,
                    type: festivals[index].type,
                    size: 58,
                    framed: true,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.tr(festivals[index].name, language),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body(
                            color: AppColors.onBackground,
                          ).copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(festivals[index].date),
                          style: AppTextStyles.caption(
                            color: AppColors.gold,
                          ).copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if ((index + 1) % 3 == 0)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: RashiOmNativeAd(height: 92),
            ),
        ],
      ],
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final dynamic panchang;
  final String language;

  const _InfoGrid({required this.panchang, required this.language});

  @override
  Widget build(BuildContext context) {
    final till = AppLocalizations.tr('Till', language);
    final items = [
      (
        Icons.adjust_rounded,
        AppLocalizations.tr('Tithi', language),
        AppLocalizations.tr(panchang.tithi, language),
        '$till ${panchang.tithiEndTime}',
      ),
      (
        Icons.star_border_rounded,
        AppLocalizations.tr('Nakshatra', language),
        AppLocalizations.tr(panchang.nakshatra, language),
        '$till ${panchang.nakshatraEndTime}',
      ),
      (
        Icons.brightness_7_outlined,
        AppLocalizations.tr('Yoga', language),
        AppLocalizations.tr(panchang.yoga, language),
        '$till ${panchang.yogaEndTime}',
      ),
      (
        Icons.grain_rounded,
        AppLocalizations.tr('Karana', language),
        AppLocalizations.tr(panchang.karana, language),
        '$till ${panchang.karanaEndTime}',
      ),
      (
        Icons.wb_sunny_outlined,
        AppLocalizations.tr('Sunrise', language),
        panchang.sunrise,
        '',
      ),
      (
        Icons.wb_twilight_outlined,
        AppLocalizations.tr('Sunset', language),
        panchang.sunset,
        '',
      ),
      (
        Icons.self_improvement_rounded,
        AppLocalizations.tr('Moonrise', language),
        panchang.moonrise,
        '',
      ),
      (
        Icons.brightness_3_rounded,
        AppLocalizations.tr('Moon Sign', language),
        AppLocalizations.zodiac(panchang.moonSign, language),
        '',
      ),
      (
        Icons.wb_sunny_rounded,
        AppLocalizations.tr('Sun Sign', language),
        AppLocalizations.zodiac(panchang.sunSign, language),
        '',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.42,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          clipBehavior: Clip.hardEdge,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.surfaceLight.withValues(alpha: 0.88),
                AppColors.purpleMid.withValues(alpha: 0.52),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Icon(item.$1, color: AppColors.gold, size: 17),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption(
                        color: AppColors.gold,
                      ).copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                item.$3,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall(
                  color: AppColors.onBackground,
                ).copyWith(fontWeight: FontWeight.w900, fontSize: 13),
              ),
              if (item.$4.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  item.$4,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(color: AppColors.subtitle),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LargeTime extends StatelessWidget {
  final String title;
  final String first;
  final String second;
  final IconData icon;
  final Color color;

  const _LargeTime({
    required this.title,
    required this.first,
    required this.second,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 98,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall(
              color: AppColors.onBackground,
            ).copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '$first - $second',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(color: AppColors.onBackground),
          ),
        ],
      ),
    );
  }
}
