/// Language-aware font sizes for panjika header and home grid.
class PanjikaLanguageMetrics {
  PanjikaLanguageMetrics._();

  static bool isCompactLatin(String language) => language == 'en';

  static double headerPrimaryDate(String language) =>
      isCompactLatin(language) ? 36 : 42;

  static double headerPrimaryYear(String language) =>
      isCompactLatin(language) ? 24 : 28;

  static double headerCalendarLabel(String language) =>
      isCompactLatin(language) ? 11 : 12;

  static double headerGregorian(String language) =>
      isCompactLatin(language) ? 16 : 22;

  static double headerPanchang(String language) =>
      isCompactLatin(language) ? 13.5 : 19;

  static double headerSunTime(String language) =>
      isCompactLatin(language) ? 16 : 18;

  static double gridLabel(String language, double circleSize) {
    final scale = isCompactLatin(language) ? 0.145 : 0.17;
    return circleSize * scale;
  }

  static double horoscopeOverlayToday(String language, double circleSize) {
    final scale = isCompactLatin(language) ? 0.13 : 0.17;
    return circleSize * scale;
  }

  static double horoscopeOverlayTitle(String language, double circleSize) {
    final scale = isCompactLatin(language) ? 0.13 : 0.22;
    return circleSize * scale;
  }
}
