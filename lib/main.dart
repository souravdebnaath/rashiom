import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'core/localization/app_localizations.dart';
import 'core/services/ad_service.dart';
import 'core/services/analytics_service.dart';
import 'core/services/in_app_update_service.dart';
import 'core/theme/app_theme.dart';
import 'app_router.dart';
import 'features/notifications/services/notification_service.dart';
import 'features/profile/providers/profile_providers.dart';

bool _crashlyticsReady = false;

Future<void> main() async {
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await _initializeFirebase();
      configureAppRouter(observers: _firebaseNavigatorObservers());
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);

      final notificationService = NotificationService();
      await notificationService.initialize();
      await MobileAds.instance.initialize();
      AdService.instance.warmUp();

      runApp(const ProviderScope(child: RashiOmApp()));
    },
    (error, stackTrace) {
      if (_crashlyticsReady) {
        FirebaseCrashlytics.instance.recordError(
          error,
          stackTrace,
          fatal: true,
        );
      }
    },
  );
}

Future<void> _initializeFirebase() async {
  if (!Platform.isAndroid) return;

  await Firebase.initializeApp();
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  _crashlyticsReady = true;

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
    return true;
  };

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
}

List<NavigatorObserver> _firebaseNavigatorObservers() {
  if (!Platform.isAndroid) return const [];
  return [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)];
}

class RashiOmApp extends ConsumerStatefulWidget {
  const RashiOmApp({super.key});

  @override
  ConsumerState<RashiOmApp> createState() => _RashiOmAppState();
}

class _RashiOmAppState extends ConsumerState<RashiOmApp>
    with WidgetsBindingObserver {
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  Timer? _heartbeatTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startActiveSession();
      unawaited(_checkForFlexibleUpdate());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startActiveSession();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _heartbeatTimer?.cancel();
      _heartbeatTimer = null;
    }
  }

  void _startActiveSession() {
    if (_heartbeatTimer != null) return;
    _trackActivity('session_start');
    _trackActivity('app_heartbeat');
    _heartbeatTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _trackActivity('app_heartbeat'),
    );
  }

  void _trackActivity(String eventName) {
    final profile = ref.read(profileProvider);
    AnalyticsService.instance.logEvent(
      eventName,
      parameters: {
        'language': profile.language,
        'rashi': profile.zodiacSign.name,
      },
    );
  }

  Future<void> _checkForFlexibleUpdate() async {
    final ready = await InAppUpdateService.instance.downloadFlexibleUpdate();
    if (!ready || !mounted) return;
    _scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Update downloaded and ready to install.'),
          duration: const Duration(days: 1),
          action: SnackBarAction(
            label: 'Restart',
            onPressed: InAppUpdateService.instance.completeFlexibleUpdate,
          ),
        ),
      );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartbeatTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);

    return MaterialApp.router(
      title: 'RashiOm',
      scaffoldMessengerKey: _scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightForLanguage(profile.language),
      darkTheme: AppTheme.darkForLanguage(profile.language),
      themeMode: profile.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: AppLocalizations.localeFor(profile.language),
      supportedLocales: AppLocalizations.supportedLanguageCodes
          .map((code) => Locale(code))
          .toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      routerConfig: appRouter,
    );
  }
}
