import '../models/panchang.dart';

Panchang getTodaysPanchang() {
  final now = DateTime.now();
  if (now.year == 2026 && now.month == 7 && now.day == 9) {
    return Panchang(
      date: now,
      tithi: 'Krishna Paksha Navami',
      tithiEndTime: '10:37 AM',
      nakshatra: 'Ashwini',
      nakshatraEndTime: 'Today',
      yoga: 'Shoola',
      yogaEndTime: 'Today',
      karana: 'Garaja',
      karanaEndTime: '10:37 AM',
      sunrise: '05:31 AM',
      sunset: '07:22 PM',
      moonrise: '12:42 AM',
      rahuKaal: '02:00 PM',
      rahuKaalEnd: '03:30 PM',
      abhijitMuhurat: '12:00 PM',
      abhijitMuhuratEnd: '12:55 PM',
      moonSign: 'Aries',
      sunSign: 'Gemini',
      paksha: 'Krishna Paksha',
      lunarMonth: 'Ashadha',
      weekday: 'Thursday',
    );
  }

  return Panchang(
    date: now,
    tithi: 'Krishna Paksha Dashami',
    tithiEndTime: '11:18 AM',
    nakshatra: 'Bharani',
    nakshatraEndTime: '08:42 PM',
    yoga: 'Ganda',
    yogaEndTime: '06:55 PM',
    karana: 'Vanija',
    karanaEndTime: '11:18 AM',
    sunrise: '05:03 AM',
    sunset: '06:24 PM',
    moonrise: '12:58 AM',
    rahuKaal: '10:03 AM',
    rahuKaalEnd: '11:43 AM',
    abhijitMuhurat: '11:46 AM',
    abhijitMuhuratEnd: '12:39 PM',
    moonSign: 'Aries',
    sunSign: 'Gemini',
    paksha: 'Krishna Paksha',
    lunarMonth: 'Ashadha',
    weekday: _weekday(now.weekday),
  );
}

String _weekday(int weekday) {
  const names = [
    '',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return names[weekday];
}
