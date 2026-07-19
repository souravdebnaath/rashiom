import '../../../horoscope/data/models/zodiac_sign.dart';

class Compatibility {
  final ZodiacSign sign1;
  final ZodiacSign sign2;
  final int overallScore;
  final int loveScore;
  final int friendshipScore;
  final int marriageScore;
  final int communicationScore;
  final int trustScore;
  final List<String> strengths;
  final List<String> weaknesses;
  final String overview;
  final String? recommendation;

  const Compatibility({
    required this.sign1,
    required this.sign2,
    required this.overallScore,
    required this.loveScore,
    required this.friendshipScore,
    required this.marriageScore,
    this.communicationScore = 80,
    this.trustScore = 85,
    required this.strengths,
    required this.weaknesses,
    required this.overview,
    this.recommendation,
  });

  String get scoreLabel {
    if (recommendation != null && recommendation!.isNotEmpty) {
      return recommendation!;
    }
    if (overallScore >= 80) return 'Excellent Match';
    if (overallScore >= 65) return 'Great Match';
    if (overallScore >= 50) return 'Good Match';
    if (overallScore >= 35) return 'Average Match';
    return 'Challenging Match';
  }
}
