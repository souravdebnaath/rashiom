import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/app_localizations.dart';
import '../../../../../core/theme/panjika_colors.dart';
import '../../../../../core/theme/panjika_fonts.dart';
import '../../../../../core/theme/panjika_language_metrics.dart';
import '../../../../../core/utils/hindu_calendar_format.dart';
import '../../../../calendar/data/mock/festival_data.dart';
import '../../../../calendar/data/models/festival.dart';
import '../../../../calendar/providers/calendar_providers.dart';
import '../../../../panchang/data/models/panchang.dart';
import '../../../../panchang/providers/panchang_providers.dart';
import '../../../../profile/providers/profile_providers.dart';

class PanjikaHomeHeader extends ConsumerStatefulWidget {
  final VoidCallback? onMenuTap;

  const PanjikaHomeHeader({super.key, this.onMenuTap});

  @override
  ConsumerState<PanjikaHomeHeader> createState() => _PanjikaHomeHeaderState();
}

class _PanjikaHomeHeaderState extends ConsumerState<PanjikaHomeHeader> {
  Timer? _sunTimer;
  bool _showSunrise = true;

  @override
  void initState() {
    super.initState();
    _sunTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) setState(() => _showSunrise = !_showSunrise);
    });
  }

  @override
  void dispose() {
    _sunTimer?.cancel();
    super.dispose();
  }

  TextStyle _headerFont(
    String language, {
    required double size,
    required FontWeight weight,
  }) {
    return PanjikaFonts.forLanguage(language, size: size, weight: weight);
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final panchangAsync = ref.watch(todaysPanchangProvider);
    final panchang = panchangAsync.valueOrNull;
    final festivals = ref.watch(festivalsProvider).valueOrNull ?? festivalData;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayFestival = festivals.where((Festival f) {
      return f.date.year == today.year &&
          f.date.month == today.month &&
          f.date.day == today.day;
    }).toList();

    final weekdayLine = panchang != null
        ? HinduCalendarFormat.gregorianLine(
            now,
            language,
            weekday: panchang.weekday,
          )
        : null;

    final festivalLine = todayFestival.isNotEmpty
        ? AppLocalizations.tr(todayFestival.first.name, language)
        : null;

    final panchangLine = panchang != null && todayFestival.isEmpty
        ? HinduCalendarFormat.panchangSummaryLine(panchang, language)
        : null;

    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: PanjikaColors.headerGradient),
      padding: EdgeInsets.fromLTRB(18, topInset + 14, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _HeaderIconButton(
                icon: Icons.menu_rounded,
                onTap: widget.onMenuTap ?? () => context.push('/home-menu'),
              ),
              const Spacer(),
              _HeaderImageButton(
                asset: 'assets/crown.png',
                onTap: widget.onMenuTap ?? () => context.push('/home-menu'),
              ),
              const SizedBox(width: 18),
              _HeaderImageButton(
                asset: 'assets/notificationhome.png',
                onTap: () => context.push('/notifications'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _PrimaryDateLine(
            panchang: panchang,
            language: language,
            loading: panchangAsync.isLoading,
            headerFont: _headerFont,
          ),
          const SizedBox(height: 14),
          if (weekdayLine != null)
            Text(
              weekdayLine,
              style: _headerFont(
                language,
                size: PanjikaLanguageMetrics.headerGregorian(language),
                weight: FontWeight.w500,
              ).copyWith(color: Colors.white.withValues(alpha: .92)),
            ),
          if (panchangLine != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  panchangLine,
                  maxLines: 1,
                  style: _headerFont(
                    language,
                    size: PanjikaLanguageMetrics.headerPanchang(language),
                    weight: FontWeight.w500,
                  ).copyWith(color: Colors.white.withValues(alpha: .82)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _SunTimesTicker(
            showSunrise: _showSunrise,
            panchang: panchang,
            language: language,
            loading: panchangAsync.isLoading && panchang == null,
            headerFont: _headerFont,
          ),
          if (festivalLine != null) ...[
            const SizedBox(height: 8),
            Text(
              festivalLine,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _headerFont(
                language,
                size: 13,
                weight: FontWeight.w500,
              ).copyWith(color: Colors.white.withValues(alpha: .82)),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrimaryDateLine extends StatelessWidget {
  final Panchang? panchang;
  final String language;
  final bool loading;
  final TextStyle Function(
    String language, {
    required double size,
    required FontWeight weight,
  })
  headerFont;

  const _PrimaryDateLine({
    required this.panchang,
    required this.language,
    required this.loading,
    required this.headerFont,
  });

  @override
  Widget build(BuildContext context) {
    if (loading && panchang == null) {
      return Text(
        '...',
        style: headerFont(
          language,
          size: PanjikaLanguageMetrics.headerPrimaryDate(language),
          weight: FontWeight.w700,
        ).copyWith(color: Colors.white),
      );
    }
    if (panchang == null) {
      return Text(
        '--',
        style: headerFont(
          language,
          size: PanjikaLanguageMetrics.headerPrimaryDate(language),
          weight: FontWeight.w700,
        ).copyWith(color: Colors.white),
      );
    }

    final calendarLabel = HinduCalendarFormat.primaryCalendarLabel(language);
    final dayMonth = HinduCalendarFormat.primaryDateDayMonth(
      panchang!,
      language,
    );
    final year = HinduCalendarFormat.primaryDateYear(panchang!, language);
    final base = headerFont(
      language,
      size: PanjikaLanguageMetrics.headerPrimaryDate(language),
      weight: FontWeight.w700,
    ).copyWith(color: Colors.white, letterSpacing: -0.2);
    final yearStyle = headerFont(
      language,
      size: PanjikaLanguageMetrics.headerPrimaryYear(language),
      weight: FontWeight.w600,
    ).copyWith(color: Colors.white.withValues(alpha: .85), letterSpacing: -0.1);
    final labelStyle = headerFont(
      language,
      size: PanjikaLanguageMetrics.headerCalendarLabel(language),
      weight: FontWeight.w600,
    ).copyWith(color: Colors.white.withValues(alpha: .78), letterSpacing: 0.2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .12)),
          ),
          child: Text(calendarLabel, style: labelStyle),
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: dayMonth, style: base),
              const TextSpan(text: ' '),
              TextSpan(text: year, style: yearStyle),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: .16)),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

class _SunTimesTicker extends StatelessWidget {
  final bool showSunrise;
  final Panchang? panchang;
  final String language;
  final bool loading;
  final TextStyle Function(
    String language, {
    required double size,
    required FontWeight weight,
  })
  headerFont;

  const _SunTimesTicker({
    required this.showSunrise,
    required this.panchang,
    required this.language,
    required this.loading,
    required this.headerFont,
  });

  @override
  Widget build(BuildContext context) {
    final line = loading
        ? AppLocalizations.tr('Loading Panchang...', language)
        : showSunrise
        ? HinduCalendarFormat.sunriseLine(panchang?.sunrise ?? '--', language)
        : HinduCalendarFormat.sunsetLine(panchang?.sunset ?? '--', language);

    final imageAsset = showSunrise ? 'assets/sunrise.png' : 'assets/sunset.png';

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Row(
        key: ValueKey(showSunrise),
        children: [
          Image.asset(imageAsset, width: 28, height: 28, fit: BoxFit.contain),
          const SizedBox(width: 8),
          Text(
            line,
            style: headerFont(
              language,
              size: PanjikaLanguageMetrics.headerSunTime(language),
              weight: FontWeight.w600,
            ).copyWith(color: PanjikaColors.gold),
          ),
        ],
      ),
    );
  }
}

class _HeaderImageButton extends StatelessWidget {
  static const _iconSize = 26.0;
  static const _tapSize = 32.0;

  final String asset;
  final VoidCallback onTap;

  const _HeaderImageButton({required this.asset, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: _tapSize,
        height: _tapSize,
        child: Center(
          child: SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: Image.asset(
              asset,
              width: _iconSize,
              height: _iconSize,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.image_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
