import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rashiom_design.dart';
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
      return CreamScaffold(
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
                    style: AppTextStyles.body(color: rashiOmInk),
                  ),
                )
              : const CircularProgressIndicator(color: AppColors.gold),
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

    return CreamScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        child: Column(
          children: [
            RashiOmTopBar(
              onBack: () => Navigator.maybePop(context),
              onShare: () {},
            ),
            const SizedBox(height: 8),
            OrnateTitle(
              title: AppLocalizations.tr('Panchang', language),
              icon: Icons.calendar_month_rounded,
            ),
            const SizedBox(height: 18),
            _PanchangDateHero(panchang: panchang, language: language),
            const SizedBox(height: 14),
            _PanchangRows(panchang: panchang, language: language),
            const SizedBox(height: 14),
            _MuhuratBanner(panchang: panchang, language: language),
            const SizedBox(height: 14),
            const RashiOmNativeAd(height: 156),
            const SizedBox(height: 14),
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
            _FestivalList(festivals: festivalList, language: language),
          ],
        ),
      ),
    );
  }
}

class _PanchangDateHero extends StatelessWidget {
  final dynamic panchang;
  final String language;

  const _PanchangDateHero({required this.panchang, required this.language});

  @override
  Widget build(BuildContext context) {
    return CreamCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatFullDate(panchang.date),
                  style: const TextStyle(
                    color: rashiOmInk,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${AppLocalizations.tr(panchang.paksha, language)}, ${AppLocalizations.tr(panchang.lunarMonth, language)}',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.dark_mode_rounded,
            color: Color(0xFF37425D),
            size: 86,
          ),
        ],
      ),
    );
  }
}

class _PanchangRows extends StatelessWidget {
  final dynamic panchang;
  final String language;

  const _PanchangRows({required this.panchang, required this.language});

  @override
  Widget build(BuildContext context) {
    final rows = [
      (Icons.adjust_rounded, 'Tithi', panchang.tithi, panchang.tithiEndTime),
      (
        Icons.auto_awesome_rounded,
        'Nakshatra',
        panchang.nakshatra,
        panchang.nakshatraEndTime,
      ),
      (Icons.spa_rounded, 'Yoga', panchang.yoga, panchang.yogaEndTime),
      (Icons.grain_rounded, 'Karana', panchang.karana, panchang.karanaEndTime),
      (Icons.wb_sunny_rounded, 'Sunrise', panchang.sunrise, ''),
      (Icons.wb_twilight_rounded, 'Sunset', panchang.sunset, ''),
      (
        Icons.warning_amber_rounded,
        'Rahu Kaal',
        '${panchang.rahuKaal} - ${panchang.rahuKaalEnd}',
        '',
      ),
      (
        Icons.auto_awesome,
        'Abhijit Muhurat',
        '${panchang.abhijitMuhurat} - ${panchang.abhijitMuhuratEnd}',
        '',
      ),
    ];
    return CreamCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  Icon(
                    rows[i].$1,
                    color: i < 4 ? rashiOmInk : rashiOmGold,
                    size: 27,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      AppLocalizations.tr(rows[i].$2, language),
                      style: const TextStyle(
                        color: rashiOmInk,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      rows[i].$4.toString().isEmpty
                          ? AppLocalizations.tr(rows[i].$3.toString(), language)
                          : '${AppLocalizations.tr(rows[i].$3.toString(), language)} (${AppLocalizations.tr('Till', language)} ${rows[i].$4})',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (i != rows.length - 1)
              const Divider(height: 1, color: rashiOmLine),
          ],
        ],
      ),
    );
  }
}

class _MuhuratBanner extends StatelessWidget {
  final dynamic panchang;
  final String language;

  const _MuhuratBanner({required this.panchang, required this.language});

  @override
  Widget build(BuildContext context) {
    return DarkAstroPanel(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Icon(
            Icons.temple_hindu_rounded,
            color: AppColors.gold,
            size: 76,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  AppLocalizations.tr('Today Auspicious Time', language),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heading3(color: AppColors.gold),
                ),
                const SizedBox(height: 8),
                Text(
                  '${panchang.abhijitMuhurat} - ${panchang.abhijitMuhuratEnd}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.tr(
                    'This time is considered good for important work.',
                    language,
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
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
                  const _FestivalMark(size: 18)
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
                  const _FestivalMark(size: 58, framed: true),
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

class _FestivalMark extends StatelessWidget {
  final double size;
  final bool framed;

  const _FestivalMark({required this.size, this.framed = false});

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      Icons.auto_awesome_rounded,
      color: rashiOmGold,
      size: framed ? size * 0.52 : size,
    );
    if (!framed) return icon;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: rashiOmGold.withValues(alpha: 0.12),
        border: Border.all(color: rashiOmGold.withValues(alpha: 0.28)),
      ),
      child: icon,
    );
  }
}
