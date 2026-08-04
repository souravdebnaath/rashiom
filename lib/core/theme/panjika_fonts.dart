import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PanjikaFonts {
  PanjikaFonts._();

  static const kalpurush = 'Kalpurush';

  static TextStyle forLanguage(
    String language, {
    required double size,
    required FontWeight weight,
    double height = 1.1,
    Color? color,
  }) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
    );

    return switch (language) {
      'hi' => GoogleFonts.tiroDevanagariHindi(textStyle: base),
      'bn' => base.copyWith(fontFamily: kalpurush),
      _ => GoogleFonts.poppins(textStyle: base),
    };
  }
}
