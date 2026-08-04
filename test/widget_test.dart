import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rashiom/core/theme/app_theme.dart';
import 'package:rashiom/features/home/presentation/home_screen.dart';
import 'package:rashiom/features/home/presentation/widgets/daily_horoscope_card.dart';
import 'package:rashiom/features/onboarding/presentation/onboarding_screen.dart';

Future<void> pumpScreen(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(theme: AppTheme.lightForLanguage('en'), home: child),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('renders the RashiOm home experience', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_complete': true,
      'profile_name': 'Rahul',
      'profile_gender': 'Male',
      'profile_language': 'en',
      'profile_place': 'Mumbai, India',
      'profile_dob': DateTime(1995, 8, 5).millisecondsSinceEpoch,
      'profile_birth_hour': 10,
      'profile_birth_minute': 30,
      'profile_zodiac_sign': 'Leo',
    });

    await pumpScreen(tester, const HomeScreen());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.textContaining('Rahul'), findsOneWidget);
    expect(find.byType(DailyHoroscopeCard), findsOneWidget);
  });

  testWidgets('renders onboarding entry screen without crashing', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await pumpScreen(tester, const OnboardingScreen());

    expect(find.text('Get My Daily Horoscope'), findsOneWidget);
    await tester.tap(find.text('Get My Daily Horoscope'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });
}
