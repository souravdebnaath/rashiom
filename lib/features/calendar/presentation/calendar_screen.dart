import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/utils/bengali_format.dart';
import '../../../core/utils/bengali_solar_calendar.dart';
import '../../../core/utils/hindi_format.dart';
import '../../../core/utils/hindu_calendar_format.dart';
import '../../../core/widgets/app_art.dart';
import '../../../core/widgets/panjika_list_widgets.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../panjika/data/panjika_event_actions_service.dart';
import '../../panjika/data/models/panjika_event_item.dart';
import '../../calendar/data/mock/festival_data.dart';
import '../../calendar/data/models/festival.dart';
import '../../calendar/providers/calendar_providers.dart';
import '../../profile/providers/profile_providers.dart';

final calendarMonthOffsetProvider = StateProvider<int>((ref) => 0);

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  static const _notesPrefsKey = 'panjika_calendar_notes_v1';
  Map<String, String> _notes = const {};
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_notesPrefsKey) ?? const <String>[];
    final notes = <String, String>{};
    for (final entry in raw) {
      final splitAt = entry.indexOf('|');
      if (splitAt <= 0) continue;
      final key = entry.substring(0, splitAt);
      final value = entry.substring(splitAt + 1).trim();
      if (value.isNotEmpty) notes[key] = value;
    }
    if (mounted) setState(() => _notes = notes);
  }

  Future<void> _saveNote(DateTime date, String note) async {
    final key = _dateKey(date);
    final next = Map<String, String>.from(_notes);
    if (note.trim().isEmpty) {
      next.remove(key);
    } else {
      next[key] = note.trim();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _notesPrefsKey,
      next.entries.map((entry) => '${entry.key}|${entry.value}').toList(),
    );
    if (mounted) setState(() => _notes = next);
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final festivals = ref.watch(festivalsProvider).valueOrNull ?? festivalData;
    final monthOffset = ref.watch(calendarMonthOffsetProvider);
    final displayMonth = DateTime(
      DateTime.now().year,
      DateTime.now().month + monthOffset,
    );

    return Scaffold(
      backgroundColor: PanjikaColors.white,
      body: Stack(
        children: [
          Column(
            children: [
              _PanjikaCalendarAppBar(
                language: language,
                displayMonth: displayMonth,
                onPrevious: () =>
                    ref.read(calendarMonthOffsetProvider.notifier).state--,
                onNext: () =>
                    ref.read(calendarMonthOffsetProvider.notifier).state++,
              ),
              Expanded(
                child: _PanjikaMonthGrid(
                  date: displayMonth,
                  festivals: festivals,
                  language: language,
                  notes: _notes,
                  selectedDate: _selectedDate,
                  onFestivalTap: (festival) =>
                      showFestivalDetails(context, festival, language),
                  onDateTap: (date, festival) {
                    setState(() => _selectedDate = date);
                    _showDateNoteSheet(
                      context: context,
                      date: date,
                      festival: festival,
                      language: language,
                    );
                  },
                ),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 66 + MediaQuery.paddingOf(context).bottom,
            child: _FloatingCalendarActions(
              language: language,
              onChangeMonth: () => _showMonthPicker(context: context),
              onAddNote: () => _showDateNoteSheet(
                context: context,
                date: _selectedDate,
                festival: _festivalForDate(festivals, _selectedDate),
                language: language,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom,
            child: const _CalendarStickyBanner(),
          ),
        ],
      ),
    );
  }

  Future<void> _showDateNoteSheet({
    required BuildContext context,
    required DateTime date,
    required Festival? festival,
    required String language,
  }) async {
    final controller = TextEditingController(
      text: _notes[_dateKey(date)] ?? '',
    );
    final dateLabel = BengaliFormat.toBnDigits(
      MaterialLocalizations.of(context).formatFullDate(date),
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 14,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7C8),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .20),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.sticky_note_2_rounded,
                          color: PanjikaColors.purple,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            language == 'bn'
                                ? dateLabel
                                : MaterialLocalizations.of(
                                    context,
                                  ).formatFullDate(date),
                            style: const TextStyle(
                              color: PanjikaColors.purple,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    if (festival != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        AppLocalizations.tr(festival.name, language),
                        style: const TextStyle(
                          color: PanjikaColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      PanjikaActionPills(
                        language: language,
                        statusLabel: _festivalStatusLabel(festival, language),
                        onDateInfo: () {
                          Navigator.of(context).pop();
                          showFestivalDetails(context, festival, language);
                        },
                        onShare: () =>
                            _shareCalendarFestival(context, festival, language),
                        onReminder: () => _addCalendarFestivalReminder(
                          context,
                          festival,
                          language,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      minLines: 4,
                      maxLines: 7,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.tr(
                          'Write your note...',
                          language,
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: .62),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if ((_notes[_dateKey(date)] ?? '').isNotEmpty)
                          TextButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _saveNote(date, '');
                            },
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text(
                              AppLocalizations.tr('Delete', language),
                            ),
                          ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () {
                            final note = controller.text;
                            Navigator.of(context).pop();
                            _saveNote(date, note);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: PanjikaColors.purple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          icon: const Icon(Icons.check_rounded),
                          label: Text(AppLocalizations.tr('Save', language)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    controller.dispose();
  }

  Future<void> _showMonthPicker({required BuildContext context}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null) return;
    final now = DateTime.now();
    final nextOffset =
        (picked.year - now.year) * 12 + (picked.month - now.month);
    ref.read(calendarMonthOffsetProvider.notifier).state = nextOffset;
    setState(() => _selectedDate = picked);
  }

  Festival? _festivalForDate(List<Festival> festivals, DateTime date) {
    for (final festival in festivals) {
      if (festival.date.year == date.year &&
          festival.date.month == date.month &&
          festival.date.day == date.day) {
        return festival;
      }
    }
    return null;
  }
}

class _PanjikaCalendarAppBar extends StatelessWidget {
  final String language;
  final DateTime displayMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _PanjikaCalendarAppBar({
    required this.language,
    required this.displayMonth,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final monthName = AppLocalizations.tr(
      _monthName(displayMonth.month),
      language,
    );
    final nextMonth = DateTime(displayMonth.year, displayMonth.month + 1);
    final subtitle =
        '${monthName.toUpperCase()} - ${AppLocalizations.tr(_monthName(nextMonth.month), language).toUpperCase()}';
    final lunarLine =
        HinduCalendarFormat.calendarHeaderLine(displayMonth, language);

    return Container(
      color: PanjikaColors.purple,
      padding: EdgeInsets.fromLTRB(2, top + 2, 4, 10),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onPrevious,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      lunarLine,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .82),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onNext,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ],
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

class _WeekdayStrip extends StatelessWidget {
  final String language;

  const _WeekdayStrip({required this.language});

  @override
  Widget build(BuildContext context) {
    final labels = language == 'bn'
        ? BengaliFormat.weekdayShortBn
        : const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Container(
      color: PanjikaColors.cream,
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: List.generate(7, (index) {
          final isSunday = index == 0;
          return Expanded(
            child: Text(
              labels[index],
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSunday ? PanjikaColors.sundayRed : PanjikaColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _CalendarSwipeGuide extends StatefulWidget {
  const _CalendarSwipeGuide();

  @override
  State<_CalendarSwipeGuide> createState() => _CalendarSwipeGuideState();
}

class _CalendarSwipeGuideState extends State<_CalendarSwipeGuide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _visible = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _hideTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 260),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final slide = Curves.easeInOut.transform(_controller.value);
          return Opacity(
            opacity: .76 + (.18 * (1 - slide)),
            child: Transform.translate(
              offset: Offset(-14 * slide, 0),
              child: child,
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .62),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: .58),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .12),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.keyboard_double_arrow_left_rounded,
                      size: 24,
                      color: PanjikaColors.purple,
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.swipe_left_rounded,
                      size: 24,
                      color: PanjikaColors.purple,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PanjikaMonthGrid extends StatelessWidget {
  final DateTime date;
  final List<Festival> festivals;
  final String language;
  final ValueChanged<Festival> onFestivalTap;
  final Map<String, String> notes;
  final DateTime selectedDate;
  final void Function(DateTime date, Festival? festival) onDateTap;

  const _PanjikaMonthGrid({
    required this.date,
    required this.festivals,
    required this.language,
    required this.onFestivalTap,
    required this.notes,
    required this.selectedDate,
    required this.onDateTap,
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final gridWidth = math.max(constraints.maxWidth, 430.0);
        return Stack(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: gridWidth,
                height: constraints.maxHeight,
                child: Column(
                  children: [
                    _WeekdayStrip(language: language),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(0, 0, 0, 160),
                        itemCount: totalCells,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              childAspectRatio: .52,
                            ),
                        itemBuilder: (context, index) {
                          final dayNumber = index - leading + 1;
                          final inMonth =
                              dayNumber >= 1 && dayNumber <= daysInMonth;
                          if (!inMonth) {
                            return _CalendarCell(
                              date: null,
                              language: language,
                              gregorianLabel: '',
                              bengaliDay: '',
                              hinduDateLabel: '',
                              festival: null,
                              isToday: false,
                              isSunday: false,
                              isPanIndiaHoliday: false,
                              faded: true,
                            );
                          }
                          final cellDate = DateTime(
                            date.year,
                            date.month,
                            dayNumber,
                          );
                          final now = DateTime.now();
                          final isToday =
                              cellDate.year == now.year &&
                              cellDate.month == now.month &&
                              cellDate.day == now.day;
                          final isSelected =
                              cellDate.year == selectedDate.year &&
                              cellDate.month == selectedDate.month &&
                              cellDate.day == selectedDate.day;
                          final festival = festivalByDay[dayNumber];
                          return _CalendarCell(
                            date: cellDate,
                            language: language,
                            gregorianLabel: BengaliFormat.formatGregorianShort(
                              cellDate,
                            ),
                            bengaliDay: language == 'bn'
                                ? BengaliFormat.toBnDigitsInt(dayNumber)
                                : language == 'hi'
                                ? HindiFormat.toHiDigitsInt(dayNumber)
                                : '$dayNumber',
                            hinduDateLabel: _calendarHinduDateLabel(
                              cellDate,
                              language,
                            ),
                            festival: festival,
                            note: notes[_dateKey(cellDate)],
                            isToday: isToday,
                            isSunday: cellDate.weekday == DateTime.sunday,
                            isPanIndiaHoliday:
                                festival?.isPanIndiaHoliday ?? false,
                            isSelected: isSelected,
                            onTap: () => onDateTap(cellDate, festival),
                            onFestivalTap: festival == null
                                ? null
                                : () => onFestivalTap(festival),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Align(
              alignment: Alignment(0, -0.08),
              child: IgnorePointer(child: _CalendarSwipeGuide()),
            ),
          ],
        );
      },
    );
  }
}

class _CalendarCell extends StatelessWidget {
  final DateTime? date;
  final String language;
  final String gregorianLabel;
  final String bengaliDay;
  final String hinduDateLabel;
  final Festival? festival;
  final String? note;
  final bool isToday;
  final bool isSunday;
  final bool isPanIndiaHoliday;
  final bool isSelected;
  final bool faded;
  final VoidCallback? onTap;
  final VoidCallback? onFestivalTap;

  const _CalendarCell({
    required this.date,
    required this.language,
    required this.gregorianLabel,
    required this.bengaliDay,
    required this.hinduDateLabel,
    required this.festival,
    this.note,
    required this.isToday,
    required this.isSunday,
    required this.isPanIndiaHoliday,
    this.isSelected = false,
    this.faded = false,
    this.onTap,
    this.onFestivalTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: isToday
              ? PanjikaColors.todayYellow
              : isSelected
              ? const Color(0xFFFFF5D6)
              : faded
              ? PanjikaColors.pageBg
              : PanjikaColors.white,
          border: Border.all(
            color: isToday || isSelected
                ? PanjikaColors.gold
                : const Color(0xFFE0E0E0),
            width: isSelected ? 1.2 : 0.8,
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            Positioned(
              left: 4,
              top: 4,
              right: 3,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  gregorianLabel,
                  style: TextStyle(
                    color: faded ? PanjikaColors.muted : PanjikaColors.muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            if (hinduDateLabel.isNotEmpty)
              Positioned(
                left: 4,
                top: 22,
                right: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    hinduDateLabel,
                    maxLines: 1,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      color: faded
                          ? PanjikaColors.muted
                          : PanjikaColors.purple.withValues(alpha: .82),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              top: 35,
              bottom: festival != null ? 22 : 12,
              child: Center(
                child: festival != null
                    ? GestureDetector(
                        onTap: onFestivalTap,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              bengaliDay,
                              style: TextStyle(
                                color: isPanIndiaHoliday || isSunday
                                    ? PanjikaColors.sundayRed
                                    : const Color(0xFF0A4E92),
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                height: .9,
                              ),
                            ),
                            const SizedBox(height: 2),
                            _CalendarEventVisual(
                              festival: festival!,
                              date: date,
                              size: _specialMoonEvent(festival!) ? 34 : 36,
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (date != null) ...[
                            MoonPhaseGlyph(date: date!, size: 17, faded: faded),
                            const SizedBox(height: 2),
                          ],
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              bengaliDay,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: faded
                                    ? PanjikaColors.muted.withValues(alpha: .44)
                                    : isSunday || isPanIndiaHoliday
                                    ? PanjikaColors.sundayRed
                                    : const Color(0xFF0A4E92),
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                height: .9,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (festival != null)
              Positioned(
                left: 3,
                right: 3,
                bottom: 2,
                height: 22,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 62,
                    child: Text(
                      festival!.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: PanjikaColors.muted,
                        height: 1.02,
                      ),
                    ),
                  ),
                ),
              ),
            if ((note ?? '').isNotEmpty)
              Positioned(
                right: 4,
                bottom: 4,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: PanjikaColors.activeOrange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CalendarEventVisual extends StatelessWidget {
  final Festival festival;
  final DateTime? date;
  final double size;

  const _CalendarEventVisual({
    required this.festival,
    required this.date,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    if (festival.type == FestivalType.purnima ||
        festival.type == FestivalType.amavasya ||
        festival.type == FestivalType.eclipse) {
      return MoonPhaseGlyph(
        date: date ?? festival.date,
        size: size,
        mode: festival.type == FestivalType.purnima
            ? MoonGlyphMode.full
            : festival.type == FestivalType.amavasya
            ? MoonGlyphMode.newMoon
            : MoonGlyphMode.eclipse,
      );
    }

    return _CalendarNetworkFestivalGlyph(festival: festival, size: size);
  }
}

bool _specialMoonEvent(Festival festival) {
  return festival.type == FestivalType.purnima ||
      festival.type == FestivalType.amavasya ||
      festival.type == FestivalType.eclipse;
}

class _CalendarNetworkFestivalGlyph extends StatelessWidget {
  final Festival festival;
  final double size;

  const _CalendarNetworkFestivalGlyph({
    required this.festival,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = FestivalImageUrls.urlFor(festival.name);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: imageUrl.isEmpty
          ? _assetFallback()
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _assetFallback(),
            ),
    );
  }

  Widget _assetFallback() {
    return Image.asset(
      _fallbackAssetForFestival(festival),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => FestivalGlyph(
        name: festival.name,
        type: festival.type,
        size: size,
        useNetworkImage: false,
      ),
    );
  }
}

String _fallbackAssetForFestival(Festival festival) {
  final lower = festival.name.toLowerCase();
  if (festival.type == FestivalType.holiday ||
      lower.contains('holiday') ||
      lower.contains('jayanti') ||
      lower.contains('day')) {
    return 'assets/vacation.jpg';
  }
  if (festival.type == FestivalType.ekadashi || lower.contains('ekadashi')) {
    return 'assets/akadoshi.jpg';
  }
  if (festival.type == FestivalType.auspicious ||
      lower.contains('shubho') ||
      lower.contains('muhurat')) {
    return 'assets/puja.jpg';
  }
  return 'assets/puja.jpg';
}

enum MoonGlyphMode { phase, full, newMoon, eclipse }

class MoonPhaseGlyph extends StatelessWidget {
  final DateTime date;
  final double size;
  final bool faded;
  final MoonGlyphMode mode;

  const MoonPhaseGlyph({
    super.key,
    required this.date,
    required this.size,
    this.faded = false,
    this.mode = MoonGlyphMode.phase,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MoonPhasePainter(
        phase: _moonPhase(date, mode),
        faded: faded,
        eclipse: mode == MoonGlyphMode.eclipse,
      ),
    );
  }
}

class _MoonPhasePainter extends CustomPainter {
  final double phase;
  final bool faded;
  final bool eclipse;

  const _MoonPhasePainter({
    required this.phase,
    required this.faded,
    required this.eclipse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = Path()..addOval(rect);
    canvas.save();
    canvas.clipPath(circle);

    final shadow = faded ? const Color(0xFFBFC0C2) : const Color(0xFF17171A);
    final light = faded ? const Color(0xFFE1E1D9) : const Color(0xFFEFEFE4);
    canvas.drawOval(rect, Paint()..color = shadow);

    if (eclipse) {
      canvas.drawOval(
        rect.deflate(size.width * .08),
        Paint()..color = const Color(0xFF20131F),
      );
      canvas.drawCircle(
        Offset(size.width * .62, size.height * .38),
        size.width * .3,
        Paint()..color = const Color(0xFFD7C2A3).withValues(alpha: .62),
      );
    } else if (phase <= .04 || phase >= .96) {
      canvas.drawOval(rect, Paint()..color = shadow);
    } else if ((phase - .5).abs() <= .04) {
      canvas.drawOval(rect, Paint()..color = light);
    } else {
      final waxing = phase < .5;
      final illumination = waxing ? phase * 2 : (1 - phase) * 2;
      final lightStart = waxing ? 1 - illumination : 0.0;
      final lightEnd = waxing ? 1.0 : illumination;
      final colors = waxing
          ? [shadow, shadow, light, light]
          : [light, light, shadow, shadow];
      final gradient = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: colors,
        stops: [0, lightStart.clamp(0.0, .98), lightEnd.clamp(.02, 1.0), 1],
      );
      canvas.drawOval(rect, Paint()..shader = gradient.createShader(rect));
    }

    final craterPaint = Paint()
      ..color = Colors.white.withValues(alpha: faded ? .12 : .20);
    for (final spot in const [
      Offset(.32, .32),
      Offset(.56, .46),
      Offset(.42, .66),
      Offset(.68, .28),
    ]) {
      canvas.drawCircle(
        Offset(size.width * spot.dx, size.height * spot.dy),
        size.width * .045,
        craterPaint,
      );
    }

    canvas.restore();
    canvas.drawOval(
      rect.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: faded ? .08 : .16),
    );
  }

  @override
  bool shouldRepaint(covariant _MoonPhasePainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.faded != faded ||
        oldDelegate.eclipse != eclipse;
  }
}

double _moonPhase(DateTime date, MoonGlyphMode mode) {
  if (mode == MoonGlyphMode.full) return .5;
  if (mode == MoonGlyphMode.newMoon) return 0;
  if (mode == MoonGlyphMode.eclipse) return .5;
  final day = DateTime.utc(date.year, date.month, date.day);
  const synodicMonth = 29.530588853;
  final knownNewMoon = DateTime.utc(2000, 1, 6, 18, 14);
  final days = day.difference(knownNewMoon).inHours / 24.0;
  final phase = (days % synodicMonth) / synodicMonth;
  return phase < 0 ? phase + 1 : phase;
}

String _dateKey(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String _calendarHinduDateLabel(DateTime date, String language) {
  if (language == 'bn') {
    final day = BengaliSolarCalendar.solarDayFromGregorian(date);
    final month = BengaliSolarCalendar.monthKeyFromGregorian(date);
    return '${BengaliFormat.toBnDigitsInt(day)} ${AppLocalizations.tr(month, language)}';
  }

  final hinduDay = ((date.day - 1) % 30) + 1;
  final compactMonth = AppLocalizations.tr('Tithi', language);
  if (language == 'hi') {
    return '${HindiFormat.toHiDigitsInt(hinduDay)} $compactMonth';
  }
  return '$hinduDay $compactMonth';
}

class _FloatingCalendarActions extends StatelessWidget {
  final String language;
  final VoidCallback onAddNote;
  final VoidCallback onChangeMonth;

  const _FloatingCalendarActions({
    required this.language,
    required this.onAddNote,
    required this.onChangeMonth,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
            decoration: BoxDecoration(
              color: PanjikaColors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionChip(
                  icon: Icons.event_available_rounded,
                  label: AppLocalizations.tr('Auspicious dates', language),
                  onTap: () => context.push('/shubho-dates'),
                ),
                _ActionChip(
                  icon: Icons.note_alt_outlined,
                  label: AppLocalizations.tr('Notepad', language),
                  onTap: onAddNote,
                ),
                _ActionChip(
                  icon: Icons.calendar_month_rounded,
                  label: AppLocalizations.tr('Calendar Change', language),
                  onTap: onChangeMonth,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: PanjikaColors.white,
          elevation: 4,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: () => _showCalendarMoreMenu(context, language),
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: PanjikaColors.purple,
            ),
          ),
        ),
      ],
    );
  }
}

void _showCalendarMoreMenu(BuildContext context, String language) {
  final rootContext = context;
  final items = [
    (Icons.home_rounded, AppLocalizations.tr('Home', language), '/'),
    (
      Icons.auto_awesome_rounded,
      AppLocalizations.tr('Rashifal', language),
      '/horoscope',
    ),
    (Icons.cloud_rounded, AppLocalizations.tr('Weather', language), '/weather'),
    (
      Icons.temple_hindu_rounded,
      AppLocalizations.tr('Puja', language),
      '/puja',
    ),
    (
      Icons.favorite_rounded,
      AppLocalizations.tr('Love Match', language),
      '/matchmaking',
    ),
    (Icons.person_rounded, AppLocalizations.tr('Kundli', language), '/kundli'),
  ];
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
        child: SafeArea(
          top: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .18),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.2,
                children: [
                  for (final item in items)
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        rootContext.push(item.$3);
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: PanjikaColors.pageBg,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(item.$1, color: PanjikaColors.purple),
                            const SizedBox(height: 6),
                            Text(
                              item.$2,
                              maxLines: 2,
                              overflow: TextOverflow.visible,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: PanjikaColors.ink,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _CalendarStickyBanner extends StatelessWidget {
  const _CalendarStickyBanner();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF1F1F4),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: RashiOmAdaptiveBannerAd(
          placement: 'calendar_sticky_bottom',
          backgroundColor: Color(0xFFF1F1F4),
          useStandardBanner: true,
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionChip({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 78,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: PanjikaColors.purple, size: 20),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.clip,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w800,
                color: PanjikaColors.ink,
                height: 1.05,
              ),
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
  showPanjikaEventDetailSheet(
    context: context,
    language: language,
    item: _festivalEventItem(festival, language),
    hero: _CalendarEventHero(festival: festival),
  );
}

class _CalendarEventHero extends StatelessWidget {
  final Festival festival;

  const _CalendarEventHero({required this.festival});

  @override
  Widget build(BuildContext context) {
    if (festival.type == FestivalType.purnima ||
        festival.type == FestivalType.amavasya ||
        festival.type == FestivalType.eclipse) {
      return Container(
        width: 84,
        height: 84,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: PanjikaColors.pageBg,
          boxShadow: [
            BoxShadow(
              color: PanjikaColors.purple.withValues(alpha: .16),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: MoonPhaseGlyph(
          date: festival.date,
          size: 64,
          mode: festival.type == FestivalType.purnima
              ? MoonGlyphMode.full
              : festival.type == FestivalType.amavasya
              ? MoonGlyphMode.newMoon
              : MoonGlyphMode.eclipse,
        ),
      );
    }

    return _CalendarNetworkFestivalGlyph(festival: festival, size: 84);
  }
}

PanjikaEventItem _festivalEventItem(Festival festival, String language) {
  return PanjikaEventItem(
    id: festival.name,
    title: AppLocalizations.tr(festival.name, language),
    date: festival.date,
    description: AppLocalizations.tr(festival.description, language),
  );
}

String _festivalStatusLabel(Festival festival, String language) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(
    festival.date.year,
    festival.date.month,
    festival.date.day,
  );
  final days = date.difference(today).inDays;
  if (days < 0) return AppLocalizations.tr('Passed', language);
  if (days == 0) return AppLocalizations.tr('Today', language);
  if (days == 1) return AppLocalizations.tr('Tomorrow', language);
  final formattedDays = language == 'bn'
      ? BengaliFormat.toBnDigitsInt(days)
      : '$days';
  return AppLocalizations.tr(
    'In days',
    language,
  ).replaceAll('{days}', formattedDays);
}

Future<void> _shareCalendarFestival(
  BuildContext context,
  Festival festival,
  String language,
) async {
  final box = context.findRenderObject() as RenderBox?;
  await PanjikaEventActionsService.shareEvent(
    item: _festivalEventItem(festival, language),
    language: language,
    sharePositionOrigin: box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size,
  );
}

Future<void> _addCalendarFestivalReminder(
  BuildContext context,
  Festival festival,
  String language,
) async {
  final ok = await PanjikaEventActionsService.addReminder(
    item: _festivalEventItem(festival, language),
    language: language,
  );
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        ok
            ? AppLocalizations.tr('Reminder opened', language)
            : AppLocalizations.tr('Could not open calendar app', language),
      ),
    ),
  );
}
