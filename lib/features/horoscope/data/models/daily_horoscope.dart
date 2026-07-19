import 'zodiac_sign.dart';

class DailyHoroscope {
  final ZodiacSign sign;
  final DateTime date;
  final double rating;
  final String mood;
  final int luckyNumber;
  final String luckyColor;
  final String luckyColorHex;
  final String luckyTime;
  final String advice;
  final String dont;
  final String affirmation;
  final String prediction;

  const DailyHoroscope({
    required this.sign,
    required this.date,
    required this.rating,
    required this.mood,
    required this.luckyNumber,
    required this.luckyColor,
    required this.luckyColorHex,
    required this.luckyTime,
    required this.advice,
    required this.dont,
    required this.affirmation,
    required this.prediction,
  });

  int get starCount => rating.round();

  String get ratingText {
    if (rating >= 4.5) return 'Excellent';
    if (rating >= 3.5) return 'Good';
    if (rating >= 2.5) return 'Average';
    if (rating >= 1.5) return 'Challenging';
    return 'Difficult';
  }
}
