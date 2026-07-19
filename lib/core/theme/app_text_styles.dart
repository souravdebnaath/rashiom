import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const _base = 'Poppins';

  static String fontFamily = _base;

  static TextStyle _style({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    required double height,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static TextStyle heading1({Color? color}) => _style(
    fontSize: 25,
    fontWeight: FontWeight.w700,
    color: color ?? AppColors.onBackground,
    height: 1.18,
  );

  static TextStyle heading2({Color? color}) => _style(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: color ?? AppColors.onBackground,
    height: 1.2,
  );

  static TextStyle heading3({Color? color}) => _style(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: color ?? AppColors.onBackground,
    height: 1.25,
  );

  static TextStyle body({Color? color}) => _style(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: color ?? AppColors.onSurface,
    height: 1.45,
  );

  static TextStyle bodySmall({Color? color}) => _style(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: color ?? AppColors.subtitle,
    height: 1.45,
  );

  static TextStyle caption({Color? color}) => _style(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: color ?? AppColors.subtitle,
    height: 1.35,
  );

  static TextStyle button({Color? color}) => _style(
    fontSize: 14,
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
