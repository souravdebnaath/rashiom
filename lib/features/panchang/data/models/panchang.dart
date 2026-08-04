class Panchang {
  final DateTime date;
  final String tithi;
  final String tithiEndTime;
  final String nakshatra;
  final String nakshatraEndTime;
  final String yoga;
  final String yogaEndTime;
  final String karana;
  final String karanaEndTime;
  final String sunrise;
  final String sunset;
  final String moonrise;
  final String rahuKaal;
  final String rahuKaalEnd;
  final String abhijitMuhurat;
  final String abhijitMuhuratEnd;
  final String moonSign;
  final String sunSign;
  final String solarSunSign;
  final double solarSunDegree;
  final String paksha;
  final String lunarMonth;
  final int tithiNumber;
  final int lunarDay;
  final int? vikramSamvat;
  final String weekday;

  const Panchang({
    required this.date,
    required this.tithi,
    required this.tithiEndTime,
    required this.nakshatra,
    required this.nakshatraEndTime,
    required this.yoga,
    required this.yogaEndTime,
    required this.karana,
    required this.karanaEndTime,
    required this.sunrise,
    required this.sunset,
    required this.moonrise,
    required this.rahuKaal,
    required this.rahuKaalEnd,
    required this.abhijitMuhurat,
    required this.abhijitMuhuratEnd,
    required this.moonSign,
    required this.sunSign,
    required this.solarSunSign,
    required this.solarSunDegree,
    required this.paksha,
    required this.lunarMonth,
    required this.tithiNumber,
    required this.lunarDay,
    this.vikramSamvat,
    required this.weekday,
  });

  String get formattedDate {
    final months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }
}
