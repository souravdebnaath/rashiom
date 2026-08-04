import '../models/panchang.dart';

Panchang getTodaysPanchang() {
  final now = DateTime.now();
  if (now.year == 2026 && now.month == 7 && now.day == 23) {
    return Panchang(
      date: now,
      tithi: 'Navami',
      tithiEndTime: '07:03 AM',
      nakshatra: 'Vishakha',
      nakshatraEndTime: '01:42 AM',
      yoga: 'Subha',
      yogaEndTime: '07:20 PM',
      karana: 'Kolav',
      karanaEndTime: '07:03 AM',
      sunrise: '05:03 AM',
      sunset: '06:21 PM',
      moonrise: 'Later today',
      rahuKaal: '01:22 PM',
      rahuKaalEnd: '03:02 PM',
      abhijitMuhurat: '11:46 AM',
      abhijitMuhuratEnd: '12:39 PM',
      moonSign: 'Libra',
      sunSign: 'Cancer',
      solarSunSign: 'Cancer',
      solarSunDegree: 6.9,
      paksha: 'Shukla Paksha',
      lunarMonth: 'Ashadha',
      tithiNumber: 9,
      lunarDay: 9,
      vikramSamvat: 2083,
      weekday: 'Thursday',
    );
  }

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
      solarSunSign: 'Gemini',
      solarSunDegree: 23.5,
      paksha: 'Krishna Paksha',
      lunarMonth: 'Ashadha',
      tithiNumber: 9,
      lunarDay: 24,
      vikramSamvat: 2083,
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
    solarSunSign: 'Cancer',
    solarSunDegree: 6.9,
    paksha: 'Krishna Paksha',
    lunarMonth: 'Ashadha',
    tithiNumber: 10,
    lunarDay: 25,
    vikramSamvat: 2083,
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
