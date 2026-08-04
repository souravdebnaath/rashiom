import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/horoscope/data/models/zodiac_sign.dart';
import '../../features/horoscope/data/zodiac_signs.dart';
import '../../features/horoscope/services/rashi_calculator.dart';
import '../../features/kundli/data/models/birth_chart_details.dart';
import '../../features/matchmaking/data/models/compatibility.dart';
import '../../features/panchang/data/models/panchang.dart';
import '../../features/profile/data/models/user_profile.dart';

class BirthLocation {
  final double latitude;
  final double longitude;
  final double timezone;

  const BirthLocation({
    required this.latitude,
    required this.longitude,
    required this.timezone,
  });
}

class LuckyColorForecast {
  final String label;
  final String hex;

  const LuckyColorForecast({required this.label, required this.hex});
}

class DailyLuckyForecast {
  final List<int> luckyNumbers;
  final List<LuckyColorForecast> luckyColors;
  final List<String> luckyAlphabets;
  final List<LifeAreaForecast> lifeAreas;
  final List<String> adviceItems;
  final List<String> dontItems;
  final String prediction;

  const DailyLuckyForecast({
    required this.luckyNumbers,
    required this.luckyColors,
    required this.luckyAlphabets,
    this.lifeAreas = const [],
    this.adviceItems = const [],
    this.dontItems = const [],
    this.prediction = '',
  });
}

class LifeAreaForecast {
  final String key;
  final int score;
  final String detail;

  const LifeAreaForecast({
    required this.key,
    required this.score,
    required this.detail,
  });
}

class FreeAstrologyApiService {
  FreeAstrologyApiService._();

  static final instance = FreeAstrologyApiService._();

  static const _firebaseAstroApiBaseUrl = String.fromEnvironment(
    'FIREBASE_ASTRO_API_BASE_URL',
  );
  static const _supabaseAstroApiBaseUrl = String.fromEnvironment(
    'SUPABASE_ASTRO_API_BASE_URL',
    defaultValue:
        'https://rpbioyifbsoumuwojxgp.supabase.co/functions/v1/astro-api',
  );
  static const _freeAstroBaseUrl = 'https://api.freeastroapi.com/api/v2';
  static const _freeAstroV1BaseUrl = 'https://api.freeastroapi.com/api/v1';
  static const _freeAstroApiKey = String.fromEnvironment('FREE_ASTRO_API_KEY');

  final http.Client _client = http.Client();

  Future<RashiCalculationResult> fetchMoonRashiFromFreeAstroApi({
    required DateTime dateOfBirth,
    required TimeOfDay? timeOfBirth,
    required bool birthTimeUnknown,
    required String placeOfBirth,
  }) async {
    final location = resolveIndianLocation(placeOfBirth);
    final time = birthTimeUnknown || timeOfBirth == null
        ? const TimeOfDay(hour: 12, minute: 0)
        : timeOfBirth;
    final cacheKey = _rashiCacheKey(
      dateOfBirth: dateOfBirth,
      time: time,
      birthTimeUnknown: birthTimeUnknown || timeOfBirth == null,
      location: location,
    );
    final cachedRashi = await _readCachedRashi(cacheKey);
    if (cachedRashi != null) return cachedRashi;

    final response = await _postAstro('vedic/chart', {
      'year': dateOfBirth.year,
      'month': dateOfBirth.month,
      'day': dateOfBirth.day,
      'hour': time.hour,
      'minute': time.minute,
      'lat': location.latitude,
      'lng': location.longitude,
      'tz': location.timezone,
      'ayanamsha': 'lahiri',
    });

    final moon = _freeAstroPlanet(response, 'Moon');
    if (moon == null) {
      throw const FormatException('Moon missing from FreeAstroAPI chart');
    }
    final signName = moon['sign']?.toString();
    final signId = _asInt(moon['sign_id']);
    final sign = _signFromApiName(signName, signId);

    final result = RashiCalculationResult(
      sign: sign,
      method: birthTimeUnknown || timeOfBirth == null
          ? 'FreeAstroAPI V2 Vedic chart: Lahiri ayanamsha, noon used because birth time is unknown.'
          : 'FreeAstroAPI V2 Vedic chart: Lahiri ayanamsha.',
      nakshatra: moon['nakshatra']?.toString(),
      pada: _asInt(moon['pada']),
    );
    await _writeCachedRashi(cacheKey, result);
    return result;
  }

  Future<ZodiacSign> fetchMoonRashi({
    required DateTime dateOfBirth,
    required TimeOfDay? timeOfBirth,
    required bool birthTimeUnknown,
    required String placeOfBirth,
  }) async {
    final result = await fetchMoonRashiFromFreeAstroApi(
      dateOfBirth: dateOfBirth,
      timeOfBirth: timeOfBirth,
      birthTimeUnknown: birthTimeUnknown,
      placeOfBirth: placeOfBirth,
    );
    return result.sign;
  }

  Future<Panchang> fetchTodaysPanchang(UserProfile profile) async {
    final ist = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final now = DateTime(ist.year, ist.month, ist.day);
    final time = TimeOfDay(hour: ist.hour, minute: ist.minute);
    return fetchPanchangForDate(profile, now, time: time);
  }

  Future<Panchang> fetchPanchangForDate(
    UserProfile profile,
    DateTime date, {
    TimeOfDay time = const TimeOfDay(hour: 12, minute: 0),
  }) async {
    final normalized = DateTime(date.year, date.month, date.day);
    final location = resolveIndianLocation(profile.placeOfBirth ?? '');
    final cacheKey = _panchangCacheKey(normalized, location, time.hour);
    final cached = await _readCachedPanchang(cacheKey);
    if (cached != null) return cached;

    try {
      final response = await _postAstro('vedic/panchang', {
        'year': normalized.year,
        'month': normalized.month,
        'day': normalized.day,
        'hour': time.hour,
        'minute': time.minute,
        'lat': location.latitude,
        'lng': location.longitude,
        'tz_str': 'Asia/Kolkata',
        'ayanamsha': 'lahiri',
        'house_system': 'whole_sign',
        'node_type': 'mean',
      });
      final solarSun = await _sunSignAtSunrise(
        date: normalized,
        location: location,
        sunriseRaw: response['sunrise'],
        requestTime: time,
        response: response,
      );
      final panchang = _panchangFromFreeAstro(
        response,
        normalized,
        solarSunSign: solarSun.name,
        solarSunDegree: solarSun.degree,
      );
      await _writeCachedPanchang(cacheKey, panchang);
      return panchang;
    } catch (_) {
      throw const FormatException('FreeAstroAPI V2 panchang failed');
    }
  }

  Future<({String name, double degree})> _sunSignAtSunrise({
    required DateTime date,
    required BirthLocation location,
    required Object? sunriseRaw,
    required TimeOfDay requestTime,
    required Map<String, dynamic> response,
  }) async {
    final sunriseText = _timeOnly(sunriseRaw);
    final parts = sunriseText.split(':');
    final sunriseHour = parts.length >= 2 ? int.parse(parts[0]) : 5;
    final sunriseMinute = parts.length >= 2 ? int.parse(parts[1]) : 30;

    if (requestTime.hour == sunriseHour &&
        requestTime.minute == sunriseMinute) {
      return _sunSignFromResponse(response);
    }

    final dayKey =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final locationKey =
        '${location.latitude.toStringAsFixed(3)}_${location.longitude.toStringAsFixed(3)}';
    final cacheKey = 'freeastro_v7_sunrise_${dayKey}_$locationKey';

    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedRaw = prefs.getString(cacheKey);
      if (cachedRaw != null) {
        final decoded = jsonDecode(cachedRaw);
        if (decoded is Map<String, dynamic>) {
          final name = decoded['name']?.toString();
          final degree = _asDouble(decoded['degree']);
          if (name != null && degree != null) {
            return (name: name, degree: degree);
          }
        }
      }
    } catch (_) {}

