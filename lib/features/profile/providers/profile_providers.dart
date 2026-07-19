import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../data/models/user_profile.dart';
import '../../horoscope/data/zodiac_signs.dart';
import '../../horoscope/services/rashi_calculator.dart';
import '../../notifications/services/notification_service.dart';

class ProfileNotifier extends StateNotifier<UserProfile> {
  ProfileNotifier()
    : super(
        UserProfile(
          name: '',
          dateOfBirth: DateTime(2000),
          zodiacSign: getZodiacSignByName('Aries'),
        ),
      ) {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingComplete = prefs.getBool('onboarding_complete') ?? false;
    final name = prefs.getString('profile_name') ?? '';
    final gender = prefs.getString('profile_gender') ?? '';
    final language = prefs.getString('profile_language') ?? 'en';
    final place = prefs.getString('profile_place');
    final dobMillis = prefs.getInt('profile_dob');
    final birthTimeUnknown =
        prefs.getBool('profile_birth_time_unknown') ?? false;
    final hour = prefs.getInt('profile_birth_hour');
    final minute = prefs.getInt('profile_birth_minute');
    final signName = prefs.getString('profile_zodiac_sign');
    final darkMode = prefs.getBool('dark_mode') ?? false;
    final morningNotif = prefs.getBool('morning_notification') ?? true;
    final eveningNotif = prefs.getBool('evening_notification') ?? false;
    final festivalAlerts = prefs.getBool('festival_alerts') ?? true;
    final luckyTimeReminder = prefs.getBool('lucky_time_reminder') ?? false;
    final isPremium = prefs.getBool('is_premium') ?? false;

    final dob = dobMillis == null
        ? DateTime(2000)
        : DateTime.fromMillisecondsSinceEpoch(dobMillis);

    final timeOfBirth = birthTimeUnknown || hour == null || minute == null
        ? null
        : TimeOfDay(hour: hour, minute: minute);
    final calculatedRashi = await _calculateMoonRashi(
      dateOfBirth: dob,
      timeOfBirth: timeOfBirth,
      birthTimeUnknown: birthTimeUnknown,
      placeOfBirth: place ?? '',
    );
    final savedSign = signName == null ? null : getZodiacSignByName(signName);
    final zodiacSign = calculatedRashi.method.startsWith('FreeAstrologyAPI')
        ? calculatedRashi.sign
        : savedSign ?? calculatedRashi.sign;
    if (signName != zodiacSign.name) {
      await prefs.setString('profile_zodiac_sign', zodiacSign.name);
    }

    state = state.copyWith(
      name: name,
      gender: gender,
      language: language,
      dateOfBirth: dob,
      timeOfBirth: timeOfBirth,
      birthTimeUnknown: birthTimeUnknown,
      placeOfBirth: place,
      zodiacSign: zodiacSign,
      isOnboardingComplete: onboardingComplete,
      isDarkMode: darkMode,
      morningNotification: morningNotif,
      eveningNotification: eveningNotif,
      festivalAlerts: festivalAlerts,
      luckyTimeReminder: luckyTimeReminder,
      isPremium: isPremium,
    );
  }

