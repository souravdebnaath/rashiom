import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../../core/utils/bengali_format.dart';
import '../../../core/utils/hindu_calendar_format.dart';
import '../../features/home/presentation/widgets/rashiom_native_ad.dart';
import '../../features/panchang/data/models/panchang.dart';
import '../../features/panjika/data/panjika_event_actions_service.dart';
import '../../features/panjika/data/models/panjika_event_item.dart';

class PanjikaListScaffold extends StatelessWidget {
  final String title;
  final String language;
  final Panchang? todayPanchang;
  final Widget child;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const PanjikaListScaffold({
    super.key,
    required this.title,
    required this.language,
    required this.child,
    this.todayPanchang,
    this.onBack,
    this.actions,
  });

  String get _todaySubtitle {
    if (todayPanchang != null) {
      final dayMonth = HinduCalendarFormat.primaryDateDayMonth(
        todayPanchang!,
        language,
      );
      final year = HinduCalendarFormat.primaryDateYear(
        todayPanchang!,
        language,
      );
      return '${AppLocalizations.tr('Today', language)} : $dayMonth $year';
    }
    final ist = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    var label = DateFormat('d MMMM yyyy').format(ist);
    if (language == 'bn') label = BengaliFormat.toBnDigits(label);
    return '${AppLocalizations.tr('Today', language)} : $label';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: PanjikaColors.headerGradient,
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 8, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: onBack ?? () => _goBack(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 20,
                              weight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _todaySubtitle,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 12,
                              weight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: .82),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...?actions,
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: child),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.paddingOf(context).bottom,
                  child: const _PanjikaStickyBanner(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    context.go('/');
  }
}

class _PanjikaStickyBanner extends StatelessWidget {
  const _PanjikaStickyBanner();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF1F1F4),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: RashiOmAdaptiveBannerAd(
          placement: 'panjika_list_sticky_bottom',
          backgroundColor: Color(0xFFF1F1F4),
          useStandardBanner: true,
        ),
      ),
    );
  }
}

class PanjikaEventCard extends StatelessWidget {
  final PanjikaEventItem item;
  final String language;
  final VoidCallback? onTap;
  final VoidCallback? onShare;
  final VoidCallback? onReminder;
  final Widget? leading;

  const PanjikaEventCard({
    super.key,
    required this.item,
    required this.language,
    this.onTap,
    this.onShare,
    this.onReminder,
    this.leading,
  });

  String _statusLabel() {
    if (item.isPast) {
      return AppLocalizations.tr('Passed', language);
    }
    if (item.daysFromToday == 0) {
      return AppLocalizations.tr('Today', language);
    }
    if (item.daysFromToday == 1) {
      return AppLocalizations.tr('Tomorrow', language);
    }
    final days = language == 'bn'
        ? BengaliFormat.toBnDigitsInt(item.daysFromToday)
        : '${item.daysFromToday}';
    return AppLocalizations.tr('In days', language).replaceAll('{days}', days);
  }