    final sunriseResponse = await _postAstro('vedic/panchang', {
      'year': date.year,
      'month': date.month,
      'day': date.day,
      'hour': sunriseHour,
      'minute': sunriseMinute,
      'lat': location.latitude,
      'lng': location.longitude,
      'tz_str': 'Asia/Kolkata',
      'ayanamsha': 'lahiri',
      'house_system': 'whole_sign',
      'node_type': 'mean',
    });
    final sun = _sunSignFromResponse(sunriseResponse);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        cacheKey,
        jsonEncode({'name': sun.name, 'degree': sun.degree}),
      );
    } catch (_) {}

    return sun;
  }

  ({String name, double degree}) _sunSignFromResponse(
    Map<String, dynamic> response,
  ) {
    final requestTime = _map(response['request_time_panchang']);
    final sun = _map(requestTime['sun_sign']);
    return (
      name: _titleCase(sun['name']) ?? 'Unknown',
      degree: _asDouble(sun['degree']) ?? 0,
    );
  }

  Future<Compatibility> fetchRashiCompatibility({
    required ZodiacSign person1Sign,
    required ZodiacSign person2Sign,
    required String person1Name,
    required String person2Name,
  }) async {
    final cacheKey = _compatibilityCacheKey(
      person1Sign: person1Sign,
      person2Sign: person2Sign,
      person1Name: person1Name,
      person2Name: person2Name,
    );
    final cached = await _readCachedCompatibility(
      cacheKey,
      person1Sign: person1Sign,
      person2Sign: person2Sign,
    );
    if (cached != null) return cached;

    final response = await _postAstro('vedic/compatibility', {
      'person1_moon': _manualMoonForSign(person1Sign, person1Name),
      'person2_moon': _manualMoonForSign(person2Sign, person2Name),
    });
    final compatibility = _compatibilityFromFreeAstro(
      response,
      person1Sign,
      person2Sign,
    );
    await _writeCachedCompatibility(cacheKey, compatibility);
    return compatibility;
  }

  Future<DailyLuckyForecast> fetchDailyLuckyForecast({
    required ZodiacSign sign,
    String locale = 'en',
    DateTime? date,
  }) async {
    final now = date ?? _kolkataNow();
    final normalizedLocale = locale.trim().isEmpty ? 'en' : locale.trim();
    final cacheKey = _dailyLuckyCacheKey(
      date: now,
      signName: sign.name,
      locale: normalizedLocale,
    );
    final cached = await _readCachedDailyLucky(cacheKey);

    // Once per Kolkata day: reuse a complete API cache.
    // Incomplete/old local mock must not block a fresh fetch.
    if (cached != null && _isCompleteDailyLucky(cached)) {
      return cached;
    }

    try {
      final response = await _getAstro('horoscope/daily/sign', {
        'sign': sign.name.toLowerCase(),
        'date':
            '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
        'tz_str': 'Asia/Kolkata',
        'locale': normalizedLocale,
      });
      final forecast = _dailyLuckyFromFreeAstro(response, sign);
      await _writeCachedDailyLucky(cacheKey, forecast);
      return forecast;
    } catch (_) {
      if (cached != null) return cached;
      rethrow;
    }
  }

  static DateTime _kolkataNow() {
    final utc = DateTime.now().toUtc();
    return utc.add(const Duration(hours: 5, minutes: 30));
  }

  static bool _isCompleteDailyLucky(DailyLuckyForecast forecast) {
    return forecast.luckyNumbers.isNotEmpty &&
        forecast.luckyColors.isNotEmpty &&
        forecast.luckyAlphabets.isNotEmpty &&
        (forecast.lifeAreas.isNotEmpty ||
            forecast.adviceItems.isNotEmpty ||
            forecast.dontItems.isNotEmpty ||
            forecast.prediction.trim().isNotEmpty);
  }

  Future<String> fetchNatalChartSvg(UserProfile profile) async {
    final time = profile.birthTimeUnknown || profile.timeOfBirth == null
        ? const TimeOfDay(hour: 12, minute: 0)
        : profile.timeOfBirth!;
    final location = resolveIndianLocation(profile.placeOfBirth ?? '');
    final cacheKey =
        '${_natalChartCacheKey(profile: profile, time: time, location: location)}_natal_demo_v3';
    final cached = await _readCachedString(cacheKey);
    if (cached != null && cached.trim().startsWith('<svg')) return cached;

    final payload = _buildDemoNatalChartPayload(
      profile: profile,
      time: time,
      location: location,
    );

    try {
      final raw = await _postAstroRaw(
        'natal/chart',
        payload,
        directBaseUrl: _freeAstroV1BaseUrl,
        errorLabel: 'FreeAstroAPI natal chart failed',
        timeout: const Duration(seconds: 45),
      );
      final svg = _extractSvg(raw);
      await _writeCachedString(cacheKey, svg);
      return svg;
    } catch (_) {
      final fallbackPayload = Map<String, dynamic>.from(payload)
        ..['chart_config'] = {
          'chart_background': '#0B0710',
          'planet_color_mode': 'body',
          'show_degree_labels': true,
          'show_angle_labels': true,
          'show_aspect_lines': true,
        };
      final raw = await _postAstroRaw(
        'natal/chart',
        fallbackPayload,
        directBaseUrl: _freeAstroV1BaseUrl,
        errorLabel: 'FreeAstroAPI natal chart fallback failed',
        timeout: const Duration(seconds: 45),
      );
      final svg = _extractSvg(raw);
      await _writeCachedString(cacheKey, svg);
      return svg;
    }
  }

  static Map<String, dynamic> _buildDemoNatalChartPayload({
    required UserProfile profile,
    required TimeOfDay time,
    required BirthLocation location,
  }) {
    return {
      'name': profile.name.trim().isEmpty ? 'RashiOm User' : profile.name,
      'year': profile.dateOfBirth.year,
      'month': profile.dateOfBirth.month,
      'day': profile.dateOfBirth.day,
      'hour': time.hour,
      'minute': time.minute,
      'time_known': !profile.birthTimeUnknown && profile.timeOfBirth != null,
      'include_minor_aspects': false,
      'city': _chartCity(profile.placeOfBirth),
      'lat': location.latitude,
      'lng': location.longitude,
      'tz_str': 'Asia/Kolkata',
      'house_system': 'placidus',
      'zodiac_type': 'tropical',
      'format': 'svg',
      'size': 760,
      'show_metadata': false,
      'display_settings': _natalChartDisplaySettings,
      'chart_config': _natalChartConfig,
    };
  }

  Future<String> fetchVedicChartSvg(UserProfile profile) async {
    final time = profile.birthTimeUnknown || profile.timeOfBirth == null
        ? const TimeOfDay(hour: 12, minute: 0)
        : profile.timeOfBirth!;
    final location = resolveIndianLocation(profile.placeOfBirth ?? '');
    final cacheKey =
        '${_natalChartCacheKey(profile: profile, time: time, location: location)}_vedic_rashi_noir_v3';
    final cached = await _readCachedString(cacheKey);
    if (cached != null && cached.trim().isNotEmpty) return cached;

    final raw = await _postAstroRaw(
      'vedic/visual/chart',
      _buildRashiNoirVedicChartPayload(
        profile: profile,
        time: time,
        location: location,
        format: 'svg',
      ),
      directBaseUrl: _freeAstroBaseUrl,
      errorLabel: 'FreeAstroAPI Vedic visual chart failed',
    );
    final svg = _extractSvg(raw);
    await _writeCachedString(cacheKey, svg);
    return svg;
  }

  Future<Uint8List> fetchVedicChartPng(UserProfile profile) async {
    final time = profile.birthTimeUnknown || profile.timeOfBirth == null
        ? const TimeOfDay(hour: 12, minute: 0)
        : profile.timeOfBirth!;
    final location = resolveIndianLocation(profile.placeOfBirth ?? '');
    final cacheKey =
        '${_natalChartCacheKey(profile: profile, time: time, location: location)}_vedic_rashi_noir_png_v3';
    final cached = await _readCachedString(cacheKey);
    if (cached != null && cached.trim().isNotEmpty) {
      try {
        return base64Decode(cached);
      } catch (_) {}
    }

    final bytes = await _postAstroBytes(
      'vedic/visual/chart',
      _buildRashiNoirVedicChartPayload(
        profile: profile,
        time: time,
        location: location,
        format: 'png',
        size: 700,
      ),
      directBaseUrl: _freeAstroBaseUrl,
      errorLabel: 'FreeAstroAPI Vedic visual chart failed',
    );
    if (bytes.isEmpty) {
      throw const FormatException('Empty Vedic visual chart response');
    }
    await _writeCachedString(cacheKey, base64Encode(bytes));
    return bytes;
  }

  Future<BirthChartDetails> fetchBirthChartDetails(UserProfile profile) async {
    final time = profile.birthTimeUnknown || profile.timeOfBirth == null
        ? const TimeOfDay(hour: 12, minute: 0)
        : profile.timeOfBirth!;
    final location = resolveIndianLocation(profile.placeOfBirth ?? '');
    final cacheKey =
        '${_natalChartCacheKey(profile: profile, time: time, location: location)}_details_v2';
    final cached = await _readCachedString(cacheKey);
    if (cached != null && cached.trim().isNotEmpty) {
      try {
        return _birthChartDetailsFromCache(jsonDecode(cached));
      } catch (_) {}
    }

    final response = await _postAstro('vedic/chart', {
      'year': profile.dateOfBirth.year,
      'month': profile.dateOfBirth.month,
      'day': profile.dateOfBirth.day,
      'hour': time.hour,
      'minute': time.minute,
      'lat': location.latitude,
      'lng': location.longitude,
      'tz': location.timezone,
      'ayanamsha': 'lahiri',
    });

    final ascendantMap = _map(response['ascendant']);
    final ascendant = ascendantMap.isNotEmpty
        ? ascendantMap
        : _vedicChartPlanet(response, 'Ascendant') ??
              _vedicChartPlanet(response, 'Lagna') ??
              const <String, dynamic>{};
    final sun = _vedicChartPlanet(response, 'Sun');
    final moon = _vedicChartPlanet(response, 'Moon');
    const planetNames = [
      'Sun',
      'Moon',
      'Mars',
      'Mercury',
      'Jupiter',
      'Venus',
      'Saturn',
      'Rahu',
      'Ketu',
    ];
    final planets = <BirthPlanetPosition>[];
    for (final name in planetNames) {
      final planet = _vedicChartPlanet(response, name);
      if (planet == null) continue;
      planets.add(
        BirthPlanetPosition(
          name: name,
          sign: _titleCase(planet['sign']?.toString()) ?? name,
          degreeText: _formatPlanetDegree(planet),
        ),
      );
    }

    final details = BirthChartDetails(
      ascendant: _titleCase(ascendant['sign']?.toString()) ?? '—',
      sunSign: _titleCase(sun?['sign']?.toString()) ?? '—',
      moonSign: _titleCase(moon?['sign']?.toString()) ?? '—',
      nakshatra: _extractNakshatraName(moon?['nakshatra']),
      planets: planets,
    );
    await _writeCachedString(
      cacheKey,
      jsonEncode(_birthChartDetailsToCache(details)),
    );
    return details;
  }

  Future<Map<String, dynamic>> _postAstro(
    String endpoint,
    Map<String, dynamic> payload,
  ) async {
    final supabaseBaseUrl = _normalizedSupabaseBaseUrl;
    if (supabaseBaseUrl != null) {
      return _postJson(
        Uri.parse('$supabaseBaseUrl/$endpoint'),
        headers: const {'Content-Type': 'application/json'},
        body: payload,
        errorLabel: 'Supabase astrology proxy $endpoint failed',
      );
    }

    final firebaseBaseUrl = _normalizedFirebaseBaseUrl;
    if (firebaseBaseUrl != null) {
      return _postJson(
        Uri.parse('$firebaseBaseUrl/$endpoint'),
        headers: const {'Content-Type': 'application/json'},
        body: payload,
        errorLabel: 'Firebase astrology proxy $endpoint failed',
      );
    }

    if (_freeAstroApiKey.isEmpty) {
      throw const FormatException(
        'Missing SUPABASE_ASTRO_API_BASE_URL, FIREBASE_ASTRO_API_BASE_URL, or FREE_ASTRO_API_KEY.',
      );
    }

    return _postJson(
      Uri.parse('$_freeAstroBaseUrl/$endpoint'),
      headers: const {
        'Content-Type': 'application/json',
        'x-api-key': _freeAstroApiKey,
      },
      body: payload,
      errorLabel: 'FreeAstroAPI $endpoint failed',
    );
  }

  Future<Map<String, dynamic>> _getAstro(
    String endpoint,
    Map<String, String> query,
  ) async {
    final supabaseBaseUrl = _normalizedSupabaseBaseUrl;
    if (supabaseBaseUrl != null) {
      return _getJson(
        Uri.parse('$supabaseBaseUrl/$endpoint').replace(queryParameters: query),
        headers: const {'Content-Type': 'application/json'},
        errorLabel: 'Supabase astrology proxy $endpoint failed',
      );
    }

    final firebaseBaseUrl = _normalizedFirebaseBaseUrl;
    if (firebaseBaseUrl != null) {
      return _getJson(
        Uri.parse('$firebaseBaseUrl/$endpoint').replace(queryParameters: query),
        headers: const {'Content-Type': 'application/json'},
        errorLabel: 'Firebase astrology proxy $endpoint failed',
      );
    }

    if (_freeAstroApiKey.isEmpty) {
      throw const FormatException(
        'Missing SUPABASE_ASTRO_API_BASE_URL, FIREBASE_ASTRO_API_BASE_URL, or FREE_ASTRO_API_KEY.',
      );
    }

    return _getJson(
      Uri.parse('$_freeAstroBaseUrl/$endpoint').replace(queryParameters: query),
      headers: const {
        'Content-Type': 'application/json',
        'x-api-key': _freeAstroApiKey,
      },
      errorLabel: 'FreeAstroAPI $endpoint failed',
    );
  }

  static String? get _normalizedFirebaseBaseUrl {
    final trimmed = _firebaseAstroApiBaseUrl.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  static String? get _normalizedSupabaseBaseUrl {
    final trimmed = _supabaseAstroApiBaseUrl.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  Future<Map<String, dynamic>> _postJson(
    Uri uri, {
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    required String errorLabel,
  }) async {
    final response = await _client
        .post(uri, headers: headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 14));

    final decoded = jsonDecode(response.body);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded is! Map<String, dynamic>) {
      throw FormatException(errorLabel);
    }
    return decoded;
  }

  Future<Map<String, dynamic>> _getJson(
    Uri uri, {
    required Map<String, String> headers,
    required String errorLabel,
  }) async {
    final response = await _client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 14));

    final decoded = jsonDecode(response.body);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded is! Map<String, dynamic>) {
      throw FormatException(errorLabel);
    }
    return decoded;
  }

  Future<String> _postRaw(
    Uri uri, {
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    required String errorLabel,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final response = await _client
        .post(uri, headers: headers, body: jsonEncode(body))
        .timeout(timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FormatException(
        '$errorLabel (${response.statusCode}): ${_truncateResponseBody(response.body)}',
      );
    }
    return response.body;
  }

  static String _truncateResponseBody(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return 'empty response';
    return trimmed.length <= 180 ? trimmed : '${trimmed.substring(0, 180)}...';
  }

  Future<Uint8List> _postBytes(
    Uri uri, {
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    required String errorLabel,
  }) async {
    final response = await _client
        .post(uri, headers: headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 18));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FormatException(errorLabel);
    }
    return response.bodyBytes;
  }

  Future<String> _postAstroRaw(
    String endpoint,
    Map<String, dynamic> payload, {
    required String directBaseUrl,
    required String errorLabel,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final proxyBaseUrl =
        _normalizedSupabaseBaseUrl ?? _normalizedFirebaseBaseUrl;
    if (proxyBaseUrl != null) {
      try {
        return await _postRaw(
          Uri.parse('$proxyBaseUrl/$endpoint'),
          headers: const {'Content-Type': 'application/json'},
          body: payload,
          errorLabel: '$errorLabel through astrology proxy failed',
          timeout: timeout,
        );
      } catch (_) {
        if (_freeAstroApiKey.isEmpty) rethrow;
      }
    }

    if (_freeAstroApiKey.isEmpty) {
      throw const FormatException(
        'Missing astrology proxy raw chart support or FREE_ASTRO_API_KEY.',
      );
    }

    return _postRaw(
      Uri.parse('$directBaseUrl/$endpoint'),
      headers: const {
        'Content-Type': 'application/json',
        'x-api-key': _freeAstroApiKey,
      },
      body: payload,
      errorLabel: errorLabel,
      timeout: timeout,
    );
  }

  Future<Uint8List> _postAstroBytes(
    String endpoint,
    Map<String, dynamic> payload, {
    required String directBaseUrl,
    required String errorLabel,
  }) async {
    final proxyBaseUrl =
        _normalizedSupabaseBaseUrl ?? _normalizedFirebaseBaseUrl;
    if (proxyBaseUrl != null) {
      try {
        return await _postBytes(
          Uri.parse('$proxyBaseUrl/$endpoint'),
          headers: const {'Content-Type': 'application/json'},
          body: payload,
          errorLabel: '$errorLabel through astrology proxy failed',
        );
      } catch (_) {
        if (_freeAstroApiKey.isEmpty) rethrow;
      }
    }

    if (_freeAstroApiKey.isEmpty) {
      throw const FormatException(
        'Missing astrology proxy raw chart support or FREE_ASTRO_API_KEY.',
      );
    }

    return _postBytes(
      Uri.parse('$directBaseUrl/$endpoint'),
      headers: const {
        'Content-Type': 'application/json',
        'x-api-key': _freeAstroApiKey,
      },
      body: payload,
      errorLabel: errorLabel,
    );
  }

  static String _extractSvg(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('<svg') || trimmed.startsWith('<?xml')) {
      return trimmed;
    }

    final embeddedStart = trimmed.indexOf('<svg');
    if (embeddedStart >= 0) {
      final embeddedEnd = trimmed.lastIndexOf('</svg>');
      if (embeddedEnd > embeddedStart) {
        return trimmed.substring(embeddedStart, embeddedEnd + 6).trim();
      }
    }

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        for (final key in const [
          'svg',
          'chart_svg',
          'natal_chart',
          'chart',
          'data',
          'result',
        ]) {
          final value = decoded[key];
          if (value is String) {
            final candidate = _extractSvg(value);
            if (candidate.isNotEmpty) return candidate;
          }
        }
      }
      final svg = _deepFindSvg(decoded);
      final svgStart = svg?.trimLeft() ?? '';
      if (svg != null &&
          (svgStart.startsWith('<svg') || svgStart.startsWith('<?xml'))) {
        return svg;
      }
    } catch (_) {}

    throw const FormatException('SVG missing from natal chart response');
  }

  static String? _deepFindSvg(Object? source) {
    if (source is String) {
      final trimmed = source.trimLeft();
      if (trimmed.startsWith('<svg') || trimmed.startsWith('<?xml')) {
        return source;
      }
    }
    if (source is Map) {
      for (final value in source.values) {
        final found = _deepFindSvg(value);
        if (found != null) return found;
      }
    }
    if (source is List) {
      for (final value in source) {
        final found = _deepFindSvg(value);
        if (found != null) return found;
      }
    }
    return null;
  }

  static Map<String, dynamic> _manualMoonForSign(
    ZodiacSign sign,
    String label,
  ) {
    final signNumber =
        zodiacSigns.indexWhere((item) => item.name == sign.name) + 1;
    final nakshatraNumber = _representativeNakshatraBySign[sign.name] ?? 1;
    return {
      'label': label.trim().isEmpty ? sign.name : label.trim(),
      'moon_nakshatra': nakshatraNumber,
      'moon_sign': signNumber <= 0 ? 1 : signNumber,
      'moon_degree': 10.0,
      'moon_pada': 2,
    };
  }

  static Compatibility _compatibilityFromFreeAstro(
    Map<String, dynamic> response,
    ZodiacSign sign1,
    ZodiacSign sign2,
  ) {
    final ashtakoota = _map(response['ashtakoota']);
    final summary = _map(response['summary']);
    final kootas = ashtakoota['kootas'] is List
        ? List<Map<String, dynamic>>.from(
            (ashtakoota['kootas'] as List).whereType<Map>().map(
              (item) => Map<String, dynamic>.from(item),
            ),
          )
        : const <Map<String, dynamic>>[];

    final total =
        _asDouble(summary['total_score']) ?? _asDouble(ashtakoota['score']);
    final max =
        _asDouble(summary['max_score']) ?? _asDouble(ashtakoota['max_score']);
    final apiPercentage = _asDouble(ashtakoota['percentage']);
    final overall = (apiPercentage ?? _percent(total, max)).round().clamp(
      0,
      100,
    );

    final love = _averagePercent(kootas, const ['yoni', 'graha_maitri']);
    final friendship = _averagePercent(kootas, const [
      'tara',
      'gana',
      'graha_maitri',
    ]);
    final communication = _averagePercent(kootas, const [
      'graha_maitri',
      'vashya',
    ]);
    final trust = _averagePercent(kootas, const ['nadi', 'bhakoot']);

    return Compatibility(
      sign1: sign1,
      sign2: sign2,
      overallScore: overall,
      loveScore: love,
      friendshipScore: friendship,
      marriageScore: overall,
      communicationScore: communication,
      trustScore: trust,
      recommendation: ashtakoota['recommendation']?.toString(),
      strengths: _kootaNamesByStatus(kootas, strong: true),
      weaknesses: _kootaNamesByStatus(kootas, strong: false),
      overview: response['summary']?.toString() ?? '',
    );
  }

  static DailyLuckyForecast _dailyLuckyFromFreeAstro(
    Map<String, dynamic> response,
    ZodiacSign sign,
  ) {
    final data = _map(response['data']);
    final lucky = _map(data['lucky']);
    final scores = _map(data['scores']);
    final astro = _map(data['astro']);
    final content = _map(data['content']);
    final color = _map(lucky['color']);
    final moonSign = _map(astro['moon_sign']);
    final moonPhase = _map(astro['moon_phase']);

    final baseNumber = (_asInt(lucky['number']) ?? sign.name.length).clamp(
      1,
      99,
    );
    final overall = _asInt(scores['overall']) ?? baseNumber + sign.startDay;
    final health = _asInt(scores['health']) ?? baseNumber + sign.endDay;
    final numbers = _uniqueInts([
      _singleDigit(baseNumber),
      _singleDigit(overall),
      _singleDigit(health + sign.startMonth),
    ]);

    final colorLabel = _titleCase(color['label']) ?? sign.rulingPlanet;
    final colorKey = color['key']?.toString();
    final colors = _uniqueColors([
      LuckyColorForecast(label: colorLabel, hex: _hexForColor(colorKey)),
      LuckyColorForecast(
        label: _titleCase(moonSign['label']) ?? 'Moon',
        hex: _hexForColor(moonSign['key']?.toString()),
      ),
      LuckyColorForecast(
        label: _titleCase(moonPhase['label']) ?? sign.name,
        hex: _colorToHex(sign.elementColor),
      ),
    ]);

    final keywords = content['keywords'] is List
        ? (content['keywords'] as List)
              .map((item) => item.toString())
              .where((item) => item.trim().isNotEmpty)
              .toList()
        : const <String>[];
    final alphabets = _uniqueStrings([
      ...keywords.map(_firstLetter),
      _firstLetter(content['theme']?.toString() ?? ''),
      _firstLetter(data['sign_label']?.toString() ?? sign.name),
      _firstLetter(moonSign['label']?.toString() ?? ''),
    ]);
    final lifeAreas = _lifeAreasFromFreeAstro(
      scores,
      content,
      data['score_factors'] ?? response['score_factors'],
    );
    final dos = _stringList(content['do']);
    final donts = _stringList(content['dont']);
    final theme = content['theme']?.toString().trim() ?? '';
    final body = content['text']?.toString().trim() ?? '';
    final prediction = [
      if (theme.isNotEmpty) theme,
      if (body.isNotEmpty) body,
    ].join('. ');

    return DailyLuckyForecast(
      luckyNumbers: numbers,
      luckyColors: colors,
      luckyAlphabets: alphabets,
      lifeAreas: lifeAreas,
      adviceItems: dos.take(4).toList(),
      dontItems: donts.take(4).toList(),
      prediction: prediction,
    );
  }

  static List<LifeAreaForecast> _lifeAreasFromFreeAstro(
    Map<String, dynamic> scores,
    Map<String, dynamic> content,
    Object? scoreFactors,
  ) {
    final text = content['text']?.toString() ?? '';
    final supporting = _stringList(content['supporting_insights']);
    final dos = _stringList(content['do']);
    final donts = _stringList(content['dont']);
    final sentences = _sentences(text);
    final factors = scoreFactors is List
        ? scoreFactors.whereType<Map>().map(_map).toList()
        : const <Map<String, dynamic>>[];

    String factorDetail(String dimension) {
      final factor = factors.firstWhere(
        (item) => item['dimension']?.toString() == dimension,
        orElse: () => const <String, dynamic>{},
      );
      final reason = _map(factor['reason']);
      return _readableDetail([
        reason['main']?.toString() ?? '',
        reason['secondary']?.toString() ?? '',
      ]);
    }

    final sourceDetails = [
      factorDetail('career'),
      factorDetail('money'),
      factorDetail('love'),
      factorDetail('health'),
    ];

    return [
      LifeAreaForecast(
        key: 'Career',
        score: _asInt(scores['career']) ?? _asInt(scores['overall']) ?? 0,
        detail: sourceDetails[0].isEmpty
            ? _readableDetail([
                ...supporting.take(1),
                ...sentences.take(2),
                ...dos.take(1),
              ])
            : sourceDetails[0],
      ),
      LifeAreaForecast(
        key: 'Finance',
        score: _asInt(scores['money']) ?? _asInt(scores['overall']) ?? 0,
        detail: sourceDetails[1].isEmpty
            ? _readableDetail([
                ...supporting.skip(1).take(1),
                ...sentences.skip(1).take(2),
                ...dos.skip(1).take(1),
              ])
            : sourceDetails[1],
      ),
      LifeAreaForecast(
        key: 'Love',
        score: _asInt(scores['love']) ?? _asInt(scores['overall']) ?? 0,
        detail: sourceDetails[2].isEmpty
            ? _readableDetail([
                ...dos.take(2),
                ...sentences.skip(2).take(1),
                ...supporting.skip(2).take(1),
              ])
            : sourceDetails[2],
      ),
      LifeAreaForecast(
        key: 'Health',
        score: _asInt(scores['health']) ?? _asInt(scores['overall']) ?? 0,
        detail: sourceDetails[3].isEmpty
            ? _readableDetail([
                ...donts.take(1),
                ...sentences.skip(3).take(1),
                ...supporting.skip(3).take(1),
              ])
            : sourceDetails[3],
      ),
    ];
  }

  static List<String> _sentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
  }

  static String _readableDetail(List<String> values) {
    final detail = values
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .join(' ');
    if (detail.length <= 180) return detail;
    final clipped = detail.substring(0, 180);
    final lastSpace = clipped.lastIndexOf(' ');
    return '${clipped.substring(0, lastSpace < 120 ? clipped.length : lastSpace)}...';
  }

  static List<int> _uniqueInts(List<int> values) {
    final result = <int>[];
    for (final value in values) {
      if (!result.contains(value)) result.add(value);
      if (result.length == 3) break;
    }
    var next = 3;
    while (result.length < 3) {
      if (!result.contains(next)) result.add(next);
      next += 3;
    }
    return result;
  }

  static List<LuckyColorForecast> _uniqueColors(
    List<LuckyColorForecast> values,
  ) {
    final result = <LuckyColorForecast>[];
    for (final value in values) {
      if (result.any((item) => _sameLuckyColor(item, value))) continue;
      result.add(value);
      if (result.length == 3) break;
    }
    const fallbacks = [
      LuckyColorForecast(label: 'Gold', hex: '#F59E0B'),
      LuckyColorForecast(label: 'White', hex: '#F8FAFC'),
      LuckyColorForecast(label: 'Saffron', hex: '#F97316'),
    ];
    for (final value in fallbacks) {
      if (result.length == 3) break;
      if (result.any((item) => _sameLuckyColor(item, value))) continue;
      result.add(value);
    }
    return result;
  }

  static bool _sameLuckyColor(
    LuckyColorForecast first,
    LuckyColorForecast second,
  ) {
    return first.label.trim().toLowerCase() ==
            second.label.trim().toLowerCase() ||
        first.hex.trim().toUpperCase() == second.hex.trim().toUpperCase();
  }

  static List<String> _uniqueStrings(List<String> values) {
    final result = <String>[];
    for (final value in values) {
      final normalized = value.trim().toUpperCase();
      if (normalized.isEmpty || result.contains(normalized)) continue;
      result.add(normalized);
      if (result.length == 3) break;
    }
    const fallbacks = ['A', 'M', 'S'];
    for (final value in fallbacks) {
      if (result.length == 3) break;
      if (!result.contains(value)) result.add(value);
    }
    return result;
  }

  static int _singleDigit(int value) {
    var result = value.abs();
    while (result > 9) {
      result = result
          .toString()
          .split('')
          .map(int.parse)
          .fold<int>(0, (sum, digit) => sum + digit);
    }
    return result == 0 ? 9 : result;
  }

  static String _firstLetter(String value) {
    final match = RegExp(r'[A-Za-z]').firstMatch(value);
    return match?.group(0) ?? '';
  }

  static String _hexForColor(String? key) {
    final normalized = key?.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    return switch (normalized) {
      'black' => '#111827',
      'blue' || 'navyblue' || 'electricblue' => '#2563EB',
      'brown' => '#78350F',
      'gold' || 'yellow' => '#F59E0B',
      'green' || 'seagreen' => '#10B981',
      'orange' || 'saffron' => '#F97316',
      'pink' => '#EC4899',
      'purple' || 'violet' => '#7C3AED',
      'red' || 'deepred' => '#EF4444',
      'silver' || 'gray' || 'grey' => '#94A3B8',
      'white' => '#F8FAFC',
      _ => '#D99A24',
    };
  }

  static String _colorToHex(Color color) {
    final value = color.toARGB32() & 0x00FFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static int _averagePercent(
    List<Map<String, dynamic>> kootas,
    List<String> ids,
  ) {
    final values = <double>[];
    for (final id in ids) {
      final koota = kootas.firstWhere(
        (item) => item['id'] == id,
        orElse: () => const <String, dynamic>{},
      );
      if (koota.isNotEmpty) {
        values.add(
          _percent(_asDouble(koota['score']), _asDouble(koota['max_score'])),
        );
      }
    }
    if (values.isEmpty) return 0;
    return (values.reduce((a, b) => a + b) / values.length).round().clamp(
      0,
      100,
    );
  }

  static List<String> _kootaNamesByStatus(
    List<Map<String, dynamic>> kootas, {
    required bool strong,
  }) {
    final desired = strong ? {'strong', 'good'} : {'weak', 'dosha', 'moderate'};
    final values = kootas
        .where((koota) => desired.contains(koota['status']?.toString()))
        .map((koota) => koota['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .take(3)
        .toList();
    return values.isEmpty ? const ['Ashtakoota'] : values;
  }

  static double _percent(double? score, double? max) {
    if (score == null || max == null || max <= 0) return 0;
    return (score / max * 100).clamp(0, 100);
  }

  static BirthLocation resolveIndianLocation(String place) {
    final normalized = place.toLowerCase();
    if (normalized.contains('mumbai')) {
      return const BirthLocation(
        latitude: 19.0760,
        longitude: 72.8777,
        timezone: 5.5,
      );
    }
    if (normalized.contains('delhi')) {
      return const BirthLocation(
        latitude: 28.6139,
        longitude: 77.2090,
        timezone: 5.5,
      );
    }
    if (normalized.contains('bengaluru') || normalized.contains('bangalore')) {
      return const BirthLocation(
        latitude: 12.9716,
        longitude: 77.5946,
        timezone: 5.5,
      );
    }
    if (normalized.contains('chennai')) {
      return const BirthLocation(
        latitude: 13.0827,
        longitude: 80.2707,
        timezone: 5.5,
      );
    }
    return const BirthLocation(
      latitude: 22.5726,
      longitude: 88.3639,
      timezone: 5.5,
    );
  }

  static Map<String, dynamic>? _freeAstroPlanet(
    Map<String, dynamic> response,
    String name,
  ) {
    return _vedicChartPlanet(response, name) ??
        _findPlanet(response, name.toLowerCase());
  }

  static Map<String, dynamic>? _vedicChartPlanet(
    Map<String, dynamic> response,
    String name,
  ) {
    final planets = response['planets'];
    if (planets is! List) return null;

    final target = name.toLowerCase();
    for (final item in planets) {
      if (item is! Map) continue;
      final planetName =
          (item['name'] ?? item['planet'] ?? item['planet_name'])
              ?.toString()
              .toLowerCase();
      if (planetName == target) {
        return Map<String, dynamic>.from(item);
      }
    }
    return null;
  }

  static String _extractNakshatraName(Object? value) {
    if (value == null) return '—';
    if (value is Map) {
      return _titleCase(value['name']) ?? '—';
    }
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return '—';
    return _titleCase(text) ?? '—';
  }

  static String? _sanitizeCachedChartValue(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final lower = trimmed.toLowerCase();
    if (lower == 'null' || lower == 'none' || lower == 'nan') return null;
    return trimmed;
  }

  static String _formatPlanetDegree(Map<String, dynamic> planet) {
    final degree =
        _asDouble(planet['degree_in_sign']) ??
        _asDouble(planet['degree']) ??
        _asDouble(planet['longitude']);
    if (degree == null) return '—';
    final whole = degree.floor().abs();
    final minutes = ((degree.abs() - whole) * 60).floor();
    return '${whole.toString().padLeft(2, '0')}° ${minutes.toString().padLeft(2, '0')}\'';
  }

  static BirthChartDetails _birthChartDetailsFromCache(Object? raw) {
    final map = _map(raw);
    final planetsRaw = map['planets'];
    final planets = planetsRaw is List
        ? planetsRaw
              .whereType<Map>()
              .map(
                (item) => BirthPlanetPosition(
                  name: item['name']?.toString() ?? '',
                  sign:
                      _sanitizeCachedChartValue(item['sign']?.toString()) ??
                      '—',
                  degreeText:
                      _sanitizeCachedChartValue(item['degreeText']?.toString()) ??
                      '—',
                ),
              )
              .where((item) => item.name.isNotEmpty)
              .toList()
        : const <BirthPlanetPosition>[];
    return BirthChartDetails(
      ascendant: _sanitizeCachedChartValue(map['ascendant']?.toString()) ?? '—',
      sunSign: _sanitizeCachedChartValue(map['sunSign']?.toString()) ?? '—',
      moonSign: _sanitizeCachedChartValue(map['moonSign']?.toString()) ?? '—',
      nakshatra: _sanitizeCachedChartValue(map['nakshatra']?.toString()) ?? '—',
      planets: planets,
    );
  }

  static Map<String, dynamic> _birthChartDetailsToCache(
    BirthChartDetails details,
  ) {
    return {
      'ascendant': details.ascendant,
      'sunSign': details.sunSign,
      'moonSign': details.moonSign,
      'nakshatra': details.nakshatra,
      'planets': details.planets
          .map(
            (planet) => {
              'name': planet.name,
              'sign': planet.sign,
              'degreeText': planet.degreeText,
            },
          )
          .toList(),
    };
  }

  static Map<String, dynamic>? _findPlanet(Object? source, String name) {
    if (source is Map) {
      final normalizedName =
          source['name'] ??
          source['planet'] ??
          source['planet_name'] ??
          source['full_name'];
      if (normalizedName?.toString().toLowerCase() == name) {
        return Map<String, dynamic>.from(source);
      }
      for (final value in source.values) {
        final found = _findPlanet(value, name);
        if (found != null) return found;
      }
    }
    if (source is List) {
      for (final value in source) {
        final found = _findPlanet(value, name);
        if (found != null) return found;
      }
    }
    return null;
  }

  static Panchang _panchangFromFreeAstro(
    Map<String, dynamic> response,
    DateTime date, {
    required String solarSunSign,
    required double solarSunDegree,
  }) {
    final tithi = _map(response['tithi']);
    final nakshatra = _map(response['nakshatra']);
    final yoga = _map(response['yoga']);
    final karanas = response['karanas'];
    final karana = karanas is List && karanas.isNotEmpty
        ? _map(karanas.first)
        : const <String, dynamic>{};
    final rahu = _map(response['rahu_kalam']);
    final requestTime = _map(response['request_time_panchang']);
    final lunarMonth = _map(response['lunar_month']);
    final weekday = _map(response['weekday']);
    final requestTithi = _map(requestTime['tithi']);
    final requestNakshatra = _map(requestTime['nakshatra']);
    final activeTithi = requestTithi.isNotEmpty ? requestTithi : tithi;
    final activeNakshatra = requestNakshatra.isNotEmpty
        ? requestNakshatra
        : nakshatra;
    final requestMoon = _map(requestTime['moon_sign']);
    final requestSun = _map(requestTime['sun_sign']);
    final sunriseRaw = _timeOnly(response['sunrise']);
    final sunsetRaw = _timeOnly(response['sunset']);
    final sunrise = _formatTime12h(response['sunrise']);
    final sunset = _formatTime12h(response['sunset']);
    final abhijit = _abhijitFromSunriseSunset(sunriseRaw, sunsetRaw);
    final rawTithiNumber = _asInt(activeTithi['number']) ?? 1;
    final pakshaName = _pakshaLabel(activeTithi['paksha'] ?? tithi['paksha']);
    // API may send absolute lunar day (16–30) or paksha tithi (1–15).
    final lunarDay = rawTithiNumber > 15
        ? rawTithiNumber
        : _lunarDayFromTithi(rawTithiNumber, pakshaName);
    final tithiNumber = lunarDay <= 15 ? lunarDay : lunarDay - 15;

    return Panchang(
      date: date,
      tithi: _titleCase(activeTithi['name']) ?? 'Tithi',
      tithiEndTime: _formatTime12h(tithi['ends_at']),
      nakshatra: _titleCase(activeNakshatra['name']) ?? 'Nakshatra',
      nakshatraEndTime: _formatTime12h(nakshatra['ends_at']),
      yoga: _titleCase(yoga['name']) ?? 'Yoga',
      yogaEndTime: _formatTime12h(yoga['ends_at']),
      karana: _titleCase(karana['name']) ?? 'Karana',
      karanaEndTime: _formatTime12h(karana['ends_at']),
      sunrise: sunrise,
      sunset: sunset,
      moonrise: _fallbackTime(_formatTime12h(_deepFind(response, 'moonrise'))),
      rahuKaal: _formatTime12h(rahu['start']),
      rahuKaalEnd: _formatTime12h(rahu['end']),
      abhijitMuhurat: _formatTime12h(abhijit.$1),
      abhijitMuhuratEnd: _formatTime12h(abhijit.$2),
      moonSign: _titleCase(requestMoon['name']) ?? 'Unknown',
      sunSign: _titleCase(requestSun['name']) ?? 'Unknown',
      solarSunSign: solarSunSign,
      solarSunDegree: solarSunDegree,
      paksha: pakshaName,
      lunarMonth: _titleCase(lunarMonth['name']) ?? 'Panchang',
      tithiNumber: tithiNumber,
      lunarDay: lunarDay,
      vikramSamvat: _asInt(lunarMonth['vikram_samvat']),
      weekday: _titleCase(weekday['name']) ?? _weekday(date.weekday),
    );
  }

  static ZodiacSign _signFromApiNumber(int signNumber) {
    final index = (signNumber - 1).clamp(0, zodiacSigns.length - 1);
    return zodiacSigns[index];
  }

  static ZodiacSign _signFromApiName(String? name, int? signId) {
    final normalized = name
        ?.toLowerCase()
        .replaceAll(RegExp(r'[^a-z]'), '')
        .trim();
    final englishName = switch (normalized) {
      'aries' || 'mesha' || 'mesh' => 'Aries',
      'taurus' || 'vrishabha' || 'rishabha' || 'vrishabh' => 'Taurus',
      'gemini' || 'mithuna' || 'mithun' => 'Gemini',
      'cancer' || 'karka' || 'karkataka' || 'kark' => 'Cancer',
      'leo' || 'simha' || 'singha' || 'sinha' => 'Leo',
      'virgo' || 'kanya' => 'Virgo',
      'libra' || 'tula' => 'Libra',
      'scorpio' || 'vrischika' || 'vrishchika' || 'vrischik' => 'Scorpio',
      'sagittarius' || 'dhanu' || 'dhanus' => 'Sagittarius',
      'capricorn' || 'makara' || 'makar' => 'Capricorn',
      'aquarius' || 'kumbha' || 'kumbh' => 'Aquarius',
      'pisces' || 'meena' || 'meen' => 'Pisces',
      _ => null,
    };
    if (englishName != null) return getZodiacSignByName(englishName);
    if (signId != null) return _signFromApiNumber(signId);
    return getZodiacSignByName(name ?? '');
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static double? _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static Map<String, dynamic> _map(Object? value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }

  static String? _titleCase(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text
        .split(RegExp(r'\s+'))
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  static String _timeOnly(Object? value) {
    final text = value?.toString() ?? '';
    final match = RegExp(r'(\d{1,2}:\d{2})').firstMatch(text);
    return match?.group(1) ?? '--';
  }

  static String _formatTime12h(Object? value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text.toLowerCase() == 'null') return '--';

    final match12 = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(text);
    if (match12 != null) {
      final hour = int.parse(match12.group(1)!);
      final minute = match12.group(2)!;
      final period = match12.group(3)!.toUpperCase();
      return '${hour.toString().padLeft(2, '0')}:$minute $period';
    }

    final match24 = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(text);
    if (match24 == null) return _fallbackTime(text);

    var hour = int.parse(match24.group(1)!);
    final minute = match24.group(2)!;
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  static int _lunarDayFromTithi(int tithiNumber, String paksha) {
    if (paksha.toLowerCase().contains('krishna')) {
      return tithiNumber + 15;
    }
    return tithiNumber;
  }

  static String _pakshaLabel(Object? value) {
    final text = _titleCase(value) ?? 'Paksha';
    if (text.toLowerCase().contains('paksha')) return text;
    return '$text Paksha';
  }

  static int? _tithiNumberFromName(String? name) {
    final normalized = name?.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (normalized == null || normalized.isEmpty) return null;
    return switch (normalized) {
      'pratipada' || 'prathama' || 'padyami' => 1,
      'dwitiya' || 'dvitiya' => 2,
      'tritiya' => 3,
      'chaturthi' || 'chaturthi' => 4,
      'panchami' => 5,
      'shashthi' || 'shashti' => 6,
      'saptami' => 7,
      'ashtami' => 8,
      'navami' => 9,
      'dashami' => 10,
      'ekadashi' => 11,
      'dwadashi' || 'dvadashi' => 12,
      'trayodashi' => 13,
      'chaturdashi' => 14,
      'purnima' || 'amavasya' => 15,
      _ => null,
    };
  }

  static String _fallbackTime(Object? value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text == '--' || text.toLowerCase() == 'null') {
      return 'Later today';
    }
    return text;
  }

  static (String, String) _abhijitFromSunriseSunset(
    String sunrise,
    String sunset,
  ) {
    final sunriseMinutes = _minutesFromTime(sunrise);
    final sunsetMinutes = _minutesFromTime(sunset);
    if (sunriseMinutes == null || sunsetMinutes == null) {
      return const ('Later today', 'Later today');
    }
    final dayLength = sunsetMinutes - sunriseMinutes;
    if (dayLength <= 0) return const ('Later today', 'Later today');
    final noon = sunriseMinutes + (dayLength / 2).round();
    final muhurat = (dayLength / 15).round();
    return (
      _formatMinutes(noon - muhurat ~/ 2),
      _formatMinutes(noon + muhurat ~/ 2),
    );
  }

  static int? _minutesFromTime(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value.trim());
    if (match == null) return null;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) return null;
    return hour * 60 + minute;
  }

  static String _formatMinutes(int minutes) {
    final normalized = minutes % (24 * 60);
    final hour = normalized ~/ 60;
    final minute = normalized % 60;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  static Object? _deepFind(Object? source, String key) {
    if (source is Map) {
      if (source.containsKey(key)) return source[key];
      for (final value in source.values) {
        final found = _deepFind(value, key);
        if (found != null) return found;
      }
    }
    if (source is List) {
      for (final value in source) {
        final found = _deepFind(value, key);
        if (found != null) return found;
      }
    }
    return null;
  }

  static String _weekday(int weekday) {
    const names = [
      '',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[weekday];
  }

  static const _representativeNakshatraBySign = {
    'Aries': 1,
    'Taurus': 4,
    'Gemini': 6,
    'Cancer': 8,
    'Leo': 10,
    'Virgo': 13,
    'Libra': 15,
    'Scorpio': 17,
    'Sagittarius': 19,
    'Capricorn': 22,
    'Aquarius': 24,
    'Pisces': 27,
  };

  static String _panchangCacheKey(
    DateTime date,
    BirthLocation location,
    int hour,
  ) {
    final dayKey =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final locationKey =
        '${location.latitude.toStringAsFixed(3)}_${location.longitude.toStringAsFixed(3)}';
    final hourKey = hour.toString().padLeft(2, '0');
    return 'freeastro_v7_panchang_${dayKey}_${hourKey}h_$locationKey';
  }

  static String _rashiCacheKey({
    required DateTime dateOfBirth,
    required TimeOfDay time,
    required bool birthTimeUnknown,
    required BirthLocation location,
  }) {
    final dateKey =
        '${dateOfBirth.year.toString().padLeft(4, '0')}-${dateOfBirth.month.toString().padLeft(2, '0')}-${dateOfBirth.day.toString().padLeft(2, '0')}';
    final timeKey = birthTimeUnknown
        ? 'unknown'
        : '${time.hour.toString().padLeft(2, '0')}${time.minute.toString().padLeft(2, '0')}';
    final locationKey =
        '${location.latitude.toStringAsFixed(3)}_${location.longitude.toStringAsFixed(3)}';
    return 'freeastro_v2_rashi_${dateKey}_${timeKey}_$locationKey';
  }

  static String _compatibilityCacheKey({
    required ZodiacSign person1Sign,
    required ZodiacSign person2Sign,
    required String person1Name,
    required String person2Name,
  }) {
    final name1 = _cacheText(person1Name);
    final name2 = _cacheText(person2Name);
    return 'freeastro_v2_match_${person1Sign.name}_${person2Sign.name}_${name1}_$name2';
  }

  static String _natalChartCacheKey({
    required UserProfile profile,
    required TimeOfDay time,
    required BirthLocation location,
  }) {
    final dateKey =
        '${profile.dateOfBirth.year.toString().padLeft(4, '0')}-${profile.dateOfBirth.month.toString().padLeft(2, '0')}-${profile.dateOfBirth.day.toString().padLeft(2, '0')}';
    final timeKey = profile.birthTimeUnknown || profile.timeOfBirth == null
        ? 'unknown'
        : '${time.hour.toString().padLeft(2, '0')}${time.minute.toString().padLeft(2, '0')}';
    final locationKey =
        '${location.latitude.toStringAsFixed(3)}_${location.longitude.toStringAsFixed(3)}';
    return 'freeastro_v1_natal_chart_${dateKey}_${timeKey}_$locationKey';
  }

  static String _dailyLuckyCacheKey({
    required DateTime date,
    required String signName,
    required String locale,
  }) {
    final dayKey =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return 'freeastro_v5_daily_lucky_${dayKey}_${signName.toLowerCase()}_$locale';
  }

  static String _chartCity(String? place) {
    final text = place?.trim();
    if (text == null || text.isEmpty || text.toLowerCase() == 'null') {
      return 'Kolkata';
    }
    return text.split(',').first.trim();
  }

  static String _cacheText(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  Future<Panchang?> _readCachedPanchang(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return _panchangFromCache(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCachedPanchang(String key, Panchang panchang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(_panchangToCache(panchang)));
  }

  Future<RashiCalculationResult?> _readCachedRashi(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final signName = decoded['sign']?.toString();
      if (signName == null || signName.isEmpty) return null;
      return RashiCalculationResult(
        sign: getZodiacSignByName(signName),
        method: decoded['method']?.toString() ?? 'Cached FreeAstroAPI result.',
        nakshatra: decoded['nakshatra']?.toString(),
        pada: _asInt(decoded['pada']),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCachedRashi(
    String key,
    RashiCalculationResult result,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      key,
      jsonEncode({
        'sign': result.sign.name,
        'method': result.method,
        'nakshatra': result.nakshatra,
        'pada': result.pada,
      }),
    );
  }

  Future<String?> _readCachedString(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCachedString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<Compatibility?> _readCachedCompatibility(
    String key, {
    required ZodiacSign person1Sign,
    required ZodiacSign person2Sign,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return _compatibilityFromCache(
        decoded,
        person1Sign: person1Sign,
        person2Sign: person2Sign,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCachedCompatibility(
    String key,
    Compatibility compatibility,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      key,
      jsonEncode(_compatibilityToCache(compatibility)),
    );
  }

  Future<DailyLuckyForecast?> _readCachedDailyLucky(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final colors = decoded['luckyColors'] is List
          ? (decoded['luckyColors'] as List)
                .whereType<Map>()
                .map(
                  (item) => LuckyColorForecast(
                    label: item['label']?.toString() ?? 'Gold',
                    hex: item['hex']?.toString() ?? '#F59E0B',
                  ),
                )
                .toList()
          : const <LuckyColorForecast>[];
      return DailyLuckyForecast(
        luckyNumbers: decoded['luckyNumbers'] is List
            ? (decoded['luckyNumbers'] as List)
                  .map(_asInt)
                  .whereType<int>()
                  .take(3)
                  .toList()
            : const <int>[],
        luckyColors: colors.take(3).toList(),
        luckyAlphabets: _stringList(decoded['luckyAlphabets']).take(3).toList(),
        lifeAreas: decoded['lifeAreas'] is List
            ? (decoded['lifeAreas'] as List)
                  .whereType<Map>()
                  .map(
                    (item) => LifeAreaForecast(
                      key: item['key']?.toString() ?? '',
                      score: _asInt(item['score']) ?? 0,
                      detail: item['detail']?.toString() ?? '',
                    ),
                  )
                  .where(
                    (item) => item.key.isNotEmpty && item.detail.isNotEmpty,
                  )
                  .toList()
            : const <LifeAreaForecast>[],
        adviceItems: _stringList(decoded['adviceItems']).take(4).toList(),
        dontItems: _stringList(decoded['dontItems']).take(4).toList(),
        prediction: decoded['prediction']?.toString() ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCachedDailyLucky(
    String key,
    DailyLuckyForecast forecast,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      key,
      jsonEncode({
        'luckyNumbers': forecast.luckyNumbers,
        'luckyColors': forecast.luckyColors
            .map((color) => {'label': color.label, 'hex': color.hex})
            .toList(),
        'luckyAlphabets': forecast.luckyAlphabets,
        'lifeAreas': forecast.lifeAreas
            .map(
              (area) => {
                'key': area.key,
                'score': area.score,
                'detail': area.detail,
              },
            )
            .toList(),
        'adviceItems': forecast.adviceItems,
        'dontItems': forecast.dontItems,
        'prediction': forecast.prediction,
      }),
    );
  }

  static Compatibility _compatibilityFromCache(
    Map<String, dynamic> data, {
    required ZodiacSign person1Sign,
    required ZodiacSign person2Sign,
  }) {
    return Compatibility(
      sign1: person1Sign,
      sign2: person2Sign,
      overallScore: _asInt(data['overallScore']) ?? 50,
      loveScore: _asInt(data['loveScore']) ?? 50,
      friendshipScore: _asInt(data['friendshipScore']) ?? 50,
      marriageScore: _asInt(data['marriageScore']) ?? 50,
      communicationScore: _asInt(data['communicationScore']) ?? 80,
      trustScore: _asInt(data['trustScore']) ?? 85,
      strengths: _stringList(data['strengths']),
      weaknesses: _stringList(data['weaknesses']),
      overview: data['overview']?.toString() ?? '',
      recommendation: data['recommendation']?.toString(),
    );
  }

  static Map<String, dynamic> _compatibilityToCache(
    Compatibility compatibility,
  ) {
    return {
      'overallScore': compatibility.overallScore,
      'loveScore': compatibility.loveScore,
      'friendshipScore': compatibility.friendshipScore,
      'marriageScore': compatibility.marriageScore,
      'communicationScore': compatibility.communicationScore,
      'trustScore': compatibility.trustScore,
      'strengths': compatibility.strengths,
      'weaknesses': compatibility.weaknesses,
      'overview': compatibility.overview,
      'recommendation': compatibility.recommendation,
    };
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const <String>[];
    return value.map((item) => item.toString()).toList(growable: false);
  }

  static Panchang _panchangFromCache(Map<String, dynamic> data) {
    final paksha = data['paksha']?.toString() ?? 'Paksha';
    final tithiNumber =
        _asInt(data['tithiNumber']) ??
        _tithiNumberFromName(data['tithi']?.toString()) ??
        1;
    final lunarDay =
        _asInt(data['lunarDay']) ?? _lunarDayFromTithi(tithiNumber, paksha);

    return Panchang(
      date: DateTime.parse(data['date']?.toString() ?? ''),
      tithi: data['tithi']?.toString() ?? 'Tithi',
      tithiEndTime: data['tithiEndTime']?.toString() ?? '--',
      nakshatra: data['nakshatra']?.toString() ?? 'Nakshatra',
      nakshatraEndTime: data['nakshatraEndTime']?.toString() ?? '--',
      yoga: data['yoga']?.toString() ?? 'Yoga',
      yogaEndTime: data['yogaEndTime']?.toString() ?? '--',
      karana: data['karana']?.toString() ?? 'Karana',
      karanaEndTime: data['karanaEndTime']?.toString() ?? '--',
      sunrise: _fallbackTime(data['sunrise']),
      sunset: _fallbackTime(data['sunset']),
      moonrise: _fallbackTime(data['moonrise']),
      rahuKaal: _fallbackTime(data['rahuKaal']),
      rahuKaalEnd: _fallbackTime(data['rahuKaalEnd']),
      abhijitMuhurat: _fallbackTime(data['abhijitMuhurat']),
      abhijitMuhuratEnd: _fallbackTime(data['abhijitMuhuratEnd']),
      moonSign: data['moonSign']?.toString() ?? 'Unknown',
      sunSign: data['sunSign']?.toString() ?? 'Unknown',
      solarSunSign:
          data['solarSunSign']?.toString() ??
          data['sunSign']?.toString() ??
          'Unknown',
      solarSunDegree: _asDouble(data['solarSunDegree']) ?? 0,
      paksha: paksha,
      lunarMonth: data['lunarMonth']?.toString() ?? 'Panchang',
      tithiNumber: tithiNumber,
      lunarDay: lunarDay,
      vikramSamvat: _asInt(data['vikramSamvat']),
      weekday: data['weekday']?.toString() ?? 'Weekday',
    );
  }

  static Map<String, dynamic> _panchangToCache(Panchang panchang) {
    return {
      'date': panchang.date.toIso8601String(),
      'tithi': panchang.tithi,
      'tithiEndTime': panchang.tithiEndTime,
      'nakshatra': panchang.nakshatra,
      'nakshatraEndTime': panchang.nakshatraEndTime,
      'yoga': panchang.yoga,
      'yogaEndTime': panchang.yogaEndTime,
      'karana': panchang.karana,
      'karanaEndTime': panchang.karanaEndTime,
      'sunrise': panchang.sunrise,
      'sunset': panchang.sunset,
      'moonrise': panchang.moonrise,
      'rahuKaal': panchang.rahuKaal,
      'rahuKaalEnd': panchang.rahuKaalEnd,
      'abhijitMuhurat': panchang.abhijitMuhurat,
      'abhijitMuhuratEnd': panchang.abhijitMuhuratEnd,
      'moonSign': panchang.moonSign,
      'sunSign': panchang.sunSign,
      'solarSunSign': panchang.solarSunSign,
      'solarSunDegree': panchang.solarSunDegree,
      'paksha': panchang.paksha,
      'lunarMonth': panchang.lunarMonth,
      'tithiNumber': panchang.tithiNumber,
      'lunarDay': panchang.lunarDay,
      'vikramSamvat': panchang.vikramSamvat,
      'weekday': panchang.weekday,
    };
  }

  static Map<String, dynamic> _buildRashiNoirVedicChartPayload({
    required UserProfile profile,
    required TimeOfDay time,
    required BirthLocation location,
    required String format,
    int size = 700,
  }) {
    return {
      'year': profile.dateOfBirth.year,
      'month': profile.dateOfBirth.month,
      'day': profile.dateOfBirth.day,
      'hour': time.hour,
      'minute': time.minute,
      'city': _chartCity(profile.placeOfBirth),
      'lat': location.latitude,
      'lng': location.longitude,
      'tz_str': 'Asia/Kolkata',
      'ayanamsha': 'lahiri',
      'house_system': 'whole_sign',
      'node_type': 'mean',
      'divisions': [1],
      'chart_style': 'north_indian',
      'format': format,
      'size': size,
      if (format == 'png') 'png_quality_scale': 2.0,
      'theme_type': 'dark',
      'body_types': ['ascendant', 'classical_grahas', 'nodes'],
      'display_settings': _rashiNoirVedicDisplaySettings,
      'chart_config': _rashiNoirVedicChartConfig,
      'custom_theme': _rashiNoirVedicTheme,
    };
  }

  static const Map<String, bool> _rashiNoirVedicDisplaySettings = {
    'titles': true,
    'subtitles': false,
    'division_badge': false,
    'sign_labels': true,
  };

  static const Map<String, dynamic> _rashiNoirVedicChartConfig = {
    'sign_label_mode': 'astrofont',
    'sign_label_position': 'corners',
    'sign_label_offsets': <String, dynamic>{},
    'body_visual_offsets': <String, dynamic>{},
    'sign_glyph_scale': 0.9,
    'sign_glyph_weight': '300',
    'body_label_mode': 'visual',
    'body_visual_size': 24.5,
    'body_visual_glyphs': false,
    'body_visual_stroke': '#FFFFFF',
    'body_visual_stroke_width': 1.1,
    'panel_border_width': 1.2,
    'grid_line_width': 2.1,
    'outer_line_width': 3,
  };

  static const Map<String, String> _rashiNoirVedicTheme = {
    'background': '#101114',
    'panel_background': '#101114',
    'panel_border': '#8C6B24',
    'grid': '#C4922E',
    'outer_line': '#D86F72',
    'sign_text': '#F08A8E',
    'body_text': '#F8F1E7',
    'ascendant_text': '#F8F1E7',
    'title_text': '#F8F1E7',
  };

  static const Map<String, bool> _natalChartDisplaySettings = {
    'sun': true,
    'moon': true,
    'mercury': true,
    'venus': true,
    'mars': true,
    'jupiter': true,
    'saturn': true,
    'uranus': true,
    'neptune': true,
    'pluto': true,
    'north_node': true,
    'south_node': false,
    'chiron': true,
    'chiron_invisible_door': false,
    'chiron_visible_door': false,
    'lilith': true,
    'true_lilith': false,
    'eris': false,
    'eros': false,
    'ceres': false,
    'pallas': false,
    'juno': false,
    'vesta': false,
    'asc': true,
    'dsc': false,
    'mc': true,
    'ic': false,
    'part_of_fortune': false,
  };

  static const Map<String, dynamic> _natalChartConfig = {
    'chart_background': '#0B0710',
    'planet_color_mode': 'body',
    'custom_planet_color': '#EDE8F8',
    'custom_sign_color': '#D8B96A',
    'custom_house_color': '#E5E7EB',
    'degree_label_color': '#EDE8F8',
    'custom_sign_bg_color': '#16111D',
    'custom_house_bg_color': '#100A16',
    'custom_sign_colors': [
      '#EF4444',
      '#D9A441',
      '#FACC15',
      '#38BDF8',
      '#F97316',
      '#34D399',
      '#FBBF24',
      '#A855F7',
      '#F43F5E',
      '#C08430',
      '#8B5CF6',
      '#60A5FA',
    ],
    'custom_sign_glyph_colors': <String, String>{},
    'custom_planet_colors': <String, String>{},
    'custom_house_colors': [
      '#111827',
      '#111827',
      '#111827',
      '#111827',
      '#111827',
      '#111827',
      '#111827',
      '#111827',
      '#111827',
      '#111827',
      '#111827',
      '#111827',
    ],
    'sign_line_color': '#8B6FB3',
    'house_line_color': '#8B6FB3',
    'sign_ring_inner_color': '#8B6FB3',
    'sign_ring_outer_color': '#8B6FB3',
    'house_ring_inner_color': '#8B6FB3',
    'house_ring_outer_color': '#8B6FB3',
    'asc_line_color': '#A78BFA',
    'dsc_line_color': '#A78BFA',
    'mc_line_color': '#A78BFA',
    'ic_line_color': '#A78BFA',
    'sign_tick_color': '#8B6FB3',
    'long_tick_color': '#8B6FB3',
    'short_tick_color': '#8B6FB3',
    'planet_connector_color': '#EDE8F8',
    'aspect_conjunction_color': '#FBBF24',
    'aspect_opposition_color': '#F472B6',
    'aspect_trine_color': '#3B82F6',
    'aspect_square_color': '#EF4444',
    'aspect_sextile_color': '#34D399',
    'aspect_quincunx_color': '#A78BFA',
    'sign_ring_thickness_fraction': 0.16,
    'house_ring_thickness_fraction': 0.05,
    'center_disk_fraction': 0.45,
    'planet_symbol_scale': 0.35,
    'planet_backing_style': 'halo',
    'planet_radius_offset': 0,
    'round_planet_glyphs': false,
    'sign_symbol_scale': 0.6,
    'round_sign_wheel_glyphs': false,
    'house_number_scale': 0.25,
    'degree_label_scale': 0.6,
    'degree_label_degree_scale': 1,
    'degree_label_minute_scale': 1,
    'degree_label_sign_scale': 1.25,
    'degree_label_row_gap': 1.55,
    'angle_label_radius_offset': 0,
    'french_planet_radius_offset': 0,
    'long_sign_tick_length': 8,
    'short_sign_tick_length': 3,
    'sign_line_width': 1,
    'house_line_width': 0.75,
    'sign_ring_inner_width': 1,
    'sign_ring_outer_width': 1,
    'house_ring_inner_width': 0.75,
    'house_ring_outer_width': 0.75,
    'asc_line_width': 1.5,
    'dsc_line_width': 1.5,
    'mc_line_width': 1.5,
    'ic_line_width': 1.5,
    'sign_tick_width': 0.35,
    'long_sign_tick_width': 0.5,
    'short_sign_tick_width': 0.35,
    'planet_connector_width': 1,
    'aspect_conjunction_width': 1.5,
    'aspect_opposition_width': 1.5,
    'aspect_trine_width': 1.25,
    'aspect_square_width': 1.35,
    'aspect_sextile_width': 1.15,
    'aspect_quincunx_width': 1,
    'show_sign_background': true,
    'show_house_background': false,
    'sign_background_opacity': 0.18,
    'house_background_opacity': 0.1,
    'show_planet_connectors': true,
    'planet_connector_scope': 'all',
    'show_synastry_inner_planet_guides': false,
    'planet_connector_opacity': 0.6,
    'show_aspect_symbols': false,
    'show_aspect_lines': true,
    'show_house_ring': true,
    'show_house_numbers': true,
    'show_house_separators': true,
    'show_house_ring_circles': true,
    'show_sign_ticks': true,
    'show_retrograde_markers': false,
    'show_degree_labels': true,
    'show_angle_labels': true,
    'avoid_angle_label_collisions': true,
    'angle_label_style': 'international',
    'show_horoscope_shape': false,
    'horoscope_shape_style': 'subtle',
    'horoscope_shape_color': '#D97706',
    'horoscope_shape_label': true,
    'embed_horoscope_shape_metadata': true,
    'show_pattern_overlays': false,
    'pattern_overlay_style': 'subtle',
    'pattern_overlay_labels': false,
    'pattern_overlay_max_items': 4,
    'embed_pattern_metadata': false,
    'angle_marker_style': 'glyph',
    'angle_line_span': 'wheel',
    'show_angle_labels_with_french_arrows': true,
    'retrograde_marker_style': 'R',
    'degree_label_format': 'degree',
    'degree_label_precision': 0,
    'houses_inside_planets': true,
    'french_style': false,
    'show_color_background': false,
  };
}
