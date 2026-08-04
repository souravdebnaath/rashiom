import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ShortComment {
  final int id;
  final int videoId;
  final String authorName;
  final String body;
  final DateTime createdAt;

  const ShortComment({
    required this.id,
    required this.videoId,
    required this.authorName,
    required this.body,
    required this.createdAt,
  });

  factory ShortComment.fromJson(Map<String, dynamic> json) {
    return ShortComment(
      id: _int(json['id']),
      videoId: _int(json['video_id']),
      authorName: json['author_name']?.toString() ?? 'RashiOm User',
      body: json['body']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class ShortSocialService {
  ShortSocialService._();

  static final instance = ShortSocialService._();

  static const _endpoint = String.fromEnvironment(
    'SHORT_COMMENTS_API_URL',
    defaultValue:
        'https://rpbioyifbsoumuwojxgp.supabase.co/functions/v1/short-comments',
  );
  static const _deviceIdKey = 'rashiom_shorts_device_id';
  static const _commentNameKey = 'short_comment_display_name';

  final http.Client _client = http.Client();

  Future<String> deviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final next =
        '${DateTime.now().microsecondsSinceEpoch}${Object().hashCode}';
    await prefs.setString(_deviceIdKey, next);
    return next;
  }

  Future<String?> savedCommentName() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_commentNameKey)?.trim();
    if (saved != null && saved.isNotEmpty) return saved;
    final profile = prefs.getString('profile_name')?.trim();
    if (profile != null && profile.isNotEmpty) {
      await prefs.setString(_commentNameKey, profile);
      return profile;
    }
    return null;
  }

  Future<void> saveCommentName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_commentNameKey, trimmed);
  }

  Future<bool> hasLikedLocally(int videoId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('short_liked_$videoId') ?? false;
  }

  Future<void> markLikedLocally(int videoId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('short_liked_$videoId', true);
  }

  Future<List<ShortComment>> fetchComments(int videoId) async {
    final uri = Uri.parse('$_endpoint?video_id=$videoId');
    final response = await _client
        .get(uri, headers: const {'Content-Type': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Could not load comments (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return const [];
    final rows = decoded['data'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((row) => ShortComment.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> postComment({
    required int videoId,
    required String authorName,
    required String body,
  }) async {
    final response = await _client
        .post(
          Uri.parse(_endpoint),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'action': 'comment',
            'videoId': videoId,
            'authorName': authorName.trim().isEmpty
                ? 'RashiOm User'
                : authorName.trim(),
            'body': body.trim(),
          }),
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _errorMessage(response.body);
      throw Exception(message ?? 'Comment failed (${response.statusCode})');
    }
  }

  Future<int> likeVideo(int videoId) async {
    final response = await _client
        .post(
          Uri.parse(_endpoint),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'action': 'like',
            'videoId': videoId,
            'deviceId': await deviceId(),
          }),
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _errorMessage(response.body);
      throw Exception(message ?? 'Like failed (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      final count = decoded['likesCount'];
      if (count is num) return count.round();
      final data = decoded['data'];
      if (data is Map<String, dynamic> && data['likesCount'] is num) {
        return (data['likesCount'] as num).round();
      }
    }
    return 0;
  }

  String? _errorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error']?.toString();
        if (error != null && error.isNotEmpty) return error;
      }
    } catch (_) {}
    return null;
  }
}
