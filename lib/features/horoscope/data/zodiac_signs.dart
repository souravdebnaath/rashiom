import 'models/zodiac_sign.dart';

final List<ZodiacSign> zodiacSigns = [
  const ZodiacSign(
    name: 'Aries',
    nameHindi: 'मेष',
    symbol: '♈',
    element: ZodiacElement.fire,
    rulingPlanet: 'Mars',
    startMonth: 4,
    startDay: 14,
    endMonth: 5,
    endDay: 14,
    description:
        'Aries are bold, ambitious, and natural-born leaders. They thrive on challenges and are always ready to take initiative.',
    iconAsset: 'assets/zodiac/ARIES.png',
  ),
  const ZodiacSign(
    name: 'Taurus',
    nameHindi: 'वृषभ',
    symbol: '♉',
    element: ZodiacElement.earth,
    rulingPlanet: 'Venus',
    startMonth: 5,
    startDay: 15,
    endMonth: 6,
    endDay: 14,
    description:
        'Taurus are reliable, patient, and devoted. They appreciate the finer things in life and value stability above all.',
    iconAsset: 'assets/zodiac/TAURUS.png',
  ),
  const ZodiacSign(
    name: 'Gemini',
    nameHindi: 'मिथुन',
    symbol: '♊',
    element: ZodiacElement.air,
    rulingPlanet: 'Mercury',
    startMonth: 6,
    startDay: 15,
    endMonth: 7,
    endDay: 15,
    description:
        'Geminis are curious, adaptable, and quick-witted. They love to learn, communicate, and explore new ideas.',
    iconAsset: 'assets/zodiac/GEMINI.png',
  ),
  const ZodiacSign(
    name: 'Cancer',
    nameHindi: 'कर्क',
    symbol: '♋',
    element: ZodiacElement.water,
    rulingPlanet: 'Moon',
    startMonth: 7,
    startDay: 16,
    endMonth: 8,
    endDay: 16,
    description:
        'Cancerians are nurturing, intuitive, and deeply emotional. They value home and family above everything.',
    iconAsset: 'assets/zodiac/CANCER.png',
  ),
  const ZodiacSign(
    name: 'Leo',
    nameHindi: 'सिंह',
    symbol: '♌',
    element: ZodiacElement.fire,
    rulingPlanet: 'Sun',
    startMonth: 8,
    startDay: 17,
    endMonth: 9,
    endDay: 16,
    description:
        'Leos are confident, generous, and charismatic. They naturally draw attention and lead with passion and creativity.',
    iconAsset: 'assets/zodiac/LEO.png',
  ),
  const ZodiacSign(
    name: 'Virgo',
    nameHindi: 'कन्या',
    symbol: '♍',
    element: ZodiacElement.earth,
    rulingPlanet: 'Mercury',
    startMonth: 9,
    startDay: 17,
    endMonth: 10,
    endDay: 17,
    description:
        'Virgos are analytical, practical, and meticulous. They strive for perfection in everything they do.',
    iconAsset: 'assets/zodiac/VIRGO.png',
  ),
  const ZodiacSign(
    name: 'Libra',
    nameHindi: 'तुला',
    symbol: '♎',
    element: ZodiacElement.air,
    rulingPlanet: 'Venus',
    startMonth: 10,
    startDay: 18,
    endMonth: 11,
    endDay: 16,
    description:
        'Libras are diplomatic, charming, and fair-minded. They seek balance and harmony in all aspects of life.',
    iconAsset: 'assets/zodiac/LIBRA.png',
  ),
  const ZodiacSign(
    name: 'Scorpio',
    nameHindi: 'वृश्चिक',
    symbol: '♏',
    element: ZodiacElement.water,
    rulingPlanet: 'Mars',
    startMonth: 11,
    startDay: 17,
    endMonth: 12,
    endDay: 15,
    description:
        'Scorpios are passionate, determined, and mysterious. They feel deeply and are fiercely loyal to those they love.',
    iconAsset: 'assets/zodiac/SCORPIO.png',
  ),
  const ZodiacSign(
    name: 'Sagittarius',
    nameHindi: 'धनु',
    symbol: '♐',
    element: ZodiacElement.fire,
    rulingPlanet: 'Jupiter',
    startMonth: 12,
    startDay: 16,
    endMonth: 1,
    endDay: 14,
    description:
        'Sagittarians are adventurous, optimistic, and philosophical. They seek freedom and love exploring new horizons.',
    iconAsset: 'assets/zodiac/SAGITTARIUS.png',
  ),
  const ZodiacSign(
    name: 'Capricorn',
    nameHindi: 'मकर',
    symbol: '♑',
    element: ZodiacElement.earth,
    rulingPlanet: 'Saturn',
    startMonth: 1,
    startDay: 15,
    endMonth: 2,
    endDay: 12,
    description:
        'Capricorns are disciplined, ambitious, and practical. They work tirelessly to achieve their goals.',
    iconAsset: 'assets/zodiac/CAPRICORN.png',
  ),
  const ZodiacSign(
    name: 'Aquarius',
    nameHindi: 'कुम्भ',
    symbol: '♒',
    element: ZodiacElement.air,
    rulingPlanet: 'Saturn',
    startMonth: 2,
    startDay: 13,
    endMonth: 3,
    endDay: 14,
    description:
        'Aquarians are innovative, independent, and humanitarian. They think differently and care deeply about society.',
    iconAsset: 'assets/zodiac/AQUARIUS.png',
  ),
  const ZodiacSign(
    name: 'Pisces',
    nameHindi: 'मीन',
    symbol: '♓',
    element: ZodiacElement.water,
    rulingPlanet: 'Jupiter',
    startMonth: 3,
    startDay: 15,
    endMonth: 4,
    endDay: 13,
    description:
        'Pisceans are compassionate, artistic, and intuitive. They are deeply connected to their emotions and spirituality.',
    iconAsset: 'assets/zodiac/PISCES.png',
  ),
];

ZodiacSign getSiderealSolarRashiByDate(DateTime date) {
  for (final sign in zodiacSigns) {
    if (sign.containsDate(date)) return sign;
  }
  return zodiacSigns.first;
}

ZodiacSign getZodiacSignByName(String name) {
  return zodiacSigns.firstWhere(
    (s) => s.name.toLowerCase() == name.toLowerCase(),
    orElse: () => zodiacSigns.first,
  );
}
