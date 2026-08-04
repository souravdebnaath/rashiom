import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../features/calendar/data/models/festival.dart';
import '../theme/app_colors.dart';

class CosmicBackground extends StatelessWidget {
  final Widget child;
  final bool dark;

  const CosmicBackground({super.key, required this.child, this.dark = false});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0xFF08051E),
            Color(0xFF120A32),
            Color(0xFF1B0D3E),
            Color(0xFF24104F),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -90,
            child: _CosmicGlow(
              size: 260,
              colors: [
                AppColors.purpleGlow.withValues(alpha: 0.28),
                Colors.transparent,
              ],
            ),
          ),
          Positioned(
            top: 170,
            left: -130,
            child: _CosmicGlow(
              size: 310,
              colors: [
                AppColors.primary.withValues(alpha: 0.18),
                Colors.transparent,
              ],
            ),
          ),
          Positioned(
            bottom: -150,
            right: -120,
            child: _CosmicGlow(
              size: 360,
              colors: [
                AppColors.gold.withValues(alpha: 0.12),
                Colors.transparent,
              ],
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: StarDustPainter(color: AppColors.gold, opacity: 0.14),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: ConstellationPainter(
                color: AppColors.gold.withValues(alpha: 0.24),
              ),
            ),
          ),
          Positioned(
            right: -88,
            top: 76,
            child: CustomPaint(
              size: const Size.square(210),
              painter: MandalaWatermarkPainter(
                color: AppColors.gold.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class PurpleCosmicPanel extends StatelessWidget {
  final Widget child;
  final double height;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const PurpleCosmicPanel({
    super.key,
    required this.child,
    this.height = 152,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final panel = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF120A32),
              Color(0xFF24104F),
              Color(0xFF3A1A55),
              Color(0xFF120A32),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.13),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.32),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.gold.withValues(alpha: 0.62),
            width: 1.15,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -55,
              top: -42,
              child: _CosmicGlow(
                size: 150,
                colors: [
                  AppColors.gold.withValues(alpha: 0.18),
                  Colors.transparent,
                ],
              ),
            ),
            Positioned(
              left: -44,
              bottom: -58,
              child: _CosmicGlow(
                size: 170,
                colors: [
                  AppColors.primary.withValues(alpha: 0.18),
                  Colors.transparent,
                ],
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: MandalaWatermarkPainter(
                  color: AppColors.gold.withValues(alpha: 0.055),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: StarDustPainter(
                  color: AppColors.champagne,
                  opacity: 0.13,
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
    if (onTap == null) return panel;
    return GestureDetector(onTap: onTap, child: panel);
  }
}

class _CosmicGlow extends StatelessWidget {
  final double size;
  final List<Color> colors;

  const _CosmicGlow({required this.size, required this.colors});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}

class ZodiacWheelArt extends StatelessWidget {
  final double size;
  final Color baseColor;
  final Color lineColor;
  final Color symbolColor;
  final bool filled;

  const ZodiacWheelArt({
    super.key,
    this.size = 132,
    this.baseColor = AppColors.primary,
    this.lineColor = AppColors.gold,
    this.symbolColor = AppColors.gold,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: ZodiacWheelPainter(
          baseColor: baseColor,
          lineColor: lineColor,
          symbolColor: symbolColor,
          filled: filled,
        ),
      ),
    );
  }
}

class RashiIcon extends StatelessWidget {
  final String symbol;
  final String? assetPath;
  final double size;
  final bool filled;
  final Color foreground;

  const RashiIcon({
    super.key,
    required this.symbol,
    this.assetPath,
    this.size = 82,
    this.filled = true,
    this.foreground = AppColors.gold,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: filled
            ? const RadialGradient(
                colors: [Color(0xFF5B208F), Color(0xFF250A4B)],
              )
            : null,
        color: filled ? null : AppColors.surfaceLight,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.78)),
        boxShadow: filled
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.26),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: StarDustPainter(
              color: filled ? Colors.white : AppColors.gold,
              opacity: filled ? 0.2 : 0.12,
            ),
          ),
          if (assetPath != null)
            assetPath!.toLowerCase().endsWith('.svg')
                ? SvgPicture.asset(
                    assetPath!,
                    width: size * 0.72,
                    height: size * 0.72,
                    colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
                  )
                : Image.asset(
                    assetPath!,
                    width: size * 0.86,
                    height: size * 0.86,
                    fit: BoxFit.contain,
                  )
          else
            Text(
              symbol,
              style: TextStyle(
                color: foreground,
                fontSize: size * 0.5,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
        ],
      ),
    );
  }
}

