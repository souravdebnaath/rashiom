import 'zodiac_sign.dart';

class PeriodHoroscope {
  final ZodiacSign sign;
  final String period;
  final String careerPrediction;
  final String lovePrediction;
  final String healthPrediction;
  final String financePrediction;

  const PeriodHoroscope({
    required this.sign,
    required this.period,
    required this.careerPrediction,
    required this.lovePrediction,
    required this.healthPrediction,
    required this.financePrediction,
  });

  PeriodHoroscope copyWith({
    ZodiacSign? sign,
    String? period,
    String? careerPrediction,
    String? lovePrediction,
    String? healthPrediction,
    String? financePrediction,
  }) {
    return PeriodHoroscope(
      sign: sign ?? this.sign,
      period: period ?? this.period,
      careerPrediction: careerPrediction ?? this.careerPrediction,
      lovePrediction: lovePrediction ?? this.lovePrediction,
      healthPrediction: healthPrediction ?? this.healthPrediction,
      financePrediction: financePrediction ?? this.financePrediction,
    );
  }
}
