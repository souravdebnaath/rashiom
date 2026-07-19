import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

const rashiOmCream = Color(0xFFFFFAF1);
const rashiOmInk = Color(0xFF1D0B42);
const rashiOmGold = Color(0xFFD98A00);
const rashiOmLine = Color(0x33D98A00);
const rashiOmPanel = Color(0xFF17002F);

class RashiOmLogo extends StatelessWidget {
  final double fontSize;
  final bool light;

  const RashiOmLogo({super.key, this.fontSize = 32, this.light = false});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
          color: light ? Colors.white : rashiOmInk,
          fontFamily: AppTextStyles.fontFamily,
        ),
        children: const [
          TextSpan(text: 'Rashi'),
          TextSpan(
            text: 'Om',
            style: TextStyle(color: rashiOmGold),
          ),
        ],
      ),
    );
  }
}

class CreamScaffold extends StatelessWidget {
  final Widget child;

  const CreamScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: rashiOmCream,
      body: SafeArea(child: child),
    );
  }
}

class RashiOmTopBar extends StatelessWidget {
  final bool dark;
  final VoidCallback? onMenu;
  final VoidCallback? onBell;
  final VoidCallback? onBack;
  final VoidCallback? onShare;

  const RashiOmTopBar({
    super.key,
    this.dark = false,
    this.onMenu,
    this.onBell,
    this.onBack,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final color = dark ? Colors.white : rashiOmInk;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack ?? onMenu ?? () {},
            icon: Icon(
              onBack == null ? Icons.menu_rounded : Icons.arrow_back_rounded,
              color: color,
              size: 30,
            ),
          ),
          const Spacer(),
          RashiOmLogo(fontSize: 31, light: dark),
          const Spacer(),
          IconButton(
            onPressed: onShare ?? onBell ?? () {},
            icon: Icon(
              onShare == null
                  ? Icons.notifications_none_rounded
                  : Icons.share_rounded,
              color: color,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}

class OrnateTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool light;

  const OrnateTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : rashiOmInk;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Line(light: light),
            const SizedBox(width: 10),
            if (icon != null) ...[
              Icon(icon, color: rashiOmInk, size: 30),
              const SizedBox(width: 10),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
            const SizedBox(width: 10),
            _Line(light: light),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: light
                  ? Colors.white.withValues(alpha: 0.78)
                  : Colors.black.withValues(alpha: 0.64),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class CreamCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  const CreamCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.50),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: rashiOmLine),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class DarkAstroPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  const DarkAstroPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF26004D), Color(0xFF12002D), Color(0xFF2C0646)],
        ),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.56)),
      ),
      child: child,
    );
  }
}

class MetricCircle extends StatelessWidget {
  final int percent;
  final Color color;
  final double size;

  const MetricCircle({
    super.key,
    required this.percent,
    required this.color,
    this.size = 70,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: percent.clamp(0, 100) / 100,
            strokeWidth: 6,
            backgroundColor: color.withValues(alpha: 0.18),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          Text(
            '$percent%',
            style: TextStyle(
              color: rashiOmInk,
              fontWeight: FontWeight.w900,
              fontSize: size * 0.20,
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final bool light;

  const _Line({required this.light});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 1.5,
      color: light ? AppColors.gold : rashiOmLine,
    );
  }
}