class LeoArt extends StatelessWidget {
  final double size;
  final String symbol;
  final String? assetPath;

  const LeoArt({super.key, this.size = 82, this.symbol = '♌', this.assetPath});

  @override
  Widget build(BuildContext context) {
    return RashiIcon(symbol: symbol, assetPath: assetPath, size: size);
  }
}

class TempleSilhouette extends StatelessWidget {
  final double height;
  final bool dark;

  const TempleSilhouette({super.key, this.height = 132, this.dark = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: TemplePainter(dark: dark)),
    );
  }
}

class FestivalImage extends StatelessWidget {
  final IconData icon;
  final double size;

  const FestivalImage({super.key, required this.icon, this.size = 62});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE7B0), Color(0xFFB86A20), Color(0xFF3B1848)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: StarDustPainter(color: Colors.white, opacity: 0.18),
            ),
          ),
          Icon(icon, color: Colors.white, size: size * 0.5),
        ],
      ),
    );
  }
}

class FestivalGlyph extends StatelessWidget {
  final String name;
  final FestivalType type;
  final double size;
  final bool framed;
  final bool useNetworkImage;

  const FestivalGlyph({
    super.key,
    required this.name,
    required this.type,
    this.size = 58,
    this.framed = false,
    this.useNetworkImage = true,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = FestivalImageUrls.urlFor(name);
    final style = _styleFor(name, type);
    final glyph = Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: style.colors),
        boxShadow: framed
            ? [
                BoxShadow(
                  color: style.colors.first.withValues(alpha: 0.24),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (useNetworkImage && imageUrl.isNotEmpty)
            Positioned.fill(
              child: Transform.scale(
                scale: 1.12,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _FestivalIconFallback(style: style, size: size),
                ),
              ),
            )
          else ...[
            Positioned.fill(
              child: CustomPaint(
                painter: StarDustPainter(color: Colors.white, opacity: 0.16),
              ),
            ),
            Icon(style.icon, color: style.iconColor, size: size * 0.52),
          ],
        ],
      ),
    );

    if (!framed) return glyph;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.006),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.12),
          width: 0.6,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.gold.withValues(alpha: 0.16),
            AppColors.purpleGlow.withValues(alpha: 0.34),
          ],
        ),
      ),
      child: glyph,
    );
  }

  _FestivalGlyphStyle _styleFor(String name, FestivalType type) {
    final lower = name.toLowerCase();
    if (lower.contains('rath')) {
      return const _FestivalGlyphStyle(Icons.temple_hindu_rounded, [
        Color(0xFFFFE1A6),
        Color(0xFFFF7A45),
        Color(0xFF6D1B3B),
      ], AppColors.background);
    }
    if (lower.contains('diwali') || lower.contains('dhanteras')) {
      return const _FestivalGlyphStyle(Icons.local_fire_department_rounded, [
        Color(0xFFFFF4B8),
        Color(0xFFFFB84D),
        Color(0xFF7A2E00),
      ], AppColors.background);
    }
    if (lower.contains('ganesh')) {
      return const _FestivalGlyphStyle(Icons.spa_rounded, [
        Color(0xFFFFE0A8),
        Color(0xFFFF8A3D),
        Color(0xFF5A1B4F),
      ], AppColors.background);
    }
    if (lower.contains('shiv')) {
      return const _FestivalGlyphStyle(Icons.water_drop_rounded, [
        Color(0xFFDDEBFF),
        Color(0xFF8A5CFF),
        Color(0xFF120A32),
      ], Colors.white);
    }
    if (lower.contains('holi')) {
      return const _FestivalGlyphStyle(Icons.palette_rounded, [
        Color(0xFFFF7AC8),
        Color(0xFF8A5CFF),
        Color(0xFFFFB84D),
      ], Colors.white);
    }
    if (lower.contains('purnima')) {
      return const _FestivalGlyphStyle(Icons.brightness_5_rounded, [
        Color(0xFFFFFFFF),
        Color(0xFFF7E7B5),
        Color(0xFF8A5CFF),
      ], AppColors.background);
    }
    if (type == FestivalType.eclipse ||
        lower.contains('eclipse') ||
        lower.contains('grahan')) {
      final isSolar = lower.contains('solar') || lower.contains('surya');
      return _FestivalGlyphStyle(
        isSolar ? Icons.brightness_6_rounded : Icons.dark_mode_rounded,
        const [Color(0xFFDDD5FF), Color(0xFF44306F), Color(0xFF08051E)],
        Colors.white,
      );
    }
    if (type == FestivalType.holiday ||
        lower.contains('holiday') ||
        lower.contains('jayanti')) {
      return const _FestivalGlyphStyle(Icons.event_available_rounded, [
        Color(0xFFFFF4B8),
        Color(0xFFFFB84D),
        Color(0xFF2D6A4F),
      ], AppColors.background);
    }
    if (lower.contains('ekadashi') || type == FestivalType.fasting) {
      return const _FestivalGlyphStyle(Icons.self_improvement_rounded, [
        Color(0xFFE8FFF4),
        Color(0xFF27D17F),
        Color(0xFF120A32),
      ], AppColors.background);
    }
    if (type == FestivalType.amavasya) {
      return const _FestivalGlyphStyle(Icons.nightlight_round, [
        Color(0xFFB9A7D9),
        Color(0xFF24104F),
        Color(0xFF08051E),
      ], Colors.white);
    }
    return const _FestivalGlyphStyle(Icons.temple_hindu_rounded, [
      Color(0xFFFFF4B8),
      Color(0xFFFFB84D),
      Color(0xFF3A1A55),
    ], AppColors.background);
  }
}

