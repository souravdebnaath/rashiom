import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/services/open_meteo_weather_service.dart';
import '../../../../core/theme/panjika_colors.dart';

/// Animated weather illustration driven by Open-Meteo WMO weather codes.
class WeatherConditionIcon extends StatefulWidget {
  final int weatherCode;
  final bool isDay;
  final double size;
  final bool animated;

  const WeatherConditionIcon({
    super.key,
    required this.weatherCode,
    required this.isDay,
    required this.size,
    this.animated = true,
  });

  @override
  State<WeatherConditionIcon> createState() => _WeatherConditionIconState();
}

class _WeatherConditionIconState extends State<WeatherConditionIcon>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animated) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2200),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visual = OpenMeteoWeatherService.visualForCode(
      widget.weatherCode,
      isDay: widget.isDay,
    );
    final progress = _controller?.value ?? 0;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _WeatherCodePainter(visual: visual, progress: progress),
      ),
    );
  }
}

/// Compact rain probability badge: umbrella asset + API percentage.
class RainChanceBadge extends StatelessWidget {
  final int percent;
  final String label;
  final double iconSize;
  final double? precipitationMm;
  final bool compact;

  const RainChanceBadge({
    super.key,
    required this.percent,
    required this.label,
    this.iconSize = 22,
    this.precipitationMm,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final showMm = !compact && precipitationMm != null && precipitationMm! > 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/umbrella.png',
              width: iconSize,
              height: iconSize,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                Icons.beach_access_rounded,
                size: iconSize,
                color: const Color(0xFF1565C0),
              ),
            ),
            const SizedBox(width: 2),
            Text(
              '$label%',
              style: TextStyle(
                fontSize: iconSize * .5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1565C0),
              ),
            ),
          ],
        ),
        if (showMm) ...[
          const SizedBox(height: 2),
          Text(
            '${precipitationMm!.toStringAsFixed(1)} mm',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: PanjikaColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class _WeatherCodePainter extends CustomPainter {
  final WeatherVisual visual;
  final double progress;

  const _WeatherCodePainter({required this.visual, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * math.pi * 2;
    final bob = math.sin(t) * size.width * .022;
    canvas.save();
    canvas.translate(0, bob);

    switch (visual) {
      case WeatherVisual.sunny:
        _drawSun(canvas, size, t, Offset(size.width * .50, size.height * .50));
      case WeatherVisual.partlyCloudy:
        _drawSun(canvas, size, t, Offset(size.width * .34, size.height * .34));
        _drawCloud(canvas, size, Offset(size.width * .54, size.height * .58), .92);
      case WeatherVisual.cloudy:
      case WeatherVisual.overcast:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .48), 1.0);
      case WeatherVisual.night:
        _drawMoon(canvas, size, Offset(size.width * .44, size.height * .40));
      case WeatherVisual.nightCloudy:
        _drawMoon(canvas, size, Offset(size.width * .36, size.height * .34));
        _drawCloud(canvas, size, Offset(size.width * .56, size.height * .58), .88);
      case WeatherVisual.fog:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .42), .82);
        _drawFog(canvas, size);
      case WeatherVisual.drizzle:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .40), .90);
        _drawRain(canvas, size, t, intensity: .55);
      case WeatherVisual.rain:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .38), .95);
        _drawRain(canvas, size, t, intensity: 1.0);
      case WeatherVisual.heavyRain:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .36), 1.05);
        _drawRain(canvas, size, t, intensity: 1.35);
      case WeatherVisual.snow:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .40), .95);
        _drawSnow(canvas, size, t);
      case WeatherVisual.thunderstorm:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .36), 1.0);
        _drawRain(canvas, size, t, intensity: 1.1);
        _drawLightning(canvas, size, progress);
    }

    canvas.restore();
  }

  void _drawSun(Canvas canvas, Size size, double t, Offset center) {
    final radius = size.width * .17;
    final rayPaint = Paint()
      ..color = const Color(0xFFFFD76A).withValues(alpha: .72)
      ..strokeWidth = size.width * .032
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final angle = t * .16 + i * math.pi / 4;
      final inner = center + Offset(math.cos(angle), math.sin(angle)) * radius * 1.3;
      final outer = center + Offset(math.cos(angle), math.sin(angle)) * radius * 1.75;
      canvas.drawLine(inner, outer, rayPaint);
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFF2A8), Color(0xFFFFC03E), Color(0xFFF18E1A)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _drawMoon(Canvas canvas, Size size, Offset center) {
    final radius = size.width * .18;
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFFE9A6));
    canvas.drawCircle(
      center + Offset(radius * .42, -radius * .16),
      radius * .92,
      Paint()..color = const Color(0xFF2A1450),
    );
  }

  void _drawCloud(Canvas canvas, Size size, Offset center, double scale) {
    final cloudPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: switch (visual) {
          WeatherVisual.overcast => const [
            Color(0xFFDCE4F2),
            Color(0xFF9AAECC),
            Color(0xFF7B8FB0),
          ],
          _ => const [
            Color(0xFFFFFFFF),
            Color(0xFFD8E4FF),
            Color(0xFF9FB5E7),
          ],
        },
      ).createShader(Offset.zero & size);

    final path = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(-size.width * .17 * scale, size.height * .03),
          radius: size.width * .16 * scale,
        ),
      )
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(-size.width * .02 * scale, -size.height * .07),
          radius: size.width * .20 * scale,
        ),
      )
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(size.width * .16 * scale, size.height * .02),
          radius: size.width * .15 * scale,
        ),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            center.dx - size.width * .30 * scale,
            center.dy,
            size.width * .62 * scale,
            size.height * .19 * scale,
          ),
          Radius.circular(size.width * .11 * scale),
        ),
      );

    canvas.drawPath(path.shift(const Offset(2, 3)), Paint()
      ..color = Colors.black.withValues(alpha: .18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawPath(path, cloudPaint);
  }

  void _drawFog(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .55)
      ..strokeWidth = size.width * .04
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final y = size.height * (.62 + i * .10);
      canvas.drawLine(
        Offset(size.width * .18, y),
        Offset(size.width * .82, y),
        paint,
      );
    }
  }

  void _drawRain(Canvas canvas, Size size, double t, {required double intensity}) {
    final count = (3 * intensity).round().clamp(3, 5);
    final paint = Paint()
      ..color = const Color(0xFF4FC3F7)
      ..strokeWidth = size.width * .038
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final x = size.width * (.22 + i * (.56 / (count - 1)));
      final phase = ((progress + i * .18) % 1) * size.height * .14 * intensity;
      final y = size.height * (.62 + (1 - intensity) * .04) + phase;
      canvas.drawLine(
        Offset(x, y),
        Offset(x - size.width * .045, y + size.height * .10),
        paint,
      );
    }
  }

  void _drawSnow(Canvas canvas, Size size, double t) {
    final paint = Paint()..color = Colors.white;
    for (var i = 0; i < 4; i++) {
      final x = size.width * (.24 + i * .17);
      final phase = ((progress + i * .2) % 1) * size.height * .12;
      final y = size.height * .62 + phase;
      canvas.drawCircle(Offset(x, y), size.width * .028, paint);
    }
  }

  void _drawLightning(Canvas canvas, Size size, double progress) {
    final flash = math.sin(progress * math.pi * 4) > 0.2;
    if (!flash) return;
    final path = Path()
      ..moveTo(size.width * .58, size.height * .48)
      ..lineTo(size.width * .50, size.height * .62)
      ..lineTo(size.width * .56, size.height * .62)
      ..lineTo(size.width * .46, size.height * .78);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFEB3B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .05
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _WeatherCodePainter oldDelegate) {
    return oldDelegate.visual != visual || oldDelegate.progress != progress;
  }
}
