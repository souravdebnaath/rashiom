import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Debug-mode ad telemetry (session a32168).
class AdDebugLog {
  AdDebugLog._();

  static const _endpoint =
      'http://127.0.0.1:7757/ingest/ed0ce945-c46f-4c58-9b5e-a23725344f2a';
  static const _sessionId = 'a32168';

  static void log({
    required String hypothesisId,
    required String location,
    required String message,
    Map<String, dynamic>? data,
    String runId = 'pre-fix',
  }) {
    if (!kDebugMode) return;
    final payload = <String, dynamic>{
      'sessionId': _sessionId,
      'hypothesisId': hypothesisId,
      'location': location,
      'message': message,
      'data': data ?? <String, dynamic>{},
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'runId': runId,
    };
    // #region agent log
    debugPrint('AD_DEBUG ${jsonEncode(payload)}');
    unawaited(_post(payload));
    // #endregion
  }

  static Future<void> _post(Map<String, dynamic> payload) async {
    try {
      final client = HttpClient();
      final request = await client.postUrl(Uri.parse(_endpoint));
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('X-Debug-Session-Id', _sessionId);
      request.write(jsonEncode(payload));
      await request.close();
      client.close(force: true);
    } catch (_) {}
  }
}
