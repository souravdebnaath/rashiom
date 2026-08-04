import 'package:intl/intl.dart';

import '../localization/app_localizations.dart';
import '../../features/panchang/data/models/panchang.dart';
import 'bengali_solar_calendar.dart';
import 'bengali_format.dart';
import 'hindi_format.dart';
import 'panchang_terms.dart';

class HinduCalendarFormat {
  HinduCalendarFormat._();

  /// Bengali Bangabda year (Poila Boishakh boundary).
  static int bangabdaYear(DateTime gregorian) {
    final newYear = _poilaBoishakh(gregorian.year);
    return gregorian.isBefore(newYear)
        ? gregorian.year - 594
        : gregorian.year - 593;
  }

  static DateTime _poilaBoishakh(int year) {
    // Poila Boishakh is April 14–15; April 15 covers recent years safely.
    return DateTime(year, 4, 15);
  }

  static int eraYear(Panchang panchang, String language) {
    if (language == 'bn') {
      return bangabdaYear(panchang.date);
    }
    return panchang.vikramSamvat ?? (panchang.date.year + 57);
  }

  /// Small label above the primary date so users know which calendar is shown.
  static String primaryCalendarLabel(String language) {
    return switch (language) {
      'bn' => AppLocalizations.tr('Solar Bangla', language),
      'hi' => AppLocalizations.tr('Vikram Samvat', language),
      _ => AppLocalizations.tr('Lunar Panchang', language),
    };
  }

  /// Bengali: solar Bangla (Benimadhob panjika style). Hindi/English: API lunar date.
  static String primaryDateDayMonth(Panchang panchang, String language) {
    if (language == 'bn') {
      final solar = BengaliSolarCalendar.fromApiSun(
        signName: panchang.solarSunSign,
        degree: panchang.solarSunDegree,
      );
      final month = AppLocalizations.tr(solar.monthKey, language);
      return '${BengaliFormat.toBnDigitsInt(solar.day)} $month';
    }

    final month = AppLocalizations.tr(panchang.lunarMonth, language);
    if (language == 'hi') {
      return '${HindiFormat.toHiDigitsInt(panchang.lunarDay)} $month';
    }
    return '${panchang.lunarDay} $month';
  }

  /// Era year for the primary Hindu date line.
  static String primaryDateYear(Panchang panchang, String language) {
    final year = eraYear(panchang, language);
    if (language == 'bn') {
      return BengaliFormat.toBnDigitsInt(year);
    }
    if (language == 'hi') {
      return HindiFormat.toHiDigitsInt(year);
    }
    return year.toString();
  }

  /// Day + month for the home calendar grid tile (matches header calendar).
  static ({String day, String month}) calendarTileParts(
    Panchang panchang,
    String language,
  ) {
    if (language == 'bn') {
      final solar = BengaliSolarCalendar.fromApiSun(
        signName: panchang.solarSunSign,
        degree: panchang.solarSunDegree,
      );
      return (
        day: BengaliFormat.toBnDigitsInt(solar.day),
        month: AppLocalizations.tr(solar.monthKey, language),
      );
    }

    final month = AppLocalizations.tr(panchang.lunarMonth, language);
    if (language == 'hi') {
      return (
        day: HindiFormat.toHiDigitsInt(panchang.lunarDay),
        month: month,
      );
    }
    return (day: '${panchang.lunarDay}', month: month);
  }

  /// Primary Hindu date line: `০৬ শ্রাবণ ১৪৩৩` / `9 Ashadha 2083`.
  static String primaryDateLine(Panchang panchang, String language) {
    return '${primaryDateDayMonth(panchang, language)} ${primaryDateYear(panchang, language)}';
  }

  /// Calendar screen header: month + era year for the month being viewed.
  static String calendarHeaderLine(DateTime displayMonth, String language) {
    final anchor = DateTime(displayMonth.year, displayMonth.month, 15);
    final monthKey = BengaliSolarCalendar.monthKeyFromGregorian(anchor);
    final monthLabel = AppLocalizations.tr(monthKey, language);
    final year = calendarHeaderYear(anchor, language);
    final yearLabel = switch (language) {
      'bn' => BengaliFormat.toBnDigitsInt(year),
      'hi' => HindiFormat.toHiDigitsInt(year),
      _ => year.toString(),
    };
    return '$monthLabel $yearLabel';
  }

  static int calendarHeaderYear(DateTime date, String language) {
    if (language == 'bn') return bangabdaYear(date);
    final newYear = DateTime(date.year, 3, 22);
    return date.isBefore(newYear) ? date.year + 56 : date.year + 57;
  }

  /// Labeled tithi + nakshatra for the header footer.
  static String panchangSummaryLine(Panchang panchang, String language) {
    final paksha = PanchangTerms.pakshaShort(panchang.paksha, language);
    final tithi = PanchangTerms.tithi(panchang.tithi, language);
    final nakshatra = PanchangTerms.nakshatra(panchang.nakshatra, language);

    if (language == 'en') {
      return '$paksha $tithi • $nakshatra';
    }

    final tithiLabel = AppLocalizations.tr('Tithi', language);
    final nakshatraLabel = AppLocalizations.tr('Nakshatra', language);
    return '$tithiLabel: $paksha $tithi • $nakshatraLabel: $nakshatra';
  }

  /// Gregorian line: `বৃহস্পতিবার, ২৩ জুলাই ২০২৬`.
  static String gregorianLine(
    DateTime date,
    String language, {
    required String weekday,
  }) {
    final weekdayLabel = AppLocalizations.tr(weekday, language);

    if (language == 'bn') {
      final datePart = DateFormat('d MMMM yyyy', 'bn').format(date);
      return '$weekdayLabel, ${BengaliFormat.toBnDigits(datePart)}';
    }
    if (language == 'hi') {
      final datePart = DateFormat('d MMMM yyyy', 'hi').format(date);
      return '$weekdayLabel, ${HindiFormat.toHiDigits(datePart)}';
    }
    return '$weekdayLabel, ${DateFormat('d MMMM yyyy', 'en').format(date)}';
  }

  /// Panjika-style sunrise line: `সূর্যোদয়- ০৫:০৬`.
  static String sunriseLine(String sunrise, String language) {
    return sunTimeLine('Sunrise', sunrise, language);
  }

  /// Panjika-style sunset line: `সূর্যাস্ত- ০৬:২১`.
  static String sunsetLine(String sunset, String language) {
    return sunTimeLine('Sunset', sunset, language);
  }

  static String sunTimeLine(String labelKey, String rawTime, String language) {
    final label = AppLocalizations.tr(labelKey, language);
    final time = formatSunTimeCompact(rawTime, language);
    return '$label- $time';
  }

  static String formatSunTimeCompact(String raw, String language) {
    final text = raw.trim();
    if (text.isEmpty || text == '--') return '--';

    final match24 = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(text);
    if (match24 != null) {
      final hour = match24.group(1)!.padLeft(2, '0');
      final minute = match24.group(2)!;
      final formatted = '$hour:$minute';
      return _localizedDigits(formatted, language);
    }

    final match12 = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(text);
    if (match12 != null) {
      var hour = int.parse(match12.group(1)!);
      final minute = match12.group(2)!;
      final period = match12.group(3)!.toUpperCase();
      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;
      final formatted =
          '${hour.toString().padLeft(2, '0')}:$minute';
      return _localizedDigits(formatted, language);
    }

    return _localizedDigits(text, language);
  }

  static String _localizedDigits(String text, String language) {
    if (language == 'bn') return BengaliFormat.toBnDigits(text);
    if (language == 'hi') return HindiFormat.toHiDigits(text);
    return text;
  }
}
