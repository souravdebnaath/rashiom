import '../../../horoscope/data/models/zodiac_sign.dart';
import '../models/compatibility.dart';
import '../../../horoscope/data/zodiac_signs.dart';

Compatibility getCompatibility(ZodiacSign sign1, ZodiacSign sign2) {
  final key1 = '${sign1.name}_${sign2.name}';
  final key2 = '${sign2.name}_${sign1.name}';
  return _compatibilityData[key1] ??
      _compatibilityData[key2] ??
      _compatibilityData['Aries_Aries']!;
}

final Map<String, Compatibility> _compatibilityData = {
  'Aries_Aries': Compatibility(
    sign1: zodiacSigns[0],
    sign2: zodiacSigns[0],
    overallScore: 68,
    loveScore: 72,
    friendshipScore: 70,
    marriageScore: 60,
    strengths: [
      'Shared passion and energy',
      'Mutual understanding of independence',
      'Exciting and adventurous together',
      'Natural leadership dynamic',
    ],
    weaknesses: [
      'Potential for power struggles',
      'Both can be impulsive',
      'May compete rather than cooperate',
      'Need to learn patience with each other',
    ],
    overview:
        'Two Aries together create a fiery, passionate, and dynamic relationship. You understand each other\'s need for independence and adventure. However, both partners have strong personalities, which can lead to clashes. Learning to take turns leading will be key to long-term harmony.',
  ),
  'Aries_Taurus': Compatibility(
    sign1: zodiacSigns[0],
    sign2: zodiacSigns[1],
    overallScore: 55,
    loveScore: 58,
    friendshipScore: 52,
    marriageScore: 50,
    strengths: [
      'Aries brings excitement, Taurus brings stability',
      'Complementary strengths',
      'Passionate physical connection',
      'Both are loyal partners',
    ],
    weaknesses: [
      'Different paces of life',
      'Aries may find Taurus too slow',
      'Taurus may find Aries too reckless',
      'Stubbornness on both sides',
    ],
    overview:
        'Aries and Taurus can create a balanced relationship if they appreciate their differences. Aries brings spontaneity and excitement, while Taurus offers stability and patience. The challenge lies in accepting each other\'s pace. With mutual respect, this can be a complementary and lasting union.',
  ),
  'Aries_Gemini': Compatibility(
    sign1: zodiacSigns[0],
    sign2: zodiacSigns[2],
    overallScore: 85,
    loveScore: 80,
    friendshipScore: 90,
    marriageScore: 82,
    strengths: [
      'Endless fun and adventure together',
      'Intellectual stimulation',
      'Excellent communication',
      'Both love variety and excitement',
    ],
    weaknesses: [
      'May lack emotional depth at times',
      'Both can be inconsistent',
      'Need to work on commitment',
      'Can get distracted easily',
    ],
    overview:
        'Aries and Gemini make a vibrant, exciting pair. Your shared love for adventure and new experiences keeps the relationship fresh. Communication flows naturally, and you genuinely enjoy each other\'s company. To make it last, both partners need to consciously invest in emotional depth and commitment.',
  ),
  'Aries_Cancer': Compatibility(
    sign1: zodiacSigns[0],
    sign2: zodiacSigns[3],
    overallScore: 45,
    loveScore: 48,
    friendshipScore: 42,
    marriageScore: 40,
    strengths: [
      'Aries protects, Cancer nurtures',
      'Deep loyalty when committed',
      'Strong physical chemistry',
      'Both value family deeply',
    ],
    weaknesses: [
      'Emotional disconnect',
      'Aries directness hurts Cancer\'s sensitivity',
      'Different conflict styles',
      'Cancer needs security, Aries needs freedom',
    ],
    overview:
        'Aries and Cancer have fundamentally different approaches to life and love. Aries is direct and action-oriented while Cancer is sensitive and emotionally driven. With effort, Aries can learn gentleness, and Cancer can learn to be more direct. This relationship requires significant compromise from both sides.',
  ),
  'Leo_Aries': Compatibility(
    sign1: zodiacSigns[4],
    sign2: zodiacSigns[0],
    overallScore: 92,
    loveScore: 90,
    friendshipScore: 95,
    marriageScore: 88,
    strengths: [
      'Incredible passion and energy',
      'Mutual admiration and respect',
      'Both love adventure and excitement',
      'Powerful creative partnership',
    ],
    weaknesses: [
      'Both want to be the center of attention',
      'Can be overly dramatic',
      'Ego clashes possible',
      'Need to share the spotlight',
    ],
    overview:
        'Leo and Aries are a match made in fire-sign heaven. The chemistry is electric, the passion is intense, and the mutual admiration is genuine. You inspire each other to be bold and creative. The main challenge is sharing the spotlight — but when you do, you become an unbeatable power couple.',
  ),
  'Leo_Leo': Compatibility(
    sign1: zodiacSigns[4],
    sign2: zodiacSigns[4],
    overallScore: 72,
    loveScore: 75,
    friendshipScore: 68,
    marriageScore: 65,
    strengths: [
      'Incredible mutual understanding',
      'Shared love for luxury and fun',
      'Passionate and romantic',
      'Both generous and warm-hearted',
    ],
    weaknesses: [
      'Competition for attention',
      'Both can be stubborn',
      'Dramatic arguments',
      'Need for external validation',
    ],
    overview:
        'Two Leos together create a glamorous, passionate, and dramatic relationship. You understand each other\'s need for admiration and celebration. The relationship thrives when both partners celebrate each other\'s successes. Learning to take turns in the spotlight transforms this into a royal partnership.',
  ),
  'Leo_Virgo': Compatibility(
    sign1: zodiacSigns[4],
    sign2: zodiacSigns[5],
    overallScore: 58,
    loveScore: 55,
    friendshipScore: 60,
    marriageScore: 55,
    strengths: [
      'Leo inspires, Virgo executes',
      'Complementary skills',
      'Leo brings warmth, Virgo brings care',
      'Strong practical foundation',
    ],
    weaknesses: [
      'Leo finds Virgo critical',
      'Virgo finds Leo extravagant',
      'Different communication styles',
      'Emotional expression gap',
    ],
    overview:
        'Leo and Virgo can create a surprisingly functional partnership. Leo brings creativity and warmth, while Virgo provides practical support and attention to detail. The key is appreciating these differences rather than criticizing them. When they work as a team, they accomplish great things together.',
  ),
  'Leo_Libra': Compatibility(
    sign1: zodiacSigns[4],
    sign2: zodiacSigns[6],
    overallScore: 90,
    loveScore: 92,
    friendshipScore: 85,
    marriageScore: 90,
    strengths: [
      'Natural romantic chemistry',
      'Both love beauty and luxury',
      'Excellent social life together',
      'Mutual admiration and respect',
    ],
    weaknesses: [
      'Libra\'s indecisiveness frustrates Leo',
      'Both can be vain',
      'Need for approval from each other',
      'Conflict avoidance versus drama',
    ],
    overview:
        'Leo and Libra are one of the most romantic pairings in the zodiac. Both signs appreciate beauty, love, and the finer things in life. Libra\'s charm perfectly complements Leo\'s warmth. Together, you create a relationship that is both glamorous and genuinely loving. Communication and decision-making need conscious effort.',
  ),
  'Scorpio_Scorpio': Compatibility(
    sign1: zodiacSigns[7],
    sign2: zodiacSigns[7],
    overallScore: 65,
    loveScore: 75,
    friendshipScore: 55,
    marriageScore: 60,
    strengths: [
      'Intense emotional connection',
      'Deep understanding of each other',
      'Fierce loyalty',
      'Passionate and transformative',
    ],
    weaknesses: [
      'Power struggles',
      'Jealousy and possessiveness',
      'Both hold grudges',
      'Can become too intense',
    ],
    overview:
        'Two Scorpios together create an intensely passionate and transformative relationship. The emotional depth is unmatched, and the loyalty is absolute. However, power dynamics can become challenging. Both must learn to trust completely and release control. When they do, this becomes one of the most powerful bonds possible.',
  ),
  'Scorpio_Pisces': Compatibility(
    sign1: zodiacSigns[7],
    sign2: zodiacSigns[11],
    overallScore: 95,
    loveScore: 96,
    friendshipScore: 90,
    marriageScore: 94,
    strengths: [
      'Deep soul connection',
      'Intuitive understanding',
      'Emotional and spiritual bond',
      'Unconditional support',
    ],
    weaknesses: [
      'Can become too enmeshed',
      'Both avoid practical matters',
      'Emotional overwhelm possible',
      'Need for boundaries',
    ],
    overview:
        'Scorpio and Pisces share one of the deepest connections in the zodiac. This is a soulmate-level bond built on emotional depth, intuitive understanding, and spiritual alignment. Scorpio provides strength and protection, while Pisces offers unconditional love and compassion. Together, you create a love that transcends the ordinary.',
  ),
};
