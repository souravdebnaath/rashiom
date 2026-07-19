import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/horoscope/data/models/zodiac_sign.dart';
import '../../features/horoscope/data/zodiac_signs.dart';
import '../../features/horoscope/services/rashi_calculator.dart';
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

class FreeAstrologyApiService {
  FreeAstrologyApiService._();

  static final instance = FreeAstrologyApiService._();

  static const _firebaseAstroApiBaseUrl = String.fromEnvironment(
    'FIREBASE_ASTRO_API_BASE_URL',
  );
  static const _supabaseAstroApiBaseUrl = String.fromEnvironment(
    'SUPABASE_ASTRO_API_BASE_URL',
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
    final now = DateTime.now();
    final location = resolveIndianLocation(profile.placeOfBirth ?? '');
    final time = TimeOfDay(hour: now.hour, minute: now.minute);
    final cacheKey = _panchangCacheKey(now, location);
    final cached = await _readCachedPanchang(cacheKey);
    if (cached != null) return cached;

    try {
      final response = await _postAstro('vedic/panchang', {
        'year': now.year,
        'month': now.month,
        'day': now.day,
        'hour': time.hour,
        'minute': time.minute,
        'lat': location.latitude,
        'lng': location.longitude,
        'tz_str': 'Asia/Kolkata',
        'ayanamsha': 'lahiri',
        'house_system': 'whole_sign',
        'node_type': 'mean',
      });
      final panchang = _panchangFromFreeAstro(response, now);
      await _writeCachedPanchang(cacheKey, panchang);
      return panchang;
    } catch (_) {
      throw const FormatException('FreeAstroAPI V2 panchang failed');
    }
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

  Future<String> fetchNatalChartSvg(UserProfile profile) async {
    final time = profile.birthTimeUnknown || profile.timeOfBirth == null
        ? const TimeOfDay(hour: 12, minute: 0)
        : profile.timeOfBirth!;
    final location = resolveIndianLocation(profile.placeOfBirth ?? '');
    final cacheKey = _natalChartCacheKey(
      profile: profile,
      time: time,
      location: location,
    );
    final cached = await _readCachedString(cacheKey);
    if (cached != null && cached.trim().startsWith('<svg')) return cached;

    if (_freeAstroApiKey.isEmpty) {
      throw const FormatException('Missing FREE_ASTRO_API_KEY.');
    }

    final payload = <String, dynamic>{
      'name': profile.name.trim().isEmpty ? 'RashiOm User' : profile.name,
      'year': profile.dateOfBirth.year,
      'month': profile.dateOfBirth.month,
      'day': profile.dateOfBirth.day,
      'hour': time.hour,
      'minute': time.minute,
      'time_known': !profile.birthTimeUnknown && profile.timeOfBirth != null,
      'city': _chartCity(profile.placeOfBirth),
      'lat': location.latitude,
      'lng': location.longitude,
      'tz_str': 'Asia/Kolkata',
      'house_system': 'placidus',
      'zodiac_type': 'tropical',
      'format': 'svg',
      'theme_type': 'light',
      'size': 900,
      'show_metadata': false,
      'display_settings': _natalChartDisplaySettings,
      'chart_config': _natalChartConfig,
    };

    final raw = await _postRaw(
      Uri.parse('$_freeAstroV1BaseUrl/natal/chart/'),
      headers: const {
        'Content-Type': 'application/json',
        'x-api-key': _freeAstroApiKey,
      },
      body: payload,
      errorLabel: 'FreeAstroAPI natal chart failed',
    );
    final svg = _extractSvg(raw);
    await _writeCachedString(cacheKey, svg);
    return svg;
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

  Future<String> _postRaw(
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
    return response.body;
  }

  static String _extractSvg(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('<svg') || trimmed.startsWith('<?xml')) {
      return trimmed;
    }
    final decoded = jsonDecode(trimmed);
    final svg = _deepFindSvg(decoded);
    final svgStart = svg?.trimLeft() ?? '';
    if (svg == null ||
        (!svgStart.startsWith('<svg') && !svgStart.startsWith('<?xml'))) {
      throw const FormatException('SVG missing from natal chart response');
    }
    return svg;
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
    return _findPlanet(response, name.toLowerCase());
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
    DateTime date,
  ) {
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
    final requestMoon = _map(requestTime['moon_sign']);
    final requestSun = _map(requestTime['sun_sign']);
    final sunrise = _timeOnly(response['sunrise']);
    final sunset = _timeOnly(response['sunset']);
    final abhijit = _abhijitFromSunriseSunset(sunrise, sunset);

    return Panchang(
      date: date,
      tithi: _titleCase(tithi['name']) ?? 'Tithi',
      tithiEndTime: _timeOnly(tithi['ends_at']),
      nakshatra: _titleCase(nakshatra['name']) ?? 'Nakshatra',
      nakshatraEndTime: _timeOnly(nakshatra['ends_at']),
      yoga: _titleCase(yoga['name']) ?? 'Yoga',
      yogaEndTime: _timeOnly(yoga['ends_at']),
      karana: _titleCase(karana['name']) ?? 'Karana',
      karanaEndTime: _timeOnly(karana['ends_at']),
      sunrise: sunrise,
      sunset: sunset,
      moonrise: _fallbackTime(_timeOnly(_deepFind(response, 'moonrise'))),
      rahuKaal: _timeOnly(rahu['start']),
      rahuKaalEnd: _timeOnly(rahu['end']),
      abhijitMuhurat: abhijit.$1,
      abhijitMuhuratEnd: abhijit.$2,
      moonSign: _titleCase(requestMoon['name']) ?? 'Unknown',
      sunSign: _titleCase(requestSun['name']) ?? 'Unknown',
      paksha: _titleCase(tithi['paksha']) ?? 'Paksha',
      lunarMonth: _titleCase(lunarMonth['name']) ?? 'Panchang',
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
    final match = RegExp(r'(\d{2}:\d{2})').firstMatch(text);
    return match?.group(1) ?? '--';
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

  static String _panchangCacheKey(DateTime date, BirthLocation location) {
    final dayKey =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final locationKey =
        '${location.latitude.toStringAsFixed(3)}_${location.longitude.toStringAsFixed(3)}';
    return 'freeastro_v2_panchang_${dayKey}_$locationKey';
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

  static String _chartCity(String? place) {
    final text = place?.trim();
    if (text == null || text.isEmpty) return 'Kolkata';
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
      paksha: data['paksha']?.toString() ?? 'Paksha',
      lunarMonth: data['lunarMonth']?.toString() ?? 'Panchang',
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
      'paksha': panchang.paksha,
      'lunarMonth': panchang.lunarMonth,
      'weekday': panchang.weekday,
    };
  }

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
    'custom_planet_color': '#EDE8F8',
    'custom_sign_color': '#D8B96A',
    'custom_house_color': '#E5E7EB',
    'degree_label_color': '#EDE8F8',
    'custom_sign_bg_color': '#16111D',
    'custom_house_bg_color': '#00000000',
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
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
      '#00000000',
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
    'planet_backing_style': 'disk',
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
    'sign_background_opacity': 0.18,
    'house_background_opacity': 0.1,
    'show_planet_connectors': true,
    'planet_connector_scope': 'all',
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
