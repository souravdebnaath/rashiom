import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/app_localizations.dart';
import '../../../../../core/theme/panjika_colors.dart';
import '../../../../../core/theme/panjika_fonts.dart';
import '../../../../../core/theme/panjika_language_metrics.dart';
import '../../../../../core/utils/hindu_calendar_format.dart';
import '../../../../panchang/providers/panchang_providers.dart';
import '../../../../../core/services/open_meteo_weather_service.dart';
import '../../../../profile/providers/profile_providers.dart';
import '../rashiom_native_ad.dart';

const _gridHorizontalPadding = 12.0;
const _gridCrossSpacing = 8.0;
const _gridRowSpacing = 14.0;
const _gridLabelGap = 6.0;
const _gridLabelHeight = 24.0;

class PanjikaFeatureGrid extends ConsumerWidget {
  const PanjikaFeatureGrid({super.key});

  static const _horizontalPadding = _gridHorizontalPadding;
  static const _crossAxisSpacing = _gridCrossSpacing;
  static const _rowSpacing = _gridRowSpacing;
  static const _labelGap = _gridLabelGap;
  static const _labelHeight = _gridLabelHeight;

  static double circleSizeFor(double screenWidth) {
    final cellWidth =
        (screenWidth - (_horizontalPadding * 2) - (_crossAxisSpacing * 3)) / 4;
    return (cellWidth * 0.92).clamp(70.0, 86.0);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final circleSize = circleSizeFor(MediaQuery.sizeOf(context).width);
    final items = [
      _PanjikaFeature(
        AppLocalizations.tr('Puja', language),
        'assets/puja.jpg',
        () => context.go('/puja'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Purnima', language),
        'assets/purnima.jpg',
        () => context.go('/purnima'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Amavasya', language),
        'assets/amabarsha.jpg',
        () => context.go('/amavasya'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Maha Mritunjaya Mantra', language),
        'assets/maha.jpg',
        () => context.go('/mantra/maha-mrityunjaya'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Hanuman Chalisa', language),
        'assets/honuman.jpg',
        () => context.go('/mantra/hanuman-chalisa'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Holidays', language),
        'assets/vacation.jpg',
        () => context.go('/holidays'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Kundli', language),
        'assets/kunduli.jpg',
        () => context.go('/kundli'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Matchmaking', language),
        'assets/matchmaking.jpg',
        () => context.go('/matchmaking'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Know your future', language),
        'assets/kyf.jpg',
        () => context.go('/know-your-future'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Age Calculator', language),
        'assets/agecalculator.jpg',
        () => context.go('/age-calculator'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Ekadashi', language),
        'assets/akadoshi.jpg',
        () => context.go('/ekadashi'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Eclipse', language),
        'assets/grahan.jpg',
        () => context.go('/eclipse'),
      ),
      _PanjikaFeature(
        AppLocalizations.tr('Live Wallpaper', language),
        'assets/livewallpaper.gif',
        () => context.go('/live-wallpaper'),
      ),
    ];

    final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4,
      mainAxisSpacing: _rowSpacing,
      crossAxisSpacing: _crossAxisSpacing,
      childAspectRatio: circleSize / (circleSize + _labelGap + _labelHeight),
    );

    return Container(
      color: PanjikaColors.white,
      padding: const EdgeInsets.fromLTRB(
        _horizontalPadding,
        10,
        _horizontalPadding,
        10,
      ),
      child: Column(
        children: [
          _buildGridSection(
            gridDelegate: gridDelegate,
            startIndex: 0,
            count: 8,
            items: items,
            language: language,
            circleSize: circleSize,
          ),
          _gridRowGap(),
          RashiOmNativeAd(
            adUnitId: RashiOmNativeAd.homeGridNativeAdUnitId,
            height: 168,
          ),
          _gridRowGap(),
          _buildGridSection(
            gridDelegate: gridDelegate,
            startIndex: 8,
            count: 4,
            items: items,
            language: language,
            circleSize: circleSize,
          ),
          _buildGridSection(
            gridDelegate: gridDelegate,
            startIndex: 12,
            count: 4,
            items: items,
            language: language,
            circleSize: circleSize,
          ),
          _gridRowGap(),
          const SizedBox(
            width: double.infinity,
            child: RashiOmMediumRectangleAd(),
          ),
        ],
      ),
    );
  }

  Widget _buildGridSection({
    required SliverGridDelegate gridDelegate,
    required int startIndex,
    required int count,
    required List<_PanjikaFeature> items,
    required String language,
    required double circleSize,
  }) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: gridDelegate,
      itemBuilder: (context, index) => _buildTile(
        context,
        index: startIndex + index,
        items: items,
        language: language,
        circleSize: circleSize,
      ),
    );
  }

  Widget _gridRowGap() => const SizedBox(height: _gridRowSpacing);

  Widget _buildTile(
    BuildContext context, {
    required int index,
    required List<_PanjikaFeature> items,
    required String language,
    required double circleSize,
  }) {
    if (index == 0) {
      return _HoroscopeGridTile(language: language, circleSize: circleSize);
    }
    if (index == 1) {
      return _CalendarGridTile(language: language, circleSize: circleSize);
    }
    if (index == 2) {
      return _WeatherGridTile(language: language, circleSize: circleSize);
    }
    final item = items[index - 3];
    return _ImageFeatureTile(
      item: item,
      circleSize: circleSize,
      language: language,
    );
  }
}

class _HoroscopeGridTile extends StatelessWidget {
  final String language;
  final double circleSize;

  const _HoroscopeGridTile({required this.language, required this.circleSize});

  @override
  Widget build(BuildContext context) {
    final todayLabel = AppLocalizations.tr('Today', language);
    final horoscopeLabel = AppLocalizations.tr('Horoscope', language);

    return InkWell(
      onTap: () => context.go('/horoscope'),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          _CircleFrame(
            size: circleSize,
            borderColor: const Color(0xFFE65100).withValues(alpha: .4),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/rashifalhome.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Image.asset('assets/today.png', fit: BoxFit.cover),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: .10),
                        Colors.black.withValues(alpha: .55),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: circleSize * 0.08,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            todayLabel,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size:
                                  PanjikaLanguageMetrics.horoscopeOverlayToday(
                                    language,
                                    circleSize,
                                  ),
                              weight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: .95),
                            ),
                          ),
                          Text(
                            horoscopeLabel,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size:
                                  PanjikaLanguageMetrics.horoscopeOverlayTitle(
                                    language,
                                    circleSize,
                                  ),
                              weight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: _gridLabelGap),
          _GridLabel(
            text: horoscopeLabel,
            language: language,
            circleSize: circleSize,
          ),
        ],
      ),
    );
  }
}

class _CalendarGridTile extends ConsumerWidget {
  final String language;
  final double circleSize;

  const _CalendarGridTile({required this.language, required this.circleSize});

  static const _headerColor = PanjikaColors.purple;
  static const _bodyColor = Color(0xFFEDE0F7);
  static const _dayColor = Color(0xFF6B3FA0);
  static const _monthColor = Color(0xFF8B5FBF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panchang = ref.watch(todaysPanchangProvider).valueOrNull;
    final parts = panchang == null
        ? (day: '--', month: '---')
        : HinduCalendarFormat.calendarTileParts(panchang, language);
    final label = AppLocalizations.tr('Calendar', language);

    return InkWell(
      onTap: () => context.go('/calendar'),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          _CircleFrame(
            size: circleSize,
            borderColor: _headerColor.withValues(alpha: .55),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [.0, .34, .34, 1],
                  colors: [_headerColor, _headerColor, _bodyColor, _bodyColor],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: circleSize * .2,
                    right: circleSize * .2,
                    top: circleSize * .12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        4,
                        (_) => Container(
                          width: circleSize * 0.055,
                          height: circleSize * 0.055,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, .28),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: circleSize * .16,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              parts.day,
                              style: PanjikaFonts.forLanguage(
                                language,
                                size: circleSize * 0.36,
                                weight: FontWeight.w800,
                                color: _dayColor,
                              ),
                            ),
                            Text(
                              parts.month,
                              style: PanjikaFonts.forLanguage(
                                language,
                                size: circleSize * 0.155,
                                weight: FontWeight.w700,
                                color: _monthColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: _gridLabelGap),
          _GridLabel(text: label, language: language, circleSize: circleSize),
        ],
      ),
    );
  }
}

class _WeatherGridTile extends ConsumerWidget {
  final String language;
  final double circleSize;

  const _WeatherGridTile({required this.language, required this.circleSize});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = ref.watch(profileProvider).placeOfBirth;
    final weatherAsync = ref.watch(_gridWeatherProvider(place));
    final temp = weatherAsync.valueOrNull == null
        ? '--°C'
        : '${weatherAsync.valueOrNull!.temperatureC.round()}°C';
    final label = AppLocalizations.tr('Weather', language);

    return InkWell(
      onTap: () => context.push('/weather'),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          _CircleFrame(
            size: circleSize,
            borderColor: const Color(0xFF0277BD).withValues(alpha: .35),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/weather.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: const Color(0xFF0277BD).withValues(alpha: .14),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: .08),
                        Colors.black.withValues(alpha: .42),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    temp,
                    style: PanjikaFonts.forLanguage(
                      language,
                      size: circleSize * 0.24,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: _gridLabelGap),
          _GridLabel(text: label, language: language, circleSize: circleSize),
        ],
      ),
    );
  }
}

