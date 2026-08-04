import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'panjika_fonts.dart';

class AppTextStyles {
  AppTextStyles._();

  static const _base = 'Poppins';

  static String fontFamily = _base;

  static bool get _usesTallIndianScript => fontFamily != _base;

  static TextStyle _style({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    required double height,
  }) {
    final adjustedSize = _usesTallIndianScript && fontSize <= 20
        ? fontSize + 1
        : fontSize;
    final adjustedHeight = _usesTallIndianScript ? height + .08 : height;
    final base = TextStyle(
      fontSize: adjustedSize,
      fontWeight: fontWeight,
      color: color,
      height: adjustedHeight,
    );
    if (fontFamily == 'Poppins') return GoogleFonts.poppins(textStyle: base);
    if (fontFamily == 'Kalpurush') {
      return base.copyWith(fontFamily: PanjikaFonts.kalpurush);
    }
    if (fontFamily == 'Tiro Devanagari Hindi') {
      return GoogleFonts.tiroDevanagariHindi(textStyle: base);
    }
    return base.copyWith(fontFamily: fontFamily);
  }

  static TextStyle heading1({Color? color}) => _style(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: color ?? AppColors.ink,
    height: 1.18,
  );

  static TextStyle heading2({Color? color}) => _style(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: color ?? AppColors.ink,
    height: 1.2,
  );

  static TextStyle heading3({Color? color}) => _style(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color ?? AppColors.ink,
    height: 1.28,
  );

  static TextStyle body({Color? color}) => _style(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: color ?? AppColors.onSurface,
    height: 1.5,
  );

  static TextStyle bodySmall({Color? color}) => _style(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: color ?? AppColors.subtitle,
    height: 1.5,
  );

  static TextStyle caption({Color? color}) => _style(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: color ?? AppColors.subtitle,
    height: 1.4,
  );

  static TextStyle button({Color? color}) => _style(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: color ?? AppColors.onPrimary,
    height: 1.2,
  );

  static TextStyle zodiacName({Color? color}) => _style(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color ?? AppColors.onBackground,
    height: 1.3,
  );

  static TextStyle luckyNumber({Color? color}) => _style(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: color ?? AppColors.primary,
    height: 1.2,
  );

  static TextStyle score({Color? color}) => _style(
    fontSize: 44,
    fontWeight: FontWeight.w800,
    color: color ?? AppColors.accent,
    height: 1.1,
  );
}
