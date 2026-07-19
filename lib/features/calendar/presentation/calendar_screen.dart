import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_art.dart';
import '../../calendar/data/models/festival.dart';
import '../../calendar/providers/calendar_providers.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/providers/profile_providers.dart';

final _calendarTabProvider = StateProvider<int>((ref) => 0);
final _calendarMonthOffsetProvider = StateProvider<int>((ref) => 0);

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final festivals = ref.watch(festivalsProvider);
    final tab = ref.watch(_calendarTabProvider);
    final monthOffset = ref.watch(_calendarMonthOffsetProvider);
    final displayMonth = DateTime(
      DateTime.now().year,
      DateTime.now().month + monthOffset,
    );
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final upcoming =
        festivals.where((f) => !f.date.isBefore(todayDate)).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final past = festivals.where((f) => f.date.isBefore(todayDate)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            child: Column(
              children: [
                _Header(language: language),
                const SizedBox(height: 6),
                _PanchangIntro(language: language),
                const SizedBox(height: 12),
                _MonthCalendar(
                  date: displayMonth,
                  festivals: festivals,
                  language: language,
                  onPrevious: () {
                    ref.read(_calendarMonthOffsetProvider.notifier).state--;
                  },
                  onNext: () {
                    ref.read(_calendarMonthOffsetProvider.notifier).state++;
                  },
                  onFestivalTap: (festival) =>
                      showFestivalDetails(context, festival, language),
                ),
                const SizedBox(height: 12),
                const RashiOmNativeAd(height: 156),
                const SizedBox(height: 14),
                _Segmented(
                  language: language,
                  selected: tab,
                  onChanged: (value) =>
                      ref.read(_calendarTabProvider.notifier).state = value,
                ),
                const SizedBox(height: 12),
                _FestivalList(
                  festivals: tab == 0 ? upcoming : past,
                  language: language,
                ),
                const SizedBox(height: 10),
                const RashiOmNativeAd(height: 156),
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

class _PanchangIntro extends StatelessWidget {
  final String language;

  const _PanchangIntro({required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.gold, AppColors.saffron],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.18),
                  blurRadius: 16,
                ),
              ],
            ),
            child: const Icon(
              Icons.temple_hindu_rounded,
              color: AppColors.background,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.tr('Panchang', language),
                  style: AppTextStyles.bodySmall(
                    color: AppColors.onBackground,
                  ).copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.tr(
                    'Tithi, nakshatra, muhurat and festivals',
                    language,
                  ),
                  style: AppTextStyles.caption(color: AppColors.subtitle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  final String language;
  final int selected;
  final ValueChanged<int> onChanged;

  const _Segmented({
    required this.language,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['Upcoming', 'Past'];
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(19),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: i == selected
                        ? const LinearGradient(
                            colors: [AppColors.gold, AppColors.saffron],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Text(
                    AppLocalizations.tr(labels[i], language),
                    style: AppTextStyles.caption(
                      color: i == selected
                          ? AppColors.background
                          : AppColors.subtitle,
                    ).copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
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
    final festivalByDay = <int, Festival>{};
    for (final festival in festivals.where(
      (item) => item.date.year == date.year && item.date.month == date.month,
    )) {
      festivalByDay.putIfAbsent(festival.date.day, () => festival);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.38)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceLight.withValues(alpha: 0.94),
            AppColors.purpleMid.withValues(alpha: 0.58),
            AppColors.background.withValues(alpha: 0.98),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _MonthArrow(icon: Icons.chevron_left_rounded, onTap: onPrevious),
              Expanded(
                child: Text(
                  '${AppLocalizations.tr(_monthName(date.month), language)} - ${date.year}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.heading2(
                    color: AppColors.gold,
                  ).copyWith(fontSize: 21),
                ),
              ),
              _MonthArrow(icon: Icons.chevron_right_rounded, onTap: onNext),
            ],
          ),
          const SizedBox(height: 10),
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
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: day == 'Sun'
                          ? AppColors.rose
                          : AppColors.champagne.withValues(alpha: 0.92),
                      border: Border.all(
                        color: AppColors.background.withValues(alpha: 0.70),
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
              childAspectRatio: 0.92,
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
          color: Colors.black.withValues(alpha: 0.18),
          border: Border.all(color: Colors.black.withValues(alpha: 0.36)),
        ),
      );
    }
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isToday
              ? AppColors.gold.withValues(alpha: 0.20)
              : AppColors.background.withValues(alpha: 0.54),
          border: Border.all(color: Colors.black.withValues(alpha: 0.46)),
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
                    size: 19,
                  )
                else
                  const SizedBox(width: 19, height: 19),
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
                    width: 18,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(99),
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
    if (festivals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(
          AppLocalizations.tr('No festivals found', language),
          style: AppTextStyles.bodySmall(color: AppColors.subtitle),
        ),
      );
    }
    return Column(
      children: [
        for (var index = 0; index < festivals.length; index++) ...[
          _FestivalRow(
            festival: festivals[index],
            language: language,
            onTap: () =>
                showFestivalDetails(context, festivals[index], language),
          ),
          if ((index + 1).isEven)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: RashiOmNativeAd(height: 156),
            ),
        ],
      ],
    );
  }
}

class _FestivalRow extends StatelessWidget {
  final Festival festival;
  final String language;
  final VoidCallback onTap;

  const _FestivalRow({
    required this.festival,
    required this.language,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final left = festival.date
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: [
            FestivalGlyph(
              name: festival.name,
              type: festival.type,
              size: 64,
              framed: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.tr(festival.name, language),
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
                    ).formatMediumDate(festival.date),
                    style: AppTextStyles.caption(color: AppColors.gold),
                  ),
                ],
              ),
            ),
            Text(
              left > 0
                  ? '$left ${AppLocalizations.tr('Days Left', language)}'
                  : left == 0
                  ? AppLocalizations.tr('Today', language)
                  : AppLocalizations.tr('Past', language),
              style: AppTextStyles.caption(
                color: left >= 0 ? AppColors.success : AppColors.subtitle,
              ).copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

void showFestivalDetails(
  BuildContext context,
  Festival festival,
  String language,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.52),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: FestivalGlyph(
                name: festival.name,
                type: festival.type,
                size: 172,
                framed: true,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              AppLocalizations.tr(festival.name, language),
              style: AppTextStyles.heading2(color: AppColors.onBackground),
            ),
            const SizedBox(height: 6),
            Text(
              MaterialLocalizations.of(context).formatFullDate(festival.date),
              style: AppTextStyles.bodySmall(
                color: AppColors.gold,
              ).copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.tr(festival.description, language),
              style: AppTextStyles.bodySmall(
                color: AppColors.onSurface,
              ).copyWith(height: 1.45),
            ),
          ],
        ),
      ),
    ),
  );
}