final _gridWeatherProvider = FutureProvider.autoDispose
    .family<WeatherSnapshot, String?>((ref, place) {
      return OpenMeteoWeatherService.instance.fetchCurrentWeather(place);
    });

class _ImageFeatureTile extends StatelessWidget {
  final _PanjikaFeature item;
  final double circleSize;
  final String language;

  const _ImageFeatureTile({
    required this.item,
    required this.circleSize,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final isKnowFuture = item.imageAsset == 'assets/kyf.jpg';
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          _CircleFrame(
            size: circleSize,
            borderColor: PanjikaColors.purple.withValues(alpha: .22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  item.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: PanjikaColors.pageBg,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: PanjikaColors.muted,
                      size: circleSize * 0.34,
                    ),
                  ),
                ),
                if (isKnowFuture) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: .08),
                          Colors.black.withValues(alpha: .62),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: circleSize * 0.06,
                    right: circleSize * 0.06,
                    child: _BetaBadge(fontSize: circleSize * 0.13),
                  ),
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: circleSize * .08,
                      ),
                      child: SizedBox(
                        width: circleSize * .84,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _knowFutureOverlayLabel(item.label, language),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: circleSize * .235,
                              weight: FontWeight.w900,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: _gridLabelGap),
          _GridLabel(
            text: item.label,
            language: language,
            circleSize: circleSize,
          ),
        ],
      ),
    );
  }
}

