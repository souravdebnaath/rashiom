import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../../core/widgets/rashiom_design.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/data/models/user_profile.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/kundli_chart_share_service.dart';
import '../data/models/birth_chart_details.dart';
import '../providers/kundli_providers.dart';

const _kundliBannerBg = Color(0xFFF1F1F4);

enum _ChartMode { vedic, western }

class KundliScreen extends ConsumerStatefulWidget {
  const KundliScreen({super.key});

  @override
  ConsumerState<KundliScreen> createState() => _KundliScreenState();
}

class _KundliScreenState extends ConsumerState<KundliScreen> {
  _ChartMode _mode = _ChartMode.vedic;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final language = profile.language;
    final chartDetails = ref.watch(birthChartDetailsProvider);
    // Preload both chart SVGs so tab switches do not restart loading.
    ref.watch(vedicChartSvgProvider);
    ref.watch(natalChartSvgProvider);

    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _KundliHeaderShell(
                  profile: profile,
                  language: language,
                  detailsAsync: chartDetails,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 58),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _ChartPreview(
                      mode: _mode,
                      language: language,
                      onModeChanged: (mode) => setState(() => _mode = mode),
                    ),
                    const SizedBox(height: 10),
                    _KundliSectionTitle(
                      language: language,
                      title: AppLocalizations.tr('Planetary Details', language),
                    ),
                    const SizedBox(height: 6),
                    chartDetails.when(
                      loading: () => const _LoadingPanel(),
                      error: (_, _) => _KundliDataSection(
                        language: language,
                        details: BirthChartDetails.empty,
                      ),
                      data: (details) => _KundliDataSection(
                        language: language,
                        details: details,
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _KundliStickyBanner(),
          ),
        ],
      ),
    );
  }
}

class _KundliHeaderShell extends StatelessWidget {
  final UserProfile profile;
  final String language;
  final AsyncValue<BirthChartDetails> detailsAsync;

  const _KundliHeaderShell({
    required this.profile,
    required this.language,
    required this.detailsAsync,
  });

  String _birthDateLabel() {
    final d = profile.dateOfBirth;
    return '${d.day}/${d.month}/${d.year}';
  }

