import 'package:flutter/material.dart';

/// Panjika-style palette from reference UI.
class PanjikaColors {
  PanjikaColors._();

  /// Header gradient: light purple top -> deep indigo bottom.
  static const gradientTop = Color(0xFF3C176B);
  static const gradientBottom = Color(0xFF090020);

  static const purple = gradientTop;
  static const purpleDeep = gradientBottom;

  static const headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientTop, gradientBottom],
  );
  static const gold = Color(0xFFFFD700);
  static const green = Color(0xFF008000);
  static const cream = Color(0xFFFFF9C4);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1A1A1A);
  static const muted = Color(0xFF666666);
  static const sundayRed = Color(0xFFD32F2F);
  static const todayYellow = Color(0xFFFFEB3B);
  static const activeOrange = Color(0xFFFF9800);
  static const pageBg = Color(0xFFF2F2F2);
}