String _knowFutureOverlayLabel(String label, String language) {
  return switch (language) {
    'hi' => 'भविष्य\nजानें',
    'bn' => 'ভবিষ্যৎ\nজানুন',
    _ => 'Know your\nfuture',
  };
}

class _BetaBadge extends StatelessWidget {
  final double fontSize;

  const _BetaBadge({required this.fontSize});

  @override
  Widget build(BuildContext context) {
    final padH = fontSize * 0.55;
    final padV = fontSize * 0.22;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFD76A),
        borderRadius: BorderRadius.circular(fontSize * 0.35),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(padH, padV, padH, padV),
        child: Text(
          'BETA',
          style: TextStyle(
            color: const Color(0xFF22002E),
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            height: 1,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _GridLabel extends StatelessWidget {
  final String text;
  final String language;
  final double circleSize;

  const _GridLabel({
    required this.text,
    required this.language,
    required this.circleSize,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: circleSize + 18,
      height: _gridLabelHeight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.visible,
          style: PanjikaFonts.forLanguage(
            language,
            size: PanjikaLanguageMetrics.gridLabel(language, circleSize),
            weight: FontWeight.w900,
            color: PanjikaColors.ink,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _PanjikaFeature {
  final String label;
  final String imageAsset;
  final VoidCallback? onTap;

  const _PanjikaFeature(this.label, this.imageAsset, this.onTap);
}

class _CircleFrame extends StatelessWidget {
  final double size;
  final Color borderColor;
  final Widget child;

  const _CircleFrame({
    required this.size,
    required this.borderColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: PanjikaColors.pageBg,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}
