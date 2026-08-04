import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/analytics_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (!Platform.isAndroid) return;

  await Firebase.initializeApp();
  await NotificationService().storeRemoteMessage(message);
}

class NotificationService with WidgetsBindingObserver {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<String> _routeOpenController =
      StreamController<String>.broadcast();
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;
  StreamSubscription<RemoteMessage>? _openedMessageSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;
  bool _initialized = false;
  static const _notificationStoreKey = 'rashiom_notification_inbox';
  static const _fcmTokenStoreKey = 'rashiom_fcm_token';
  static const _subscribedLanguageTopicKey = 'rashiom_fcm_language_topic';
  static const _subscribedRashiTopicKey = 'rashiom_fcm_rashi_topic';
  static const _subscribedAllUsersTopicKey = 'rashiom_fcm_all_users_topic';
  static const _lastPushOpenCandidateKey = 'rashiom_last_push_open_candidate';
  static const _pushChannelId = 'firebase_push';
  static const _pushChannelName = 'Firebase Push';
  static const _pushChannelDescription = 'Firebase cloud messages';

  bool get _supportsFirebaseMessaging => Platform.isAndroid;
  Stream<String> get routeOpenStream => _routeOpenController.stream;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@drawable/notification',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        final route = _routeFromPayload(response.payload);
        if (route != null) {
          _routeOpenController.add(route);
          unawaited(
            AnalyticsService.instance.logEvent(
              'notification_open',
              parameters: {
                'route': route,
                'open_source': 'local_notification_tap',
              },
            ),
          );
        }
      },
    );
    WidgetsBinding.instance.addObserver(this);
    await _createAndroidChannels();
    await _initializeFirebaseMessaging();
    _initialized = true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_logRecentPushOpenFallback());
    }
  }

  Future<bool> requestPermissions() async {
    await initialize();
    final androidGranted = await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    final iosGranted = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    var firebaseGranted = true;
    if (_supportsFirebaseMessaging) {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      firebaseGranted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    }

    return (androidGranted ?? iosGranted ?? true) && firebaseGranted;
  }

  Future<String?> fcmToken() async {
    if (!_supportsFirebaseMessaging) return null;
    await initialize();

    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_fcmTokenStoreKey, token);
      await _syncTopicsFromPrefs(prefs);
    }
    return token;
  }

  Future<void> syncUserTopics({
    required String language,
    required String rashi,
  }) async {
    if (!_supportsFirebaseMessaging) return;
    await initialize();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_language', language);
    await prefs.setString('profile_zodiac_sign', rashi);
    await _syncTopicsFromPrefs(prefs);
  }

  Future<void> showMorningHoroscope({
    required String sign,
    required String prediction,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('morning_notification') ?? true;
    if (!enabled) return;

    const androidDetails = AndroidNotificationDetails(
      'morning_horoscope',
      'Morning Horoscope',
      channelDescription: 'Daily horoscope notification',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      0,
      'Good Morning, $sign!',
      prediction.length > 100
          ? '${prediction.substring(0, 100)}...'
          : prediction,
      details,
      payload: jsonEncode({
        'route': '/horoscope',
        'campaign': 'daily_rashifal',
      }),
    );
    await _storeNotification(
      title: 'Good Morning, $sign!',
      body: prediction,
      type: 'horoscope',
      route: '/horoscope',
      data: {'campaign': 'daily_rashifal'},
    );
  }

  Future<void> showEveningReflection() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('evening_notification') ?? false;
    if (!enabled) return;

    const androidDetails = AndroidNotificationDetails(
      'evening_reflection',
      'Evening Reflection',
      channelDescription: 'Evening reflection reminder',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      1,
      'Evening Reflection',
      'Take a moment to reflect on your day. What are you grateful for?',
      details,
      payload: jsonEncode({'route': '/ai-jyotish', 'campaign': 'reflection'}),
    );
    await _storeNotification(
      title: 'Evening Reflection',
      body: 'Take a moment to reflect on your day. What are you grateful for?',
      type: 'reflection',
      route: '/ai-jyotish',
      data: {'campaign': 'reflection'},
    );
  }

  Future<void> showFestivalAlert({required String festival}) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('festival_alerts') ?? true;
    if (!enabled) return;

    const androidDetails = AndroidNotificationDetails(
      'festival_alerts',
      'Festival Alerts',
      channelDescription: 'Upcoming festival notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      2,
      'Upcoming Festival',
      '$festival is coming soon! Check the festival calendar for details.',
      details,
      payload: jsonEncode({'route': '/puja', 'campaign': 'festival_alert'}),
    );
    await _storeNotification(
      title: 'Upcoming Festival',
      body:
          '$festival is coming soon! Check the festival calendar for details.',
      type: 'festival',
      route: '/puja',
      data: {'campaign': 'festival_alert'},
    );
  }

  Future<void> showLuckyTimeReminder(String luckyTime) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('lucky_time_reminder') ?? false;
    if (!enabled) return;

    const androidDetails = AndroidNotificationDetails(
      'lucky_time',
      'Lucky Time Reminder',
      channelDescription: 'Your lucky time reminder',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      3,
      'Your Lucky Time Starts Now!',
      'Make the most of this auspicious period: $luckyTime',
      details,
      payload: jsonEncode({'route': '/', 'campaign': 'lucky_time'}),
    );
    await _storeNotification(
      title: 'Your Lucky Time Starts Now!',
      body: 'Make the most of this auspicious period: $luckyTime',
      type: 'lucky_time',
      route: '/',
      data: {'campaign': 'lucky_time'},
    );
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> storeRemoteMessage(RemoteMessage message) async {
    final content = _messageContent(message);
    if (content == null) return;

    await _logPushEvent('notification_received', message);
    await _storeOpenCandidate(message);
    await _storeNotification(
      title: content.title,
      body: content.body,
      type: 'push',
      route: _routeFromData(message.data),
      data: Map<String, dynamic>.from(message.data),
    );
  }

  Future<List<StoredNotification>> storedNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notificationStoreKey);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                StoredNotification.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> clearStoredNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notificationStoreKey);
  }

  Future<void> _storeNotification({
    required String title,
    required String body,
    required String type,
    String? route,
    Map<String, dynamic> data = const {},
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await storedNotifications();
    final next = [
      StoredNotification(
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
        route: route,
        data: data,
      ),
      ...current,
    ].take(50).map((item) => item.toJson()).toList();
    await prefs.setString(_notificationStoreKey, jsonEncode(next));
  }

  Future<void> _createAndroidChannels() async {
    const channel = AndroidNotificationChannel(
      _pushChannelId,
      _pushChannelName,
      description: _pushChannelDescription,
      importance: Importance.high,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  Future<void> _initializeFirebaseMessaging() async {
    if (!_supportsFirebaseMessaging) return;

    await FirebaseMessaging.instance.setAutoInitEnabled(true);
    await _storeFcmToken();
    await _syncTopicsFromPrefs(await SharedPreferences.getInstance());

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      await storeRemoteMessage(initialMessage);
      await _logPushEvent('notification_open', initialMessage);
    }

    _foregroundMessageSubscription ??= FirebaseMessaging.onMessage.listen((
      message,
    ) async {
      await _showRemoteMessage(message);
    });

    _openedMessageSubscription ??= FirebaseMessaging.onMessageOpenedApp.listen((
      message,
    ) async {
      await storeRemoteMessage(message);
      await _logPushEvent('notification_open', message);
      final route = _routeFromData(message.data);
      if (route != null) _routeOpenController.add(route);
    });

    _tokenRefreshSubscription ??= FirebaseMessaging.instance.onTokenRefresh
        .listen(_saveFcmToken);
  }

  Future<void> _storeFcmToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) await _saveFcmToken(token);
  }

  Future<void> _saveFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fcmTokenStoreKey, token);
    await _syncTopicsFromPrefs(prefs);
  }

  Future<void> _syncTopicsFromPrefs(SharedPreferences prefs) async {
    final language = prefs.getString('profile_language') ?? 'en';
    final rashi = prefs.getString('profile_zodiac_sign') ?? '';

    await _syncTopic(
      prefs: prefs,
      storeKey: _subscribedAllUsersTopicKey,
      nextTopic: 'all_users',
    );
    await _syncTopic(
      prefs: prefs,
      storeKey: _subscribedLanguageTopicKey,
      nextTopic: 'lang_${_topicPart(language)}',
    );
    if (rashi.trim().isNotEmpty) {
      await _syncTopic(
        prefs: prefs,
        storeKey: _subscribedRashiTopicKey,
        nextTopic: 'rashi_${_topicPart(rashi)}',
      );
    }
  }

  Future<void> _syncTopic({
    required SharedPreferences prefs,
    required String storeKey,
    required String nextTopic,
  }) async {
    final previousTopic = prefs.getString(storeKey);
    if (previousTopic == nextTopic) return;

    if (previousTopic != null && previousTopic.isNotEmpty) {
      await FirebaseMessaging.instance.unsubscribeFromTopic(previousTopic);
    }
    await FirebaseMessaging.instance.subscribeToTopic(nextTopic);
    await prefs.setString(storeKey, nextTopic);
  }

  String _topicPart(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_.~%-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  Future<void> _showRemoteMessage(RemoteMessage message) async {
    final content = _messageContent(message);
    if (content == null) return;

    final androidDetails = AndroidNotificationDetails(
      _pushChannelId,
      _pushChannelName,
      channelDescription: _pushChannelDescription,
      icon: '@drawable/notification',
      importance: Importance.max,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(content.body),
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.recommendation,
      ticker: content.title,
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
      content.title,
      content.body,
      details,
      payload: jsonEncode(message.data),
    );
    await _logPushEvent('notification_foreground_impression', message);
    await storeRemoteMessage(message);
  }

  Future<void> _logPushEvent(String eventName, RemoteMessage message) {
    return AnalyticsService.instance.logEvent(
      eventName,
      parameters: {
        'campaign': message.data['campaign']?.toString() ?? '',
        'campaign_id': message.data['campaignId']?.toString() ?? '',
        'language': message.data['language']?.toString() ?? '',
        'topic': message.from ?? '',
        'route': message.data['route']?.toString() ?? '',
        'message_id': message.messageId ?? '',
      },
    );
  }

  String? _routeFromPayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        return _routeFromData(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      return _normalizeRoute(payload);
    }
    return null;
  }

  String? _routeFromData(Map<String, dynamic> data) {
    final directRoute = data['route']?.toString();
    final deepLink =
        data['deep_link']?.toString() ?? data['deeplink']?.toString();
    final screen = data['screen']?.toString();
    final campaign =
        data['campaign']?.toString() ?? data['campaign_id']?.toString();
    return _normalizeRoute(directRoute) ??
        _normalizeRoute(deepLink) ??
        _routeForScreen(screen) ??
        _routeForCampaign(campaign);
  }

  String? _normalizeRoute(String? value) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (raw.startsWith('/')) return raw;
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    if (uri.scheme == 'rashiom') {
      final target = uri.host.isNotEmpty
          ? uri.host
          : (uri.pathSegments.isEmpty ? null : uri.pathSegments.first);
      return _routeForScreen(target);
    }
    return null;
  }

  String? _routeForCampaign(String? value) {
    final key = _topicPart(value ?? '');
    if (key.isEmpty) return null;
    if (key.contains('rashifal') || key.contains('horoscope')) {
      return '/horoscope';
    }
    if (key.contains('panchang') || key.contains('calendar')) {
      return '/panchang';
    }
    if (key.contains('weather')) return '/weather';
    if (key.contains('festival') || key.contains('puja')) return '/puja';
    if (key.contains('purnima')) return '/purnima';
    if (key.contains('amavasya')) return '/amavasya';
    if (key.contains('ekadashi')) return '/ekadashi';
    if (key.contains('kund')) return '/kundli';
    if (key.contains('match')) return '/matchmaking';
    if (key.contains('wallpaper')) return '/live-wallpaper';
    if (key.contains('future') || key.contains('tarot')) {
      return '/know-your-future';
    }
    if (key.contains('video') || key.contains('short')) return '/shorts';
    if (key.contains('hanuman')) return '/mantra/hanuman-chalisa';
    if (key.contains('mahamrityunjaya')) return '/mantra/maha-mrityunjaya';
    return null;
  }

  String? _routeForScreen(String? value) {
    final key = _topicPart(value ?? '');
    if (key.isEmpty) return null;
    const exact = {
      'home': '/',
      'rashifal': '/horoscope',
      'daily_horoscope': '/horoscope',
      'horoscope': '/horoscope',
      'panchang': '/panchang',
      'calendar': '/calendar',
      'weather': '/weather',
      'puja': '/puja',
      'festival': '/puja',
      'purnima': '/purnima',
      'amavasya': '/amavasya',
      'ekadashi': '/ekadashi',
      'kundli': '/kundli',
      'kundali': '/kundli',
      'matchmaking': '/matchmaking',
      'love_match': '/matchmaking',
      'kaaldrishti': '/ai-jyotish',
      'live_wallpaper': '/live-wallpaper',
      'know_your_future': '/know-your-future',
      'future_cards': '/know-your-future',
      'shorts': '/shorts',
      'video': '/shorts',
      'hanuman_chalisa': '/mantra/hanuman-chalisa',
      'mahamrityunjaya_mantra': '/mantra/maha-mrityunjaya',
    };
    return exact[key] ?? _routeForCampaign(key);
  }

  _RemoteMessageContent? _messageContent(RemoteMessage message) {
    final title = message.notification?.title?.trim().isNotEmpty == true
        ? message.notification!.title!.trim()
        : message.data['title']?.toString().trim();
    final body = message.notification?.body?.trim().isNotEmpty == true
        ? message.notification!.body!.trim()
        : message.data['body']?.toString().trim();

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return null;
    }

    return _RemoteMessageContent(
      title: title == null || title.isEmpty ? 'RashiOm' : title,
      body: body ?? '',
    );
  }

  Future<void> _storeOpenCandidate(RemoteMessage message) async {
    if ((message.data['campaign']?.toString() ?? '').isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _lastPushOpenCandidateKey,
      jsonEncode({
        'storedAt': DateTime.now().toUtc().toIso8601String(),
        'opened': false,
        'data': message.data,
        'from': message.from,
        'messageId': message.messageId,
      }),
    );
  }

  Future<void> _logRecentPushOpenFallback() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastPushOpenCandidateKey);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['opened'] == true) return;
      final storedAt = DateTime.tryParse(decoded['storedAt']?.toString() ?? '');
      if (storedAt == null) return;
      final age = DateTime.now().toUtc().difference(storedAt);
      if (age.isNegative || age > const Duration(minutes: 15)) return;

      final data = decoded['data'] is Map
          ? Map<String, dynamic>.from(decoded['data'] as Map)
          : <String, dynamic>{};
      await AnalyticsService.instance.logEvent(
        'notification_open',
        parameters: {
          'campaign': data['campaign']?.toString() ?? '',
          'campaign_id': data['campaignId']?.toString() ?? '',
          'language': data['language']?.toString() ?? '',
          'topic': decoded['from']?.toString() ?? '',
          'route': data['route']?.toString() ?? '',
          'message_id': decoded['messageId']?.toString() ?? '',
          'open_source': 'resume_fallback',
        },
      );
      decoded['opened'] = true;
      await prefs.setString(_lastPushOpenCandidateKey, jsonEncode(decoded));
    } catch (_) {
      await prefs.remove(_lastPushOpenCandidateKey);
    }
  }
}

class _RemoteMessageContent {
  final String title;
  final String body;

  const _RemoteMessageContent({required this.title, required this.body});
}

class StoredNotification {
  final String title;
  final String body;
  final String type;
  final DateTime createdAt;
  final String? route;
  final Map<String, dynamic> data;

  const StoredNotification({
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.route,
    this.data = const {},
  });

  factory StoredNotification.fromJson(Map<String, dynamic> json) {
    return StoredNotification(
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      type: json['type']?.toString() ?? 'notification',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      route: json['route']?.toString(),
      data: json['data'] is Map
          ? Map<String, dynamic>.from(json['data'] as Map)
          : const {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      if (route != null && route!.isNotEmpty) 'route': route,
      if (data.isNotEmpty) 'data': data,
    };
  }
}