class _FestivalIconFallback extends StatelessWidget {
  final _FestivalGlyphStyle style;
  final double size;

  const _FestivalIconFallback({required this.style, required this.size});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: style.colors),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: StarDustPainter(color: Colors.white, opacity: 0.16),
            ),
          ),
          Icon(style.icon, color: style.iconColor, size: size * 0.52),
        ],
      ),
    );
  }
}

class FestivalImageUrls {
  FestivalImageUrls._();

  static const baseUrl = String.fromEnvironment(
    'FESTIVAL_IMAGE_BASE_URL',
    defaultValue: 'https://pub-6728f6140fe34f09bd13dfaf7c230e5e.r2.dev/v2',
  );

  static String urlFor(String name) {
    if (baseUrl.isEmpty) return '';
    final trimmed = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$trimmed/${slugFor(name)}.png';
  }

  static String slugFor(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }
}

class _FestivalGlyphStyle {
  final IconData icon;
  final List<Color> colors;
  final Color iconColor;

  const _FestivalGlyphStyle(this.icon, this.colors, this.iconColor);
}

class StarDustPainter extends CustomPainter {
  final Color color;
  final double opacity;

  const StarDustPainter({required this.color, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: opacity);
    for (var i = 0; i < 56; i++) {
      final x = ((i * 47) % 101) / 101 * size.width;
      final y = ((i * 31) % 89) / 89 * size.height;
      final radius = i % 11 == 0 ? 1.8 : (i % 4 == 0 ? 1.15 : 0.7);
      canvas.drawCircle(Offset(x, y), radius, paint);
      if (i % 13 == 0) {
        canvas.drawLine(Offset(x - 4, y), Offset(x + 4, y), paint);
        canvas.drawLine(Offset(x, y - 4), Offset(x, y + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant StarDustPainter oldDelegate) {
    return color != oldDelegate.color || opacity != oldDelegate.opacity;
  }
}

class ConstellationPainter extends CustomPainter {
  final Color color;

  const ConstellationPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final dotPaint = Paint()..color = color.withValues(alpha: 0.9);

    final groups = [
      [
        Offset(size.width * 0.08, size.height * 0.09),
        Offset(size.width * 0.17, size.height * 0.12),
        Offset(size.width * 0.23, size.height * 0.08),
        Offset(size.width * 0.29, size.height * 0.16),
      ],
      [
        Offset(size.width * 0.72, size.height * 0.26),
        Offset(size.width * 0.8, size.height * 0.22),
        Offset(size.width * 0.88, size.height * 0.29),
      ],
      [
        Offset(size.width * 0.12, size.height * 0.58),
        Offset(size.width * 0.2, size.height * 0.52),
        Offset(size.width * 0.28, size.height * 0.61),
      ],
    ];

    for (final group in groups) {
      for (var i = 0; i < group.length - 1; i++) {
        canvas.drawLine(group[i], group[i + 1], linePaint);
      }
      for (final point in group) {
        canvas.drawCircle(point, 2.1, dotPaint);
        canvas.drawCircle(point, 5.4, linePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ConstellationPainter oldDelegate) =>
      color != oldDelegate.color;
}

class MandalaWatermarkPainter extends CustomPainter {
  final Color color;

  const MandalaWatermarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.42;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius * 0.72, paint);
    canvas.drawCircle(center, radius * 0.42, paint);

    for (var i = 0; i < 24; i++) {
      final angle = i * math.pi / 12;
      final outer = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      final inner = Offset(
        center.dx + math.cos(angle + math.pi / 24) * radius * 0.74,
        center.dy + math.sin(angle + math.pi / 24) * radius * 0.74,
      );
      canvas.drawLine(inner, outer, paint);
      canvas.drawCircle(outer, radius * 0.035, paint);
    }
  }

  @override
  bool shouldRepaint(covariant MandalaWatermarkPainter oldDelegate) =>
      color != oldDelegate.color;
}

class ZodiacWheelPainter extends CustomPainter {
  final Color baseColor;
  final Color lineColor;
  final Color symbolColor;
  final bool filled;

  const ZodiacWheelPainter({
    required this.baseColor,
    required this.lineColor,
    required this.symbolColor,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 3;
    if (filled) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [baseColor.withValues(alpha: 0.84), AppColors.purpleDeep],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    final line = Paint()
      ..color = lineColor.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, line);
    canvas.drawCircle(center, radius * 0.72, line);
    canvas.drawCircle(center, radius * 0.34, line);

    for (var i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + i * math.pi / 6;
      final start = Offset(
        center.dx + math.cos(angle) * radius * 0.34,
        center.dy + math.sin(angle) * radius * 0.34,
      );
      final end = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      canvas.drawLine(start, end, line);
    }

    canvas.drawCircle(
      center,
      radius * 0.2,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFF3BA), Color(0xFFE49D29)],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 0.22)),
    );

    const symbols = [
      '♈',
      '♉',
      '♊',
      '♋',
      '♌',
      '♍',
      '♎',
      '♏',
      '♐',
      '♑',
      '♒',
      '♓',
    ];
    for (var i = 0; i < symbols.length; i++) {
      final angle = -math.pi / 2 + (i + 0.5) * math.pi / 6;
      final p = Offset(
        center.dx + math.cos(angle) * radius * 0.84,
        center.dy + math.sin(angle) * radius * 0.84,
      );
      final textPainter = TextPainter(
        text: TextSpan(
          text: symbols[i],
          style: TextStyle(
            color: symbolColor,
            fontSize: radius * 0.2,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        p - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ZodiacWheelPainter oldDelegate) {
    return baseColor != oldDelegate.baseColor ||
        lineColor != oldDelegate.lineColor ||
        symbolColor != oldDelegate.symbolColor ||
        filled != oldDelegate.filled;
  }
}

class TemplePainter extends CustomPainter {
  final bool dark;

  const TemplePainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (dark ? AppColors.purpleDeep : AppColors.primary).withValues(
        alpha: dark ? 0.88 : 0.22,
      );
    final mountain = Path()
      ..moveTo(0, size.height * 0.64)
      ..lineTo(size.width * 0.22, size.height * 0.34)
      ..lineTo(size.width * 0.43, size.height * 0.62)
      ..lineTo(size.width * 0.64, size.height * 0.28)
      ..lineTo(size.width, size.height * 0.62)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      mountain,
      paint..color = paint.color.withValues(alpha: dark ? 0.36 : 0.12),
    );

    final baseY = size.height * 0.78;
    final temple = Paint()
      ..color = dark
          ? const Color(0xFF1C0B3E)
          : AppColors.primary.withValues(alpha: 0.5);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.3,
        baseY,
        size.width * 0.4,
        size.height * 0.1,
      ),
      temple,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.37,
        baseY - size.height * 0.13,
        size.width * 0.26,
        size.height * 0.13,
      ),
      temple,
    );
    final dome = Path()
      ..moveTo(size.width * 0.32, baseY - size.height * 0.12)
      ..quadraticBezierTo(
        size.width * 0.5,
        baseY - size.height * 0.37,
        size.width * 0.68,
        baseY - size.height * 0.12,
      )
      ..close();
    canvas.drawPath(dome, temple);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.48,
        baseY - size.height * 0.44,
        size.width * 0.04,
        size.height * 0.14,
      ),
      temple,
    );
    canvas.drawCircle(
      Offset(size.width * 0.5, baseY - size.height * 0.46),
      3,
      Paint()..color = AppColors.gold,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, baseY + 8),
        width: size.width * 0.15,
        height: size.height * 0.18,
      ),
      Paint()..color = dark ? const Color(0xFF090118) : AppColors.background,
    );
  }

  @override
  bool shouldRepaint(covariant TemplePainter oldDelegate) =>
      dark != oldDelegate.dark;
}
