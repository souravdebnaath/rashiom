import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../theme/panjika_colors.dart';
import '../theme/panjika_fonts.dart';
import '../theme/panjika_language_metrics.dart';
import '../../../features/home/presentation/widgets/panjika/rashifal_wheel_image.dart';

enum PanjikaNavTabKind { icon, rashifalTile, kaalDrishti }

class PanjikaNavTab {
  final String label;
  final IconData? icon;
  final PanjikaNavTabKind kind;

  const PanjikaNavTab({
    required this.label,
    this.icon,
    this.kind = PanjikaNavTabKind.icon,
  }) : assert(
         kind == PanjikaNavTabKind.rashifalTile ||
             kind == PanjikaNavTabKind.kaalDrishti ||
             icon != null,
       );
}

class PanjikaBottomBar extends StatelessWidget {
  final int currentIndex;
  final List<PanjikaNavTab> tabs;
  final String language;
  final ValueChanged<int> onTap;
  final bool immersive;

  static const _rashifalCircleSize = 40.0;

  const PanjikaBottomBar({
    super.key,
    required this.currentIndex,
    required this.tabs,
    required this.language,
    required this.onTap,
    this.immersive = false,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = immersive ? Colors.white : PanjikaColors.purple;
    final inactiveColor = immersive ? Colors.white60 : PanjikaColors.muted;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: immersive
            ? Colors.black.withValues(alpha: 0.72)
            : PanjikaColors.white,
        border: Border(
          top: BorderSide(
            color: immersive ? Colors.white12 : const Color(0xFFE8E8E8),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: List.generate(tabs.length, (index) {
              final tab = tabs[index];
              final active = index == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (tab.kind == PanjikaNavTabKind.rashifalTile)
                        _RashifalNavTile(
                          language: language,
                          active: active,
                          size: _rashifalCircleSize,
                        )
                      else if (tab.kind == PanjikaNavTabKind.kaalDrishti)
                        _KaalDrishtiNavIcon(
                          color: active ? activeColor : inactiveColor,
                        )
                      else
                        Icon(
                          tab.icon,
                          color: active ? activeColor : inactiveColor,
                          size: 24,
                        ),
                      const SizedBox(height: 4),
                      Text(
                        tab.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: active ? activeColor : inactiveColor,
                          fontSize: 10,
                          fontWeight: active
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _KaalDrishtiNavIcon extends StatelessWidget {
  final Color color;

  const _KaalDrishtiNavIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 25,
      height: 25,
      child: CustomPaint(painter: _KaalDrishtiIconPainter(color)),
    );
  }
}

class _KaalDrishtiIconPainter extends CustomPainter {
  final Color color;

  const _KaalDrishtiIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 960;
    final scaleY = size.height / 960;
    canvas.save();
    canvas.translate(0, size.height);
    canvas.scale(scaleX, -scaleY);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(240, 40)
      ..lineTo(120, 40)
      ..cubicTo(87, 40, 68.2, 47.8, 63.5, 63.5)
      ..cubicTo(47.8, 68.2, 40, 87, 40, 120)
      ..lineTo(40, 240)
      ..lineTo(120, 240)
      ..lineTo(120, 120)
      ..lineTo(240, 120)
      ..lineTo(240, 40)
      ..moveTo(720, 40)
      ..lineTo(720, 120)
      ..lineTo(840, 120)
      ..lineTo(840, 240)
      ..lineTo(920, 240)
      ..lineTo(920, 120)
      ..cubicTo(920, 87, 912.2, 68.2, 896.5, 63.5)
      ..cubicTo(891.8, 47.8, 873, 40, 840, 40)
      ..lineTo(720, 40)
      ..moveTo(480, 220)
      ..cubicTo(360, 220, 287.5, 243.7, 262.5, 291)
      ..cubicTo(217.5, 322, 170, 385, 120, 480)
      ..cubicTo(165, 598, 212.5, 661, 262.5, 669)
      ..cubicTo(287.5, 716.3, 360, 740, 480, 740)
      ..cubicTo(600, 740, 672.5, 716.3, 697.5, 669)
      ..cubicTo(742.5, 638, 790, 575, 840, 480)
      ..cubicTo(795, 362, 747.5, 299, 697.5, 291)
      ..cubicTo(672.5, 243.7, 600, 220, 480, 220)
      ..moveTo(480, 300)
      ..cubicTo(568, 300, 621.7, 316, 641, 348)
      ..cubicTo(714, 396, 751.3, 440, 753, 480)
      ..cubicTo(714, 564, 676.7, 608, 641, 612)
      ..cubicTo(568, 660, 514.3, 660, 480, 660)
      ..cubicTo(392, 660, 338.3, 644, 319, 612)
      ..cubicTo(246, 564, 208.7, 520, 207, 480)
      ..cubicTo(246, 396, 283.3, 352, 319, 348)
      ..cubicTo(392, 300, 445.7, 300, 480, 300)
      ..moveTo(480, 340)
      ..cubicTo(422, 340, 381, 381, 381, 439)
      ..cubicTo(340, 422, 340, 480, 340, 480)
      ..cubicTo(340, 538, 381, 579, 439, 579)
      ..cubicTo(422, 620, 480, 620, 480, 620)
      ..cubicTo(538, 620, 579, 579, 579, 521)
      ..cubicTo(620, 538, 620, 480, 620, 480)
      ..cubicTo(620, 422, 579, 381, 521, 381)
      ..cubicTo(538, 340, 480, 340, 480, 340)
      ..moveTo(480, 420)
      ..cubicTo(505, 420, 522.5, 437.5, 522.5, 462.5)
      ..cubicTo(540, 437.5, 540, 480, 540, 480)
      ..cubicTo(540, 505, 522.5, 522.5, 497.5, 522.5)
      ..cubicTo(505, 540, 480, 540, 480, 540)
      ..cubicTo(455, 540, 437.5, 522.5, 437.5, 497.5)
      ..cubicTo(420, 505, 420, 480, 420, 480)
      ..cubicTo(420, 455, 437.5, 437.5, 462.5, 437.5)
      ..cubicTo(455, 420, 480, 420, 480, 420)
      ..moveTo(40, 720)
      ..lineTo(40, 840)
      ..cubicTo(40, 873, 47.8, 891.8, 63.5, 896.5)
      ..cubicTo(68.2, 912.2, 87, 920, 120, 920)
      ..lineTo(240, 920)
      ..lineTo(240, 840)
      ..lineTo(120, 840)
      ..lineTo(120, 720)
      ..lineTo(40, 720)
      ..moveTo(840, 720)
      ..lineTo(840, 840)
      ..lineTo(720, 840)
      ..lineTo(720, 920)
      ..lineTo(840, 920)
      ..cubicTo(873, 920, 891.8, 912.2, 896.5, 896.5)
      ..cubicTo(912.2, 891.8, 920, 873, 920, 840)
      ..lineTo(920, 720)
      ..lineTo(840, 720)
      ..close();
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _KaalDrishtiIconPainter oldDelegate) {
    return color != oldDelegate.color;
  }
}

class _RashifalNavTile extends StatelessWidget {
  final String language;
  final bool active;
  final double size;

  const _RashifalNavTile({
    required this.language,
    required this.active,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final todayLabel = AppLocalizations.tr('Today', language);
    final horoscopeLabel = AppLocalizations.tr('Horoscope', language);
    final borderColor = active
        ? const Color(0xFFE65100)
        : const Color(0xFFE65100).withValues(alpha: .45);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: active ? 2 : 1.4),
        boxShadow: active
            ? [
                BoxShadow(
                  color: const Color(0xFFE65100).withValues(alpha: .28),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RashifalWheelImage(scale: 1.42),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: .08),
                    Colors.black.withValues(alpha: .52),
                  ],
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size * 0.08),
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
                          size: PanjikaLanguageMetrics.horoscopeOverlayToday(
                            language,
                            size,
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
                          size: PanjikaLanguageMetrics.horoscopeOverlayTitle(
                            language,
                            size,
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
    );
  }
}
