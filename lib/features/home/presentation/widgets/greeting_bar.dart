import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/open_meteo_weather_service.dart';
import '../../../../core/theme/panjika_colors.dart';
import '../../../profile/providers/profile_providers.dart';

final _currentWeatherProvider = FutureProvider.autoDispose
    .family<WeatherSnapshot, String?>((ref, place) {
      return OpenMeteoWeatherService.instance.fetchCurrentWeather(place);
    });

class GreetingBar extends ConsumerWidget {
  const GreetingBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final language = profile.language;
    final fullName = profile.name.trim();
    final firstName = fullName.split(RegExp(r'\s+')).first;
    final name = fullName.isEmpty
        ? AppLocalizations.tr('Welcome', language)
        : firstName;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppLocalizations.tr('Namaste', language)}, $name 🙏',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 16,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.tr('May your day be auspicious!', language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => context.push('/weather'),
            borderRadius: BorderRadius.circular(99),
            child: _WeatherBadge(place: profile.placeOfBirth),
          ),
        ],
      ),
    );
  }
}

class GreetingBarWeatherChip extends ConsumerWidget {
  final String language;

  const GreetingBarWeatherChip({super.key, required this.language});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = ref.watch(profileProvider).placeOfBirth;
    final weather = ref.watch(_currentWeatherProvider(place));
    final snapshot = weather.valueOrNull;
    final temp = snapshot == null ? '--' : '${snapshot.temperatureC.round()}°';

    return Text(
      temp,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: PanjikaColors.ink,
        fontSize: 10,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _WeatherBadge extends ConsumerWidget {
  final String? place;

  const _WeatherBadge({required this.place});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(_currentWeatherProvider(place));
    final snapshot = weather.valueOrNull;
    final visual = snapshot?.visual ?? WeatherVisual.cloudy;
    final temp = snapshot == null ? '--' : '${snapshot.temperatureC.round()}°C';

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 2, 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedWeatherIcon(visual: visual, size: 33),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              temp,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedWeatherIcon extends StatefulWidget {
  final WeatherVisual visual;
  final double size;

  const AnimatedWeatherIcon({
    super.key,
    required this.visual,
    required this.size,
  });

  @override
  State<AnimatedWeatherIcon> createState() => _AnimatedWeatherIconState();
}

class _AnimatedWeatherIconState extends State<AnimatedWeatherIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _WeatherIconPainter(
              visual: widget.visual,
              progress: _controller.value,
            ),
          );
        },
      ),
    );
  }
}

class _WeatherIconPainter extends CustomPainter {
  final WeatherVisual visual;
  final double progress;

  const _WeatherIconPainter({required this.visual, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 6.28318530718;
    final bob = (1 + _sin(t)) * size.width * .025;
    canvas.save();
    canvas.translate(0, bob);

    switch (visual) {
      case WeatherVisual.sunny:
        _drawSun(canvas, size, t, Offset(size.width * .50, size.height * .50));
      case WeatherVisual.partlyCloudy:
        _drawSun(canvas, size, t, Offset(size.width * .34, size.height * .36));
        _drawCloud(canvas, size, Offset(size.width * .52, size.height * .56));
      case WeatherVisual.cloudy:
      case WeatherVisual.overcast:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .50));
      case WeatherVisual.night:
        _drawMoon(canvas, size, Offset(size.width * .44, size.height * .40));
      case WeatherVisual.nightCloudy:
        _drawMoon(canvas, size, Offset(size.width * .36, size.height * .36));
        _drawCloud(canvas, size, Offset(size.width * .55, size.height * .60));
      case WeatherVisual.fog:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .45));
      case WeatherVisual.drizzle:
      case WeatherVisual.rain:
      case WeatherVisual.heavyRain:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .45));
        _drawRain(canvas, size, t);
      case WeatherVisual.snow:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .45));
      case WeatherVisual.thunderstorm:
        _drawCloud(canvas, size, Offset(size.width * .50, size.height * .45));
        _drawRain(canvas, size, t);
    }

    canvas.restore();
  }

  void _drawSun(Canvas canvas, Size size, double t, Offset center) {
    final radius = size.width * .18;
    final rayPaint = Paint()
      ..color = const Color(0xFFFFD76A).withValues(alpha: .68)
      ..strokeWidth = size.width * .035
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final angle = t * .18 + i * .785398;
      final inner = center + Offset(_cos(angle), _sin(angle)) * radius * 1.35;
      final outer = center + Offset(_cos(angle), _sin(angle)) * radius * 1.82;
      canvas.drawLine(inner, outer, rayPaint);
    }
    final shadow = Paint()
      ..color = const Color(0xFFE88E20).withValues(alpha: .32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center + const Offset(2, 3), radius, shadow);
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
    final radius = size.width * .20;
    canvas.drawCircle(
      center + const Offset(2, 3),
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: .26)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFFE9A6));
    canvas.drawCircle(
      center + Offset(radius * .42, -radius * .16),
      radius * .92,
      Paint()..color = const Color(0xFF23104F),
    );
  }

  void _drawCloud(Canvas canvas, Size size, Offset center) {
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: .22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    final cloudPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFD8E4FF), Color(0xFF9FB5E7)],
      ).createShader(Offset.zero & size);

    final path = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(-size.width * .17, size.height * .03),
          radius: size.width * .16,
        ),
      )
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(-size.width * .02, -size.height * .07),
          radius: size.width * .20,
        ),
      )
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(size.width * .16, size.height * .02),
          radius: size.width * .15,
        ),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            center.dx - size.width * .30,
            center.dy,
            size.width * .62,
            size.height * .19,
          ),
          Radius.circular(size.width * .11),
        ),
      );

    canvas.drawPath(path.shift(const Offset(2, 3)), shadow);
    canvas.drawPath(path, cloudPaint);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .018
        ..color = Colors.white.withValues(alpha: .54),
    );
  }

  void _drawRain(Canvas canvas, Size size, double t) {
    final paint = Paint()
      ..color = const Color(0xFF7DD8FF)
      ..strokeWidth = size.width * .045
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final x = size.width * (.30 + i * .18);
      final phase = ((progress + i * .22) % 1) * size.height * .16;
      final y = size.height * .67 + phase;
      canvas.drawLine(Offset(x, y), Offset(x - size.width * .04, y + 6), paint);
    }
  }

  double _sin(double value) {
    return Offset.fromDirection(value).dy;
  }

  double _cos(double value) {
    return Offset.fromDirection(value).dx;
  }

  @override
  bool shouldRepaint(covariant _WeatherIconPainter oldDelegate) {
    return oldDelegate.visual != visual || oldDelegate.progress != progress;
  }
}
