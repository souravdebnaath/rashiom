/// Solar Bangla date derived from Panchang API sun position at sunrise.
class BengaliSolarCalendar {
  BengaliSolarCalendar._();

  static const _monthBySign = {
    'Aries': 'Boishakh',
    'Taurus': 'Joishtho',
    'Gemini': 'Asharh',
    'Cancer': 'Shrabon',
    'Leo': 'Bhadro',
    'Virgo': 'Ashwin',
    'Libra': 'Kartik',
    'Scorpio': 'Ogrohayon',
    'Sagittarius': 'Poush',
    'Capricorn': 'Magh',
    'Aquarius': 'Falgun',
    'Pisces': 'Choitro',
  };

  static const _previousMonthBySign = {
    'Aries': 'Choitro',
    'Taurus': 'Boishakh',
    'Gemini': 'Joishtho',
    'Cancer': 'Asharh',
    'Leo': 'Shrabon',
    'Virgo': 'Bhadro',
    'Libra': 'Ashwin',
    'Scorpio': 'Kartik',
    'Sagittarius': 'Ogrohayon',
    'Capricorn': 'Poush',
    'Aquarius': 'Magh',
    'Pisces': 'Falgun',
  };

  /// Solar Bangla month + day from API sidereal sun sign/degree at sunrise.
  static ({String monthKey, int day}) fromApiSun({
    required String signName,
    required double degree,
  }) {
    final sign = signName.trim();
    final normalizedDegree = degree.clamp(0.0, 29.999);

    if (normalizedDegree < 1.0) {
      final previousMonth = _previousMonthBySign[sign] ?? 'Asharh';
      final day = (31 + normalizedDegree.ceil()).clamp(1, 32);
      return (monthKey: previousMonth, day: day);
    }

    final monthKey = _monthBySign[sign] ?? 'Asharh';
    final day = switch (sign) {
      'Gemini' => (normalizedDegree / 30 * 31).ceil().clamp(1, 32),
      _ => normalizedDegree.round().clamp(1, 31),
    };

    return (monthKey: monthKey, day: day);
  }

  /// Solar Bangla month key (e.g. Asharh) from a Gregorian date.
  static String monthKeyFromGregorian(DateTime date) {
    final starts = _monthStarts(date);
    var current = starts.first;
    for (final entry in starts) {
      if (!date.isBefore(entry.start)) current = entry;
    }
    return current.month;
  }

  static int solarDayFromGregorian(DateTime date) {
    final monthKey = monthKeyFromGregorian(date);
    final start = _monthStarts(
      date,
    ).firstWhere((entry) => entry.month == monthKey).start;
    return date.difference(start).inDays + 1;
  }

  static List<({String month, DateTime start})> _monthStarts(DateTime date) {
    final adjustedYear = date.isBefore(DateTime(date.year, 4, 15))
        ? date.year - 1
        : date.year;
    return [
      (month: 'Boishakh', start: DateTime(adjustedYear, 4, 15)),
      (month: 'Joishtho', start: DateTime(adjustedYear, 5, 15)),
      (month: 'Asharh', start: DateTime(adjustedYear, 6, 15)),
      (month: 'Shrabon', start: DateTime(adjustedYear, 7, 16)),
      (month: 'Bhadro', start: DateTime(adjustedYear, 8, 17)),
      (month: 'Ashwin', start: DateTime(adjustedYear, 9, 17)),
      (month: 'Kartik', start: DateTime(adjustedYear, 10, 18)),
      (month: 'Ogrohayon', start: DateTime(adjustedYear, 11, 17)),
      (month: 'Poush', start: DateTime(adjustedYear, 12, 17)),
      (month: 'Magh', start: DateTime(adjustedYear + 1, 1, 15)),
      (month: 'Falgun', start: DateTime(adjustedYear + 1, 2, 14)),
      (month: 'Choitro', start: DateTime(adjustedYear + 1, 3, 15)),
    ];
  }
}