  Future<void> updateName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', name);
    state = state.copyWith(name: name);
  }

  Future<void> updateProfile({
    required String name,
    required String gender,
    required DateTime dateOfBirth,
    required TimeOfDay? timeOfBirth,
    required bool birthTimeUnknown,
    required String placeOfBirth,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final calculatedRashi = await _calculateMoonRashi(
      dateOfBirth: dateOfBirth,
      timeOfBirth: timeOfBirth,
      birthTimeUnknown: birthTimeUnknown,
      placeOfBirth: placeOfBirth,
    );
    await prefs.setString('profile_name', name);
    await prefs.setString('profile_gender', gender);
    await prefs.setInt('profile_dob', dateOfBirth.millisecondsSinceEpoch);
    await prefs.setBool('profile_birth_time_unknown', birthTimeUnknown);
    if (timeOfBirth == null || birthTimeUnknown) {
      await prefs.remove('profile_birth_hour');
      await prefs.remove('profile_birth_minute');
    } else {
      await prefs.setInt('profile_birth_hour', timeOfBirth.hour);
      await prefs.setInt('profile_birth_minute', timeOfBirth.minute);
    }
    await prefs.setString('profile_place', placeOfBirth);
    await prefs.setString('profile_zodiac_sign', calculatedRashi.sign.name);
    state = state.copyWith(
      name: name,
      gender: gender,
      dateOfBirth: dateOfBirth,
      timeOfBirth: birthTimeUnknown ? null : timeOfBirth,
      clearTimeOfBirth: birthTimeUnknown || timeOfBirth == null,
      birthTimeUnknown: birthTimeUnknown,
      placeOfBirth: placeOfBirth,
      zodiacSign: calculatedRashi.sign,
    );
  }

  Future<void> updateLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_language', language);
    state = state.copyWith(language: language);
    await NotificationService().syncUserTopics(
      language: language,
      rashi: state.zodiacSign.name,
    );
  }

  Future<void> completeOnboarding({
    required String language,
    required String name,
    required String gender,
    required DateTime dateOfBirth,
    required TimeOfDay? timeOfBirth,
    required bool birthTimeUnknown,
    required String placeOfBirth,
    required String zodiacSignName,
    bool morningNotification = true,
    bool eveningNotification = false,
    bool festivalAlerts = true,
    bool luckyTimeReminder = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final calculatedRashi = await _calculateMoonRashi(
      dateOfBirth: dateOfBirth,
      timeOfBirth: timeOfBirth,
      birthTimeUnknown: birthTimeUnknown,
      placeOfBirth: placeOfBirth,
    );
    final sign = calculatedRashi.method.startsWith('FreeAstrologyAPI')
        ? calculatedRashi.sign
        : getZodiacSignByName(zodiacSignName);
    await prefs.setBool('onboarding_complete', true);
    await prefs.setString('profile_language', language);
    await prefs.setString('profile_name', name);
    await prefs.setString('profile_gender', gender);
    await prefs.setInt('profile_dob', dateOfBirth.millisecondsSinceEpoch);
    await prefs.setBool('profile_birth_time_unknown', birthTimeUnknown);
    if (timeOfBirth == null || birthTimeUnknown) {
      await prefs.remove('profile_birth_hour');
      await prefs.remove('profile_birth_minute');
    } else {
      await prefs.setInt('profile_birth_hour', timeOfBirth.hour);
      await prefs.setInt('profile_birth_minute', timeOfBirth.minute);
    }
    await prefs.setString('profile_place', placeOfBirth);
    await prefs.setString('profile_zodiac_sign', sign.name);
    await prefs.setBool('morning_notification', morningNotification);
    await prefs.setBool('evening_notification', eveningNotification);
    await prefs.setBool('festival_alerts', festivalAlerts);
    await prefs.setBool('lucky_time_reminder', luckyTimeReminder);

    state = UserProfile(
      language: language,
      name: name,
      gender: gender,
      dateOfBirth: dateOfBirth,
      timeOfBirth: birthTimeUnknown ? null : timeOfBirth,
      birthTimeUnknown: birthTimeUnknown,
      placeOfBirth: placeOfBirth,
      zodiacSign: sign,
      isOnboardingComplete: true,
      isDarkMode: state.isDarkMode,
      isPremium: state.isPremium,
      morningNotification: morningNotification,
      eveningNotification: eveningNotification,
      festivalAlerts: festivalAlerts,
      luckyTimeReminder: luckyTimeReminder,
    );
    await NotificationService().syncUserTopics(
      language: language,
      rashi: sign.name,
    );
  }

  Future<void> updateDateOfBirth(DateTime dob) async {
    final prefs = await SharedPreferences.getInstance();
    final sign = (await _calculateMoonRashi(
      dateOfBirth: dob,
      timeOfBirth: state.timeOfBirth,
      birthTimeUnknown: state.birthTimeUnknown,
      placeOfBirth: state.placeOfBirth ?? '',
    )).sign;
    await prefs.setInt('profile_dob', dob.millisecondsSinceEpoch);
    await prefs.setString('profile_zodiac_sign', sign.name);
    state = state.copyWith(dateOfBirth: dob, zodiacSign: sign);
    await NotificationService().syncUserTopics(
      language: state.language,
      rashi: sign.name,
    );
  }

  Future<void> updateTimeOfBirth(TimeOfDay? tob, {bool unknown = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('profile_birth_time_unknown', unknown);
    if (tob == null || unknown) {
      await prefs.remove('profile_birth_hour');
      await prefs.remove('profile_birth_minute');
      state = state.copyWith(clearTimeOfBirth: true, birthTimeUnknown: unknown);
      return;
    }
    await prefs.setInt('profile_birth_hour', tob.hour);
    await prefs.setInt('profile_birth_minute', tob.minute);
    state = state.copyWith(timeOfBirth: tob, birthTimeUnknown: false);
  }

  Future<void> updatePlaceOfBirth(String place) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_place', place);
    state = state.copyWith(placeOfBirth: place);
  }

  Future<void> updateZodiacSign(String signName) async {
    final prefs = await SharedPreferences.getInstance();
    final sign = getZodiacSignByName(signName);
    await prefs.setString('profile_zodiac_sign', sign.name);
    state = state.copyWith(zodiacSign: sign);
    await NotificationService().syncUserTopics(
      language: state.language,
      rashi: sign.name,
    );
  }

  Future<void> toggleMorningNotification(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('morning_notification', value);
    state = state.copyWith(morningNotification: value);
  }

  Future<void> toggleEveningNotification(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('evening_notification', value);
    state = state.copyWith(eveningNotification: value);
  }

  Future<void> toggleFestivalAlerts(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('festival_alerts', value);
    state = state.copyWith(festivalAlerts: value);
  }

  Future<void> toggleLuckyTimeReminder(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lucky_time_reminder', value);
    state = state.copyWith(luckyTimeReminder: value);
  }

  Future<void> toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    state = state.copyWith(isDarkMode: value);
  }

  Future<void> setPremium(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_premium', value);
    state = state.copyWith(isPremium: value);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', false);
    await prefs.remove('profile_name');
    await prefs.remove('profile_gender');
    await prefs.remove('profile_dob');
    await prefs.remove('profile_birth_time_unknown');
    await prefs.remove('profile_birth_hour');
    await prefs.remove('profile_birth_minute');
    await prefs.remove('profile_place');
    await prefs.remove('profile_zodiac_sign');
    state = UserProfile(
      name: '',
      dateOfBirth: DateTime(2000),
      zodiacSign: getZodiacSignByName('Aries'),
      language: state.language,
      isOnboardingComplete: false,
      morningNotification: state.morningNotification,
      eveningNotification: state.eveningNotification,
      festivalAlerts: state.festivalAlerts,
      luckyTimeReminder: state.luckyTimeReminder,
    );
  }

  Future<RashiCalculationResult> _calculateMoonRashi({
    required DateTime dateOfBirth,
    required TimeOfDay? timeOfBirth,
    required bool birthTimeUnknown,
    required String placeOfBirth,
  }) async {
    try {
      final sign = await FreeAstrologyApiService.instance.fetchMoonRashi(
        dateOfBirth: dateOfBirth,
        timeOfBirth: timeOfBirth,
        birthTimeUnknown: birthTimeUnknown,
        placeOfBirth: placeOfBirth,
      );
      return RashiCalculationResult(
        sign: sign,
        method: 'FreeAstrologyAPI planets: Lahiri ayanamsha, Moon current_sign',
      );
    } catch (_) {
      return RashiCalculator.calculateMoonRashi(
        dateOfBirth: dateOfBirth,
        timeOfBirth: timeOfBirth,
        birthTimeUnknown: birthTimeUnknown,
        placeOfBirth: placeOfBirth,
      );
    }
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, UserProfile>((
  ref,
) {
  return ProfileNotifier();
});

final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(profileProvider).isDarkMode;
});