  String _birthTimeLabel() {
    final time = profile.timeOfBirth;
    if (profile.birthTimeUnknown || time == null) {
      return AppLocalizations.tr('Unknown', language);
    }
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _birthPlaceLabel() {
    return _cleanKundliValue(profile.placeOfBirth)?.isNotEmpty == true
        ? _cleanKundliValue(profile.placeOfBirth)!
        : 'Kolkata';
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final moonSign = detailsAsync.maybeWhen(
      data: (d) => _cleanKundliValue(d.moonSign),
      orElse: () => null,
    );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: PanjikaColors.headerGradient),
      child: Padding(
        padding: EdgeInsets.fromLTRB(4, topInset + 4, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 48,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        context.go('/');
                      }
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      AppLocalizations.tr('Kundli', language),
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 18,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 0, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: PanjikaColors.gold, width: 2.5),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        profile.zodiacSign.iconAsset,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.zodiac(
                            profile.zodiacSign.name,
                            language,
                          ),
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 22,
                            weight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        if (moonSign != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            '${AppLocalizations.tr('Moon sign', language)}: ${AppLocalizations.zodiac(moonSign, language)}',
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 12,
                              weight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: .88),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 0, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _HeaderStat(
                        label: AppLocalizations.tr('Birth date', language),
                        value: _birthDateLabel(),
                        language: language,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 28,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: _HeaderStat(
                          label: AppLocalizations.tr('Birth time', language),
                          value: _birthTimeLabel(),
                          language: language,
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 28,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: _HeaderStat(
                          label: AppLocalizations.tr('Birth place', language),
                          value: _birthPlaceLabel(),
                          language: language,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final String language;

  const _HeaderStat({
    required this.label,
    required this.value,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: PanjikaFonts.forLanguage(
            language,
            size: 11,
            weight: FontWeight.w600,
            color: Colors.white.withValues(alpha: .72),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: PanjikaFonts.forLanguage(
            language,
            size: 13,
            weight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _KundliSectionTitle extends StatelessWidget {
  final String language;
  final String title;

  const _KundliSectionTitle({
    required this.language,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: PanjikaColors.purpleDeep,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: PanjikaFonts.forLanguage(
            language,
            size: 16,
            weight: FontWeight.w800,
            color: PanjikaColors.ink,
          ),
        ),
      ],
    );
  }
}

class _KundliStickyBanner extends StatelessWidget {
  const _KundliStickyBanner();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: _kundliBannerBg,
      child: RashiOmAdaptiveBannerAd(
        placement: 'kundli_sticky_bottom',
        backgroundColor: _kundliBannerBg,
        useStandardBanner: true,
      ),
    );
  }
}

class _KundliSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _KundliSurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ChartLoadingView extends StatelessWidget {
  final String label;
  final String language;
  final bool onDark;

  const _ChartLoadingView({
    required this.label,
    required this.language,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = onDark
        ? Colors.white.withValues(alpha: 0.72)
        : PanjikaColors.ink.withValues(alpha: 0.62);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: PanjikaColors.gold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: PanjikaFonts.forLanguage(
              language,
              size: 12,
              weight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartModeTabs extends StatelessWidget {
  final _ChartMode mode;
  final String language;
  final ValueChanged<_ChartMode> onChanged;

  const _ChartModeTabs({
    required this.mode,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: PanjikaColors.pageBg.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _ModeButton(
            label: AppLocalizations.tr('Vedic Kundli', language),
            icon: Icons.grid_4x4_rounded,
            selected: mode == _ChartMode.vedic,
            onTap: () => onChanged(_ChartMode.vedic),
          ),
          _ModeButton(
            label: AppLocalizations.tr('Western Birth Chart', language),
            icon: Icons.donut_large_rounded,
            selected: mode == _ChartMode.western,
            onTap: () => onChanged(_ChartMode.western),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? PanjikaColors.gold
                : PanjikaColors.pageBg.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? PanjikaColors.ink : PanjikaColors.ink.withValues(alpha: 0.55),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? PanjikaColors.ink : PanjikaColors.ink.withValues(alpha: 0.55),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartPreview extends ConsumerWidget {
  final _ChartMode mode;
  final String language;
  final ValueChanged<_ChartMode> onModeChanged;

  const _ChartPreview({
    required this.mode,
    required this.language,
    required this.onModeChanged,
  });

  String _chartTitle() {
    return mode == _ChartMode.vedic
        ? AppLocalizations.tr('Vedic Kundli', language)
        : AppLocalizations.tr('Western Birth Chart', language);
  }

  String _shareSubtitle(WidgetRef ref) {
    final profile = ref.read(profileProvider);
    final details = ref.read(birthChartDetailsProvider).valueOrNull;
    final sign = AppLocalizations.zodiac(profile.zodiacSign.name, language);
    final moon = _cleanKundliValue(details?.moonSign);
    if (moon == null) return sign;
    return '$sign · ${AppLocalizations.tr('Moon sign', language)}: ${AppLocalizations.zodiac(moon, language)}';
  }

  Future<void> _shareChart(BuildContext context, WidgetRef ref) async {
    final provider = mode == _ChartMode.vedic
        ? vedicChartSvgProvider
        : natalChartSvgProvider;

    try {
      final svg = await ref.read(provider.future);
      if (!context.mounted) return;
      if (svg.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.tr('Could not share chart yet', language),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final box = context.findRenderObject() as RenderBox?;
      final sharePositionOrigin = box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size;

      await KundliChartShareService.shareChart(
        svg: svg,
        chartTitle: _chartTitle(),
        subtitle: _shareSubtitle(ref),
        sharePositionOrigin: sharePositionOrigin,
      );

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.tr(
              'Kundli image saved with Play Store link',
              language,
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.tr('Could not share chart', language),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openFullscreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _KundliChartFullscreen(
          mode: mode,
          language: language,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chips = mode == _ChartMode.vedic
        ? const ['D1 Rasi', 'Lahiri', 'Whole Sign', 'North Indian']
        : const ['Natal Wheel', 'Tropical', 'Placidus'];

    return _KundliSurfaceCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ChartModeTabs(
            mode: mode,
            language: language,
            onChanged: onModeChanged,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final chip in chips) ...[
                  _ChartChip(label: AppLocalizations.tr(chip, language)),
                  if (chip != chips.last) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 252,
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: mode == _ChartMode.vedic
                    ? const Color(0xFF101114)
                    : const Color(0xFF0B0710),
                border: Border.all(
                  color: mode == _ChartMode.vedic
                      ? const Color(0xFF8C6B24)
                      : const Color(0xFF8B6FB3),
                  width: 1,
                ),
              ),
              child: mode == _ChartMode.vedic
                  ? _VedicChartSvg(language: language, interactive: true)
                  : _WesternChartSvg(language: language),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ChartActionButton(
                  language: language,
                  label: AppLocalizations.tr('Full screen', language),
                  icon: Icons.zoom_out_map_rounded,
                  onPressed: () => _openFullscreen(context),
                  compact: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ChartActionButton(
                  language: language,
                  label: AppLocalizations.tr('Share Kundli', language),
                  icon: Icons.ios_share_rounded,
                  onPressed: () => _shareChart(context, ref),
                  filled: true,
                  compact: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartActionButton extends StatelessWidget {
  final String language;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;
  final bool compact;

  const _ChartActionButton({
    required this.language,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final vPad = compact ? 9.0 : 12.0;
    final fontSize = compact ? 12.0 : 13.0;
    return Material(
      color: filled ? PanjikaColors.purpleDeep : PanjikaColors.pageBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: vPad),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: compact ? 16 : 18,
                color: filled ? Colors.white : PanjikaColors.purpleDeep,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: fontSize,
                    weight: FontWeight.w800,
                    color: filled ? Colors.white : PanjikaColors.purpleDeep,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KundliChartFullscreen extends ConsumerWidget {
  final _ChartMode mode;
  final String language;

  const _KundliChartFullscreen({
    required this.mode,
    required this.language,
  });

  String _chartTitle() {
    return mode == _ChartMode.vedic
        ? AppLocalizations.tr('Vedic Kundli', language)
        : AppLocalizations.tr('Western Birth Chart', language);
  }

  String _shareSubtitle(WidgetRef ref) {
    final profile = ref.read(profileProvider);
    final details = ref.read(birthChartDetailsProvider).valueOrNull;
    final sign = AppLocalizations.zodiac(profile.zodiacSign.name, language);
    final moon = _cleanKundliValue(details?.moonSign);
    if (moon == null) return sign;
    return '$sign · ${AppLocalizations.tr('Moon sign', language)}: ${AppLocalizations.zodiac(moon, language)}';
  }

  Future<void> _shareChart(BuildContext context, WidgetRef ref) async {
    final provider = mode == _ChartMode.vedic
        ? vedicChartSvgProvider
        : natalChartSvgProvider;

    try {
      final svg = await ref.read(provider.future);
      if (!context.mounted) return;
      await KundliChartShareService.shareChart(
        svg: svg,
        chartTitle: _chartTitle(),
        subtitle: _shareSubtitle(ref),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.tr(
              'Kundli image saved with Play Store link',
              language,
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.tr('Could not share chart', language),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = _chartTitle();
    final bg = mode == _ChartMode.vedic
        ? const Color(0xFF101114)
        : const Color(0xFF0B0710);
    final topInset = MediaQuery.paddingOf(context).top;

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: bg,
        body: Stack(
          children: [
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 72, 12, 88),
                  child: mode == _ChartMode.vedic
                      ? InteractiveViewer(
                          minScale: 0.85,
                          maxScale: 5,
                          clipBehavior: Clip.none,
                          child: Center(
                            child: _VedicChartSvg(
                              language: language,
                              interactive: false,
                            ),
                          ),
                        )
                      : _WesternChartSvg(
                          language: language,
                          interactive: true,
                        ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(8, topInset + 4, 8, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.72),
                      Colors.black.withValues(alpha: 0.0),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 17,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    _FullscreenIconButton(
                      icon: Icons.ios_share_rounded,
                      label: AppLocalizations.tr('Share', language),
                      onPressed: () => _shareChart(context, ref),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: MediaQuery.paddingOf(context).bottom + 16,
              child: Material(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.close_rounded,
                          color: PanjikaColors.purpleDeep,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.tr('Close full screen', language),
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 15,
                            weight: FontWeight.w800,
                            color: PanjikaColors.purpleDeep,
                          ),
                        ),
                      ],
                    ),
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

class _FullscreenIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _FullscreenIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VedicChartSvg extends ConsumerWidget {
  final String language;
  final bool interactive;

  const _VedicChartSvg({
    required this.language,
    this.interactive = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chartAsync = ref.watch(vedicChartSvgProvider);

    Widget buildChart(String svg) {
      final chart = SvgPicture.string(
        svg,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _ApiDataChartFallback(
          language: language,
          detailsAsync: ref.watch(birthChartDetailsProvider),
        ),
      );
      if (!interactive) return chart;
      return InteractiveViewer(
        minScale: 1,
        maxScale: 4,
        clipBehavior: Clip.none,
        child: chart,
      );
    }

    return chartAsync.when(
      loading: () => _ChartLoadingView(
        label: AppLocalizations.tr('Loading Vedic Kundli...', language),
        language: language,
        onDark: true,
      ),
      error: (_, _) => _ApiDataChartFallback(
        language: language,
        detailsAsync: ref.watch(birthChartDetailsProvider),
      ),
      data: (svg) {
        if (svg.trim().isEmpty) {
          return _ApiDataChartFallback(
            language: language,
            detailsAsync: ref.watch(birthChartDetailsProvider),
          );
        }
        return buildChart(svg);
      },
    );
  }
}

class _WesternChartSvg extends ConsumerWidget {
  final String language;
  final bool interactive;

  const _WesternChartSvg({
    required this.language,
    this.interactive = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chartAsync = ref.watch(natalChartSvgProvider);

    return chartAsync.when(
      loading: () => _ChartLoadingView(
        label: AppLocalizations.tr('Loading Western Birth Chart...', language),
        language: language,
        onDark: true,
      ),
      error: (error, _) => _ChartErrorView(
        language: language,
        message: AppLocalizations.tr(
          'Could not load Western Birth Chart',
          language,
        ),
        onRetry: () => ref.invalidate(natalChartSvgProvider),
      ),
      data: (svg) {
        if (svg.trim().isEmpty) {
          return _ChartFallback(
            label: AppLocalizations.tr('Western Birth Chart', language),
          );
        }
        return _WesternChartWebView(
          svg: svg,
          interactive: interactive,
        );
      },
    );
  }
}

class _WesternChartWebView extends StatefulWidget {
  final String svg;
  final bool interactive;

  const _WesternChartWebView({
    required this.svg,
    this.interactive = false,
  });

  @override
  State<_WesternChartWebView> createState() => _WesternChartWebViewState();
}

class _WesternChartWebViewState extends State<_WesternChartWebView> {
  late final WebViewController _controller;
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.disabled)
      ..setBackgroundColor(const Color(0xFF0B0710))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loaded = true);
          },
        ),
      )
      ..loadHtmlString(_natalChartHtml(widget.svg));
  }

  @override
  void didUpdateWidget(covariant _WesternChartWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.svg != widget.svg ||
        oldWidget.interactive != widget.interactive) {
      setState(() => _loaded = false);
      _controller.loadHtmlString(_natalChartHtml(widget.svg));
    }
  }

  String _natalChartHtml(String svg) {
    final viewport = widget.interactive
        ? 'width=device-width, initial-scale=1.0, user-scalable=yes, maximum-scale=5.0'
        : 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no';
    return '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="$viewport">
<style>
  html, body {
    margin: 0;
    padding: 0;
    width: 100%;
    height: 100%;
    background: #0B0710;
    overflow: hidden;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  svg {
    width: 100%;
    height: 100%;
    max-width: 100%;
    max-height: 100%;
    display: block;
  }
</style>
</head>
<body>$svg</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller),
        if (!_loaded)
          const Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: PanjikaColors.gold,
              ),
            ),
          ),
      ],
    );
  }
}

class _ChartErrorView extends StatelessWidget {
  final String language;
  final String message;
  final VoidCallback onRetry;

  const _ChartErrorView({
    required this.language,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: onRetry,
            child: Text(
              AppLocalizations.tr('Try again', language),
              style: const TextStyle(
                color: PanjikaColors.gold,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartFallback extends StatelessWidget {
  final String label;

  const _ChartFallback({required this.label});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NorthIndianChartPainter(),
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: PanjikaColors.gold,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _ApiDataChartFallback extends StatelessWidget {
  final String language;
  final AsyncValue<BirthChartDetails> detailsAsync;

  const _ApiDataChartFallback({
    required this.language,
    required this.detailsAsync,
  });

  @override
  Widget build(BuildContext context) {
    return detailsAsync.when(
      loading: () => _ChartLoadingView(
        label: AppLocalizations.tr('Loading Vedic Kundli...', language),
        language: language,
        onDark: true,
      ),
      error: (_, _) => _ChartFallback(
        label: AppLocalizations.tr('Vedic Kundli', language),
      ),
      data: (details) => CustomPaint(
        painter: _ApiDataKundliPainter(details: details, language: language),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ChartChip extends StatelessWidget {
  final String label;

  const _ChartChip({required this.label});

  static const _chipText = Color(0xFF6B4F00);
  static const _chipBorder = Color(0xFFE6B800);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: PanjikaColors.cream,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _chipBorder, width: 1.2),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _chipText,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

class _KundliDataSection extends StatelessWidget {
  final String language;
  final BirthChartDetails details;

  const _KundliDataSection({required this.language, required this.details});

  String _signLabel(String sign) {
    if (_cleanKundliValue(sign) == null) return '—';
    return AppLocalizations.zodiac(sign, language);
  }

  @override
  Widget build(BuildContext context) {
    final summary = [
      (Icons.explore_rounded, 'Ascendant', _signLabel(details.ascendant)),
      (Icons.wb_sunny_rounded, 'Sun sign', _signLabel(details.sunSign)),
      (Icons.dark_mode_rounded, 'Moon sign', _signLabel(details.moonSign)),
      (
        Icons.spa_rounded,
        'Nakshatra',
        _cleanKundliValue(details.nakshatra) ?? '—',
      ),
    ];

    return _KundliSurfaceCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: summary.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = summary[index];
                return _SummaryPill(
                  label: AppLocalizations.tr(item.$2, language),
                  value: _cleanKundliValue(item.$3) ?? '—',
                  icon: item.$1,
                );
              },
            ),
          ),
          if (details.planets.isNotEmpty) ...[
            const SizedBox(height: 10),
            Divider(color: PanjikaColors.ink.withValues(alpha: 0.08), height: 1),
            const SizedBox(height: 8),
            _PlanetPositions(language: language, planets: details.planets),
          ],
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryPill({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: PanjikaColors.pageBg.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PanjikaColors.ink.withValues(alpha: 0.07)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: PanjikaColors.purpleDeep),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: PanjikaColors.ink.withValues(alpha: 0.55),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: PanjikaColors.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanetPositions extends StatelessWidget {
  final String language;
  final List<BirthPlanetPosition> planets;

  const _PlanetPositions({required this.language, required this.planets});

  @override
  Widget build(BuildContext context) {
    if (planets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          AppLocalizations.tr('Could not load planet positions', language),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: PanjikaColors.ink.withValues(alpha: 0.72),
            fontSize: 13,
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < planets.length; i++) ...[
          _PlanetLine(language: language, planet: planets[i]),
            if (i != planets.length - 1)
              Divider(
                height: 10,
                color: PanjikaColors.ink.withValues(alpha: 0.08),
              ),
        ],
      ],
    );
  }
}

class _PlanetLine extends StatelessWidget {
  final String language;
  final BirthPlanetPosition planet;

  const _PlanetLine({required this.language, required this.planet});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: _planetColor(planet.name).withValues(alpha: 0.14),
          child: Icon(
            _planetIcon(planet.name),
            color: _planetColor(planet.name),
            size: 18,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.tr(planet.name, language),
            style: const TextStyle(
              color: PanjikaColors.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _cleanKundliValue(planet.sign) == null
                  ? '—'
                  : AppLocalizations.zodiac(planet.sign, language),
              style: const TextStyle(
                color: PanjikaColors.ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _cleanKundliValue(planet.degreeText) ?? '—',
              style: TextStyle(
                color: PanjikaColors.ink.withValues(alpha: 0.58),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LoadingPanel extends StatelessWidget {
  const _LoadingPanel();

  @override
  Widget build(BuildContext context) {
    return const _KundliSurfaceCard(
      padding: EdgeInsets.all(22),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: PanjikaColors.gold,
          ),
        ),
      ),
    );
  }
}

IconData _planetIcon(String name) {
  return switch (name.toLowerCase()) {
    'sun' => Icons.wb_sunny_rounded,
    'moon' => Icons.dark_mode_rounded,
    'mars' => Icons.male_rounded,
    'mercury' => Icons.female_rounded,
    'jupiter' => Icons.auto_awesome_rounded,
    'venus' => Icons.favorite_rounded,
    'saturn' => Icons.circle_outlined,
    _ => Icons.star_rounded,
  };
}

Color _planetColor(String name) {
  return switch (name.toLowerCase()) {
    'sun' => AppColors.saffron,
    'moon' => AppColors.primary,
    'mars' => AppColors.rose,
    'mercury' => AppColors.mint,
    'jupiter' => AppColors.gold,
    'venus' => Colors.pink,
    _ => AppColors.primary,
  };
}

String? _cleanKundliValue(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  final lower = trimmed.toLowerCase();
  if (lower == 'null' || lower == 'none' || lower == 'nan') return null;
  return trimmed;
}

class _ApiDataKundliPainter extends CustomPainter {
  final BirthChartDetails details;
  final String language;

  const _ApiDataKundliPainter({required this.details, required this.language});

  @override
  void paint(Canvas canvas, Size size) {
    _NorthIndianChartPainter().paint(canvas, size);

    final planets = details.planets.take(9).toList();
    final labels = <({String title, String value, Offset anchor})>[
      (
        title: AppLocalizations.tr('Ascendant', language),
        value: _localizedSign(details.ascendant),
        anchor: Offset(size.width * 0.50, size.height * 0.18),
      ),
      (
        title: AppLocalizations.tr('Sun sign', language),
        value: _localizedSign(details.sunSign),
        anchor: Offset(size.width * 0.26, size.height * 0.34),
      ),
      (
        title: AppLocalizations.tr('Moon sign', language),
        value: _localizedSign(details.moonSign),
        anchor: Offset(size.width * 0.74, size.height * 0.34),
      ),
      (
        title: AppLocalizations.tr('Nakshatra', language),
        value: _cleanKundliValue(details.nakshatra) ?? '—',
        anchor: Offset(size.width * 0.50, size.height * 0.82),
      ),
      for (var i = 0; i < planets.length && i < _planetAnchors.length; i++)
        (
          title: AppLocalizations.tr(planets[i].name, language),
          value: _localizedSign(planets[i].sign),
          anchor: Offset(
            size.width * _planetAnchors[i].dx,
            size.height * _planetAnchors[i].dy,
          ),
        ),
    ];

    for (final label in labels) {
      _paintChartLabel(canvas, label.title, label.value, label.anchor, size);
    }
  }

  String _localizedSign(String sign) {
    if (_cleanKundliValue(sign) == null) return '—';
    return AppLocalizations.zodiac(sign, language);
  }

  void _paintChartLabel(
    Canvas canvas,
    String title,
    String value,
    Offset anchor,
    Size size,
  ) {
    final text = '$title\n$value';
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFF5F2400),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width * 0.25);
    painter.paint(
      canvas,
      Offset(anchor.dx - painter.width / 2, anchor.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _ApiDataKundliPainter oldDelegate) {
    return oldDelegate.details != details || oldDelegate.language != language;
  }
}

const _planetAnchors = [
  Offset(0.50, 0.50),
  Offset(0.18, 0.18),
  Offset(0.82, 0.18),
  Offset(0.18, 0.82),
  Offset(0.82, 0.82),
  Offset(0.12, 0.50),
  Offset(0.88, 0.50),
  Offset(0.34, 0.66),
  Offset(0.66, 0.66),
];

class _NorthIndianChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = rashiOmGold
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(14)),
      paint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 2),
      Offset(2, size.height / 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 2),
      Offset(size.width - 2, size.height / 2),
      paint,
    );
    canvas.drawLine(
      Offset(2, size.height / 2),
      Offset(size.width / 2, size.height - 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - 2, size.height / 2),
      Offset(size.width / 2, size.height - 2),
      paint,
    );
    canvas.drawLine(
      const Offset(2, 2),
      Offset(size.width - 2, size.height - 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - 2, 2),
      Offset(2, size.height - 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