  @override
  Widget build(BuildContext context) {
    final locale = language == 'bn' ? 'bn' : (language == 'hi' ? 'hi' : 'en');
    final gregorian = DateFormat('d MMMM yyyy, EEEE', locale).format(item.date);
    final dateLine = language == 'bn'
        ? BengaliFormat.toBnDigits(gregorian)
        : gregorian;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: .06),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.subtitle != null) ...[
                Text(
                  item.subtitle!,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 11,
                    weight: FontWeight.w600,
                    color: PanjikaColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 10)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 3,
                          overflow: TextOverflow.visible,
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 16,
                            weight: FontWeight.w800,
                            color: item.isPast
                                ? PanjikaColors.muted
                                : PanjikaColors.purple,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dateLine,
                          maxLines: 2,
                          overflow: TextOverflow.visible,
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 13,
                            weight: FontWeight.w500,
                            color: item.isPast
                                ? PanjikaColors.muted
                                : PanjikaColors.ink,
                          ),
                        ),
                        if (item.extraLine != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            item.extraLine!,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 12,
                              weight: FontWeight.w500,
                              color: PanjikaColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(label: _statusLabel(), language: language),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: PanjikaColors.purple.withValues(alpha: .5),
                  ),
                ],
              ),
              if (item.startLabel != null ||
                  item.endLabel != null ||
                  item.paranLabel != null) ...[
                const SizedBox(height: 10),
                if (item.startLabel != null)
                  _DetailLine(
                    label: AppLocalizations.tr('Start', language),
                    value: item.startLabel!,
                    language: language,
                  ),
                if (item.endLabel != null)
                  _DetailLine(
                    label: AppLocalizations.tr('End', language),
                    value: item.endLabel!,
                    language: language,
                  ),
                if (item.paranLabel != null)
                  _DetailLine(
                    label: AppLocalizations.tr('Paran', language),
                    value: item.paranLabel!,
                    language: language,
                  ),
              ],
              const SizedBox(height: 10),
              PanjikaActionPills(
                language: language,
                statusLabel: _statusLabel(),
                onShare: onShare,
                onReminder: onReminder,
                onDateInfo: onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  final String language;

  const _DetailLine({
    required this.label,
    required this.value,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: PanjikaFonts.forLanguage(
            language,
            size: 12,
            weight: FontWeight.w500,
            color: PanjikaColors.ink,
          ),
          children: [
            TextSpan(
              text: '$label: ',
              style: PanjikaFonts.forLanguage(
                language,
                size: 12,
                weight: FontWeight.w800,
                color: PanjikaColors.purple,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final String language;

  const _StatusChip({required this.label, required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: PanjikaColors.purple,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule_rounded, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: PanjikaFonts.forLanguage(
              language,
              size: 11,
              weight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class PanjikaActionPills extends StatelessWidget {
  final String language;
  final String statusLabel;
  final VoidCallback? onShare;
  final VoidCallback? onReminder;
  final VoidCallback? onDateInfo;

  const PanjikaActionPills({
    super.key,
    required this.language,
    required this.statusLabel,
    this.onShare,
    this.onReminder,
    this.onDateInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onDateInfo != null) ...[
          OutlinedButton.icon(
            onPressed: onDateInfo,
            style: OutlinedButton.styleFrom(
              foregroundColor: PanjikaColors.purple,
              side: const BorderSide(color: PanjikaColors.purple),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 14),
            label: Text(
              AppLocalizations.tr('Date info', language),
              style: PanjikaFonts.forLanguage(
                language,
                size: 11,
                weight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        ElevatedButton.icon(
          onPressed: onReminder,
          style: ElevatedButton.styleFrom(
            backgroundColor: PanjikaColors.purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            visualDensity: VisualDensity.compact,
          ),
          icon: const Icon(Icons.notifications_active_rounded, size: 14),
          label: Text(
            AppLocalizations.tr('Reminder', language),
            style: PanjikaFonts.forLanguage(
              language,
              size: 11,
              weight: FontWeight.w700,
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onShare,
          icon: Icon(
            Icons.share_rounded,
            color: PanjikaColors.purple.withValues(alpha: .75),
            size: 20,
          ),
        ),
      ],
    );
  }
}

class PanjikaRoundAssetImage extends StatelessWidget {
  final String asset;
  final double radius;
  final double zoom;

  const PanjikaRoundAssetImage({
    super.key,
    required this.asset,
    required this.radius,
    this.zoom = 1.14,
  });

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: PanjikaColors.pageBg,
        shape: BoxShape.circle,
      ),
      child: Transform.scale(
        scale: zoom,
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => ColoredBox(
            color: PanjikaColors.pageBg,
            child: Icon(
              Icons.image_not_supported_outlined,
              color: PanjikaColors.muted,
              size: radius * .72,
            ),
          ),
        ),
      ),
    );
  }
}

class PanjikaFeedAdSlot extends StatelessWidget {
  const PanjikaFeedAdSlot({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: .06),
        clipBehavior: Clip.antiAlias,
        child: const RashiOmNativeAd.panjikaList(
          adUnitId: RashiOmNativeAd.feedRecyclerNativeAdUnitId,
        ),
      ),
    );
  }
}

Future<void> showPanjikaEventDetailSheet({
  required BuildContext context,
  required PanjikaEventItem item,
  required String language,
  Widget? hero,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PanjikaColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final locale = language == 'bn' ? 'bn' : (language == 'hi' ? 'hi' : 'en');
      final dateLabel = DateFormat('d MMMM yyyy', locale).format(item.date);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 16),
              hero ??
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: PanjikaColors.pageBg,
                    child: Icon(
                      Icons.event_rounded,
                      color: PanjikaColors.purple.withValues(alpha: .7),
                      size: 36,
                    ),
                  ),
              const SizedBox(height: 14),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: PanjikaFonts.forLanguage(
                  language,
                  size: 20,
                  weight: FontWeight.w800,
                  color: PanjikaColors.purple,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                language == 'bn'
                    ? BengaliFormat.toBnDigits(dateLabel)
                    : dateLabel,
                style: PanjikaFonts.forLanguage(
                  language,
                  size: 14,
                  weight: FontWeight.w700,
                  color: PanjikaColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.description,
                textAlign: TextAlign.center,
                style: PanjikaFonts.forLanguage(
                  language,
                  size: 13,
                  weight: FontWeight.w500,
                  color: PanjikaColors.muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              PanjikaActionPills(
                language: language,
                statusLabel: item.isPast
                    ? AppLocalizations.tr('Passed', language)
                    : AppLocalizations.tr('Today', language),
                onShare: () => _sharePanjikaEvent(context, item, language),
                onReminder: () => _addPanjikaReminder(context, item, language),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PanjikaColors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: Text(
                    AppLocalizations.tr('Go back', language),
                    style: PanjikaFonts.forLanguage(
                      language,
                      size: 15,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class PanjikaListBody extends StatelessWidget {
  final List<PanjikaEventItem> items;
  final String language;
  final Widget? header;
  final Widget? footer;
  final int adInterval;

  const PanjikaListBody({
    super.key,
    required this.items,
    required this.language,
    this.header,
    this.footer,
    this.adInterval = 3,
  });

  @override
  Widget build(BuildContext context) {
    final adCount = adInterval > 0 ? items.length ~/ adInterval : 0;
    final footerCount = footer == null ? 0 : 1;
    final bodyCount = items.length + adCount;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
      itemCount: 1 + bodyCount + footerCount,
      itemBuilder: (context, index) {
        if (index == 0) {
          return header ?? const SizedBox.shrink();
        }
        final bodyIndex = index - 1;
        if (bodyIndex >= bodyCount) {
          return footer ?? const SizedBox.shrink();
        }
        if (adInterval > 0 && bodyIndex % (adInterval + 1) == adInterval) {
          return const PanjikaFeedAdSlot();
        }

        final adsBefore = adInterval > 0 ? bodyIndex ~/ (adInterval + 1) : 0;
        final itemIndex = bodyIndex - adsBefore;
        final item = items[itemIndex];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: PanjikaEventCard(
            item: item,
            language: language,
            onShare: () => _sharePanjikaEvent(context, item, language),
            onReminder: () => _addPanjikaReminder(context, item, language),
            onTap: () => showPanjikaEventDetailSheet(
              context: context,
              item: item,
              language: language,
            ),
          ),
        );
      },
    );
  }
}

Future<void> _sharePanjikaEvent(
  BuildContext context,
  PanjikaEventItem item,
  String language,
) async {
  final box = context.findRenderObject() as RenderBox?;
  await PanjikaEventActionsService.shareEvent(
    item: item,
    language: language,
    sharePositionOrigin: box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size,
  );
}

Future<void> _addPanjikaReminder(
  BuildContext context,
  PanjikaEventItem item,
  String language,
) async {
  final ok = await PanjikaEventActionsService.addReminder(
    item: item,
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

class PanjikaStaticData {
  PanjikaStaticData._();

  static Future<List<PanjikaEventItem>> loadEclipses(String language) async {
    final raw = await rootBundle.loadString('assets/data/eclipses_2026.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((entry) {
      final map = entry as Map<String, dynamic>;
      final date = DateTime.parse(map['date'] as String);
      final title = language == 'bn'
          ? (map['titleBn'] as String? ?? map['title'] as String)
          : map['title'] as String;
      final visibility = language == 'bn'
          ? (map['visibilityBn'] as String? ?? map['visibility'] as String)
          : map['visibility'] as String;
      return PanjikaEventItem(
        id: map['id'] as String,
        title: title,
        date: date,
        description: map['description'] as String? ?? '',
        extraLine: visibility,
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  static Future<Map<HolidayRegion, List<PanjikaEventItem>>> loadHolidays(
    String language,
  ) async {
    final raw = await rootBundle.loadString(
      'assets/data/government_holidays.json',
    );
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return {
      HolidayRegion.india: _holidayList(map['india'], language),
      HolidayRegion.westBengal: _holidayList(map['westBengal'], language),
      HolidayRegion.tripura: _holidayList(map['tripura'], language),
    };
  }

  static List<PanjikaEventItem> _holidayList(Object? source, String language) {
    final list = source as List<dynamic>? ?? [];
    return list.map((entry) {
      final map = entry as Map<String, dynamic>;
      final title = language == 'bn'
          ? (map['titleBn'] as String? ?? map['title'] as String)
          : map['title'] as String;
      final type = language == 'bn'
          ? (map['typeBn'] as String? ?? map['type'] as String)
          : map['type'] as String;
      return PanjikaEventItem(
        id: map['id'] as String,
        title: title,
        date: DateTime.parse(map['date'] as String),
        description: title,
        extraLine: type,
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  static final shubhoCeremonies = [
    ShubhoCeremonyItem(
      id: 'annaprashan',
      title: 'Annaprashan',
      description:
          'First rice feeding ceremony for infants. Auspicious dates depend on tithi, nakshatra, and weekday.',
      imageAsset: 'assets/puja.jpg',
    ),
    ShubhoCeremonyItem(
      id: 'mundan',
      title: 'Mundan',
      description:
          'First haircut ceremony for children. Choose dates with favorable tithi and nakshatra.',
      imageAsset: 'assets/puja.jpg',
    ),
    ShubhoCeremonyItem(
      id: 'vivah',
      title: 'Vivah',
      description:
          'Marriage muhurat selection based on lagna, tithi, and nakshatra compatibility.',
      imageAsset: 'assets/matchmaking.jpg',
    ),
    ShubhoCeremonyItem(
      id: 'griha_pravesh',
      title: 'Griha Pravesh',
      description:
          'House warming ceremony dates aligned with favorable muhurat windows.',
      imageAsset: 'assets/puja.jpg',
    ),
  ];
}
