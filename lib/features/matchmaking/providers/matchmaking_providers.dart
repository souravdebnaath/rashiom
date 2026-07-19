import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../horoscope/data/models/zodiac_sign.dart';
import '../../horoscope/data/zodiac_signs.dart';
import '../data/models/compatibility.dart';
import '../data/mock/compatibility_matrix.dart';

final sign1Provider = StateProvider<ZodiacSign>(
  (ref) => zodiacSigns[4],
); // Default: Leo
final sign2Provider = StateProvider<ZodiacSign>(
  (ref) => zodiacSigns[6],
); // Default: Libra

final compatibilityProvider = Provider<Compatibility>((ref) {
  final s1 = ref.watch(sign1Provider);
  final s2 = ref.watch(sign2Provider);
  return getCompatibility(s1, s2);
});
