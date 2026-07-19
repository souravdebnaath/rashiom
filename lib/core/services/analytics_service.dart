import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AnalyticsService {
  AnalyticsService._();

  static final instance = AnalyticsService._();

  static const _trackUrl = String.fromEnvironment(
    'RASHIOM_ANALYTICS_TRACK_URL',
    defaultValue:
        'https://rpbioyifbsoumuwojxgp.supabase.co/functions/v1/analytics-track',
  );
  static const _clientSecret = String.fromEnvironment(
    'RASHIOM_ANALYTICS_CLIENT_SECRET',
  );
  static const _installIdKey = 'rashiom_analytics_install_id';

  final http.Client _client = http.Client();

  Future<void> logEvent(
    String name, {
    Map<String, Object?> parameters = const {},
  }) async {
    final cleanParameters = _clean(parameters);
    if (Platform.isAndroid) {
      unawaited(
        FirebaseAnalytics.instance.logEvent(
          name: name,
          parameters: cleanParameters,
        ),
      );
    }
    unawaited(_sendToSupabase(name, cleanParameters));
  }

  Future<void> logAdEvent({
    required String event,
    required String adFormat,
    required String adUnitId,
    String? placement,
    String? errorCode,
  }) {
    final parameters = <String, Object?>{
      'ad_format': adFormat,
      'ad_unit_id': adUnitId,
    };
    if (placement != null) parameters['placement'] = placement;
    if (errorCode != null) parameters['error_code'] = errorCode;
    return logEvent('ad_$event', parameters: parameters);
  }

  Future<void> _sendToSupabase(
    String eventName,
    Map<String, Object> parameters,
  ) async {
    if (_trackUrl.trim().isEmpty) return;
    try {
      final installId = await _installId();
      await _client
          .post(
            Uri.parse(_trackUrl),
            headers: {
              'Content-Type': 'application/json',
              if (_clientSecret.isNotEmpty)
                'x-rashiom-analytics-client-secret': _clientSecret,
            },
            body: jsonEncode({
              'eventName': eventName,
              'installId': installId,
              'platform': defaultTargetPlatform.name,
              'occurredAt': DateTime.now().toUtc().toIso8601String(),
              'parameters': parameters,
            }),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Analytics must never block core app flows.
    }
  }

  Future<String> _installId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_installIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final next = '${DateTime.now().microsecondsSinceEpoch}'
        '${Object().hashCode}';
    await prefs.setString(_installIdKey, next);
    return next;
  }

  Map<String, Object> _clean(Map<String, Object?> parameters) {
    return parameters.map((key, value) {
      if (value == null) return MapEntry(key, '');
      if (value is num || value is String || value is bool) {
        return MapEntry(key, value);
      }
      return MapEntry(key, value.toString());
    });
  }
}
