import 'package:flutter/material.dart';

import 'panjika_colors.dart';

class AppColors {
  AppColors._();

  // Panjika-style palette (primary surfaces).
  static const Color primary = PanjikaColors.purple;
  static const Color secondary = PanjikaColors.purpleDeep;
  static const Color accent = PanjikaColors.gold;
  static const Color background = PanjikaColors.purpleDeep;
  static const Color surfaceLight = PanjikaColors.white;
  static const Color cream = PanjikaColors.cream;
  static const Color creamDeep = Color(0xFFFFF3B0);
  static const Color creamCard = PanjikaColors.white;
  static const Color ink = PanjikaColors.ink;
  static const Color mutedInk = PanjikaColors.muted;
  static const Color purpleDeep = PanjikaColors.purpleDeep;
  static const Color purpleMid = Color(0xFF6A1048);
  static const Color purpleGlow = PanjikaColors.purple;
  static const Color royalBlue = PanjikaColors.purple;
  static const Color saffron = PanjikaColors.gold;
  static const Color gold = PanjikaColors.gold;
  static const Color goldLight = Color(0xFFFFE566);
  static const Color champagne = PanjikaColors.cream;
  static const Color rose = Color(0xFFF25B68);
  static const Color mint = PanjikaColors.green;
  static const Color warningSoft = Color(0x33FFB84D);
  static const Color success = Color(0xFF27D17F);
  static const Color error = Color(0xFFF25B68);
  static const Color onPrimary = ink;
  static const Color onBackground = Color(0xFFFFFAF1);
  static const Color onSurface = ink;
  static const Color subtitle = mutedInk;
  static const Color border = Color(0x55D99A24);

  // Dark mode
  static const Color darkBackground = background;
  static const Color darkSurface = surfaceLight;
  static const Color darkAccent = gold;
  static const Color darkPrimary = primary;
  static const Color darkOnBackground = onBackground;
  static const Color darkOnSurface = onSurface;
  static const Color darkSubtitle = subtitle;
  static const Color darkBorder = border;

  // Glassmorphism
  static const Color glassBackground = Color(0xB3FFFFFF);
  static const Color darkGlassBackground = Color(0xD11C0F3F);
  static const Color glassBorder = Color(0x55D99A24);

  // Zodiac element colors
  static const Color fire = Color(0xFFEF4444);
  static const Color earth = Color(0xFF10B981);
  static const Color air = Color(0xFFF59E0B);
  static const Color water = Color(0xFF3B82F6);
}
