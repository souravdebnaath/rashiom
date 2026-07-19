import 'package:flutter/material.dart';

enum ZodiacElement { fire, earth, air, water }

class ZodiacSign {
  final String name;
  final String nameHindi;
  final String symbol;
  final ZodiacElement element;
  final String rulingPlanet;
  final int startMonth;
  final int startDay;
  final int endMonth;
  final int endDay;
  final String description;
  final String iconAsset;

  const ZodiacSign({
    required this.name,
    required this.nameHindi,
    required this.symbol,
    required this.element,
    required this.rulingPlanet,
    required this.startMonth,
    required this.startDay,
    required this.endMonth,
    required this.endDay,
    required this.description,
    required this.iconAsset,
  });

  bool containsDate(DateTime date) {
    final start = DateTime(date.year, startMonth, startDay);
    final end = DateTime(date.year, endMonth, endDay);
    if (start.isAfter(end)) {
      return date.isAfter(start.subtract(const Duration(days: 1))) ||
          date.isBefore(end.add(const Duration(days: 1)));
    }
    return !date.isBefore(start) && !date.isAfter(end);
  }

  Color get elementColor {
    switch (element) {
      case ZodiacElement.fire:
        return const Color(0xFFEF4444);
      case ZodiacElement.earth:
        return const Color(0xFF10B981);
      case ZodiacElement.air:
        return const Color(0xFFF59E0B);
      case ZodiacElement.water:
        return const Color(0xFF3B82F6);
    }
  }

  IconData get elementIcon {
    switch (element) {
      case ZodiacElement.fire:
        return Icons.local_fire_department;
      case ZodiacElement.earth:
        return Icons.terrain;
      case ZodiacElement.air:
        return Icons.air;
      case ZodiacElement.water:
        return Icons.water_drop;
    }
  }
}
