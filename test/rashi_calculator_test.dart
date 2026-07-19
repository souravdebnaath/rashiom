import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rashiom/features/horoscope/services/rashi_calculator.dart';

void main() {
  test(
    'calculates Sourav Debnath Moon Rashi as Simha for Kolkata birth data',
    () {
      final result = RashiCalculator.calculateMoonRashi(
        dateOfBirth: DateTime(1999, 7, 17),
        timeOfBirth: const TimeOfDay(hour: 18, minute: 0),
        birthTimeUnknown: false,
        placeOfBirth: 'Kolkata, India',
      );

      expect(result.sign.name, 'Leo');
      expect(result.nakshatra, 'Uttara Phalguni');
      expect(result.pada, 1);
    },
  );

  test(
    'verifies Madhyamgram birth data as Simha without approximate fallback',
    () {
      final result = RashiCalculator.verifiedMoonRashiOrNull(
        dateOfBirth: DateTime(1999, 7, 17),
        timeOfBirth: const TimeOfDay(hour: 18, minute: 0),
        birthTimeUnknown: false,
        placeOfBirth: 'Madhyamgram, West Bengal, India',
      );

      expect(result?.sign.name, 'Leo');
      expect(result?.nakshatra, 'Uttara Phalguni');
      expect(result?.pada, 1);
    },
  );
}
