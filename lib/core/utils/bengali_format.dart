import 'package:intl/intl.dart';

class BengaliFormat {
  BengaliFormat._();

  static const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

  static String toBnDigits(String value) {
    return value.replaceAllMapped(RegExp(r'[0-9]'), (match) {
      return _bnDigits[int.parse(match.group(0)!)];
    });
  }

  static String toBnDigitsInt(int value) => toBnDigits('$value');

  static String formatDate(DateTime date, {String locale = 'bn'}) {
    final pattern = locale == 'bn' ? 'd MMMM yyyy, EEEE' : 'd MMMM yyyy, EEEE';
    final formatted = DateFormat(pattern, locale).format(date);
    return locale == 'bn' ? toBnDigits(formatted) : formatted;
  }

  static String formatShortDate(DateTime date, {String locale = 'bn'}) {
    final formatted = DateFormat('d MMMM yyyy', locale).format(date);
    return locale == 'bn' ? toBnDigits(formatted) : formatted;
  }

  static String formatGregorianShort(DateTime date) {
    return DateFormat('d MMM').format(date);
  }

  static String formatTime(String time12h) {
    return toBnDigits(time12h);
  }

  /// Formats API clock values (24h or 12h) for display.
  static String formatApiTime(String raw, {String locale = 'en'}) {
    final text = raw.trim();
    if (text.isEmpty || text == '--') return '--';

    final match12 = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(text);
    if (match12 != null) {
      final hour = int.parse(match12.group(1)!);
      final minute = match12.group(2)!;
      final period = match12.group(3)!.toUpperCase();
      final formatted =
          '${hour.toString().padLeft(2, '0')}:$minute $period';
      return locale == 'bn' ? toBnDigits(formatted) : formatted;
    }

    final match24 = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(text);
    if (match24 == null) {
      return locale == 'bn' ? toBnDigits(text) : text;
    }

    var hour = int.parse(match24.group(1)!);
    final minute = match24.group(2)!;
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    final formatted =
        '${hour.toString().padLeft(2, '0')}:$minute $period';
    return locale == 'bn' ? toBnDigits(formatted) : formatted;
  }

  static String weekdayBn(DateTime date) {
    const days = [
      'রবিবার',
      'সোমবার',
      'মঙ্গলবার',
      'বুধবার',
      'বৃহস্পতিবার',
      'শুক্রবার',
      'শনিবার',
    ];
    return days[date.weekday % 7];
  }

  static const weekdayShortBn = [
    'রবি',
    'সোম',
    'মঙ্গল',
    'বুধ',
    'বৃহ',
    'শুক্র',
    'শনি',
  ];

  static String lunarHeader(String lunarMonth, int day, {String locale = 'bn'}) {
    final dayText = locale == 'bn' ? toBnDigitsInt(day) : '$day';
    if (locale == 'bn') {
      return '$dayText $lunarMonth';
    }
    return '$lunarMonth $dayText';
  }
}
