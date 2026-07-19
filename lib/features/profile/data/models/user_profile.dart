import 'package:flutter/material.dart';
import '../../../horoscope/data/models/zodiac_sign.dart';

class UserProfile {
  final String name;
  final String gender;
  final DateTime dateOfBirth;
  final TimeOfDay? timeOfBirth;
  final bool birthTimeUnknown;
  final String? placeOfBirth;
  final String language;
  final bool isOnboardingComplete;
  final bool morningNotification;
  final bool eveningNotification;
  final bool festivalAlerts;
  final bool luckyTimeReminder;
  final ZodiacSign zodiacSign;
  final bool isPremium;
  final bool isDarkMode;

  const UserProfile({
    required this.name,
    this.gender = '',
    required this.dateOfBirth,
    this.timeOfBirth,
    this.birthTimeUnknown = false,
    this.placeOfBirth,
    this.language = 'en',
    this.isOnboardingComplete = false,
    this.morningNotification = true,
    this.eveningNotification = false,
    this.festivalAlerts = true,
    this.luckyTimeReminder = false,
    required this.zodiacSign,
    this.isPremium = false,
    this.isDarkMode = false,
  });

  UserProfile copyWith({
    String? name,
    String? gender,
    DateTime? dateOfBirth,
    TimeOfDay? timeOfBirth,
    bool clearTimeOfBirth = false,
    bool? birthTimeUnknown,
    String? placeOfBirth,
    String? language,
    bool? isOnboardingComplete,
    bool? morningNotification,
    bool? eveningNotification,
    bool? festivalAlerts,
    bool? luckyTimeReminder,
    ZodiacSign? zodiacSign,
    bool? isPremium,
    bool? isDarkMode,
  }) {
    return UserProfile(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      timeOfBirth: clearTimeOfBirth ? null : timeOfBirth ?? this.timeOfBirth,
      birthTimeUnknown: birthTimeUnknown ?? this.birthTimeUnknown,
      placeOfBirth: placeOfBirth ?? this.placeOfBirth,
      language: language ?? this.language,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      morningNotification: morningNotification ?? this.morningNotification,
      eveningNotification: eveningNotification ?? this.eveningNotification,
      festivalAlerts: festivalAlerts ?? this.festivalAlerts,
      luckyTimeReminder: luckyTimeReminder ?? this.luckyTimeReminder,
      zodiacSign: zodiacSign ?? this.zodiacSign,
      isPremium: isPremium ?? this.isPremium,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}
