import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/widgets/app_shell.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/horoscope/presentation/horoscope_setup_screen.dart';
import 'features/horoscope/presentation/period_horoscope_screen.dart';
import 'features/panchang/presentation/panchang_screen.dart';
import 'features/kundli/presentation/kundli_screen.dart';
import 'features/remedies/presentation/remedies_screen.dart';
import 'features/matchmaking/presentation/matchmaking_screen.dart';
import 'features/shorts/presentation/shorts_screen.dart';
import 'features/calendar/presentation/calendar_screen.dart';
import 'features/notifications/presentation/notification_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/profile/presentation/privacy_policy_screen.dart';
import 'features/premium/presentation/premium_screen.dart';
import 'features/weather/presentation/weather_day_screen.dart';
import 'features/weather/presentation/weather_screen.dart';
import 'features/panjika/presentation/age_calculator_screen.dart';
import 'features/panjika/presentation/eclipse_screen.dart';
import 'features/panjika/presentation/holidays_screen.dart';
import 'features/panjika/presentation/shubho_dates_screen.dart';
import 'features/panjika/presentation/puja_screen.dart';
import 'features/panjika/presentation/tithi_list_screen.dart';
import 'features/mantra/presentation/maha_mrityunjaya_screen.dart';
import 'features/live_wallpaper/presentation/live_wallpaper_screen.dart';
import 'features/ai_jyotish/presentation/ai_jyotish_screen.dart';
import 'features/tarot/presentation/know_your_future_screen.dart';
import 'features/splash/presentation/blessing_splash_screen.dart';
import 'features/panjika/data/models/panjika_event_item.dart';

GoRouter appRouter = buildAppRouter();

void configureAppRouter({List<NavigatorObserver> observers = const []}) {
  appRouter = buildAppRouter(observers: observers);
}

GoRouter buildAppRouter({List<NavigatorObserver> observers = const []}) {
  return GoRouter(
    initialLocation: '/splash',
    observers: observers,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const BlessingSplashScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/home-menu',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeMenuScreen()),
          ),
          GoRoute(
            path: '/horoscope',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HoroscopeGateScreen()),
            routes: [
              GoRoute(
                path: 'period',
                builder: (context, state) => const PeriodHoroscopeScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/shorts',
            pageBuilder: (context, state) {
              final initialVideoId = int.tryParse(
                state.uri.queryParameters['video'] ?? '',
              );
              return NoTransitionPage(
                child: ShortsScreen(initialVideoId: initialVideoId),
              );
            },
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
            path: '/ai-jyotish',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AiJyotishScreen()),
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
            path: '/weather',
            builder: (context, state) => const WeatherScreen(),
            routes: [
              GoRoute(
                path: 'day',
                builder: (context, state) {
                  final dayIndex =
                      int.tryParse(state.uri.queryParameters['index'] ?? '') ??
                      0;
                  return WeatherDayScreen(dayIndex: dayIndex);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/privacy',
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
          GoRoute(
            path: '/ekadashi',
            builder: (context, state) =>
                const TithiListScreen(kind: PanjikaTithiKind.ekadashi),
          ),
          GoRoute(
            path: '/amavasya',
            builder: (context, state) =>
                const TithiListScreen(kind: PanjikaTithiKind.amavasya),
          ),
          GoRoute(
            path: '/purnima',
            builder: (context, state) =>
                const TithiListScreen(kind: PanjikaTithiKind.purnima),
          ),
          GoRoute(
            path: '/eclipse',
            builder: (context, state) => const EclipseScreen(),
          ),
          GoRoute(
            path: '/holidays',
            builder: (context, state) => const HolidaysScreen(),
          ),
          GoRoute(
            path: '/age-calculator',
            builder: (context, state) => const AgeCalculatorScreen(),
          ),
          GoRoute(
            path: '/shubho-dates',
            builder: (context, state) => const ShubhoDatesScreen(),
          ),
          GoRoute(
            path: '/puja',
            builder: (context, state) => const PujaScreen(),
          ),
          GoRoute(
            path: '/mantra/maha-mrityunjaya',
            builder: (context, state) => const MahaMrityunjayaScreen(),
          ),
          GoRoute(
            path: '/mantra/hanuman-chalisa',
            builder: (context, state) => const HanumanChalisaScreen(),
          ),
          GoRoute(
            path: '/live-wallpaper',
            builder: (context, state) => const LiveWallpaperScreen(),
          ),
          GoRoute(
            path: '/know-your-future',
            builder: (context, state) => const KnowYourFutureScreen(),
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
