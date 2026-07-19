import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/widgets/app_shell.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/horoscope/presentation/daily_horoscope_screen.dart';
import 'features/horoscope/presentation/period_horoscope_screen.dart';
import 'features/panchang/presentation/panchang_screen.dart';
import 'features/kundli/presentation/kundli_screen.dart';
import 'features/remedies/presentation/remedies_screen.dart';
import 'features/matchmaking/presentation/matchmaking_screen.dart';
import 'features/calendar/presentation/calendar_screen.dart';
import 'features/notifications/presentation/notification_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/profile/presentation/privacy_policy_screen.dart';
import 'features/premium/presentation/premium_screen.dart';

GoRouter appRouter = buildAppRouter();

void configureAppRouter({List<NavigatorObserver> observers = const []}) {
  appRouter = buildAppRouter(observers: observers);
}

GoRouter buildAppRouter({List<NavigatorObserver> observers = const []}) {
  return GoRouter(
    initialLocation: '/',
    observers: observers,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/horoscope',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DailyHoroscopeScreen()),
            routes: [
              GoRoute(
                path: 'period',
                builder: (context, state) => const PeriodHoroscopeScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/panchang',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PanchangScreen()),
          ),
          GoRoute(
            path: '/matchmaking',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MatchmakingScreen()),
          ),
          GoRoute(
            path: '/kundli',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: KundliScreen()),
          ),
          GoRoute(
            path: '/remedies',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: RemediesScreen()),
          ),
          GoRoute(
            path: '/calendar',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CalendarScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationScreen(),
          ),
          GoRoute(
            path: '/privacy',
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/premium',
        builder: (context, state) => const PremiumScreen(),
      ),
    ],
  );
}
