import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'free_astrology_api_service.dart';

enum WeatherVisual {
  sunny,
  partlyCloudy,
  cloudy,
  overcast,
  fog,
  drizzle,
  rain,
  heavyRain,
  snow,
  thunderstorm,
  night,
  nightCloudy,
}

class WeatherSnapshot {
  final double temperatureC;
  final int weatherCode;
  final int cloudCover;
  final double rainMm;
  final bool isDay;

  const WeatherSnapshot({
    required this.temperatureC,
    required this.weatherCode,
    required this.cloudCover,
    required this.rainMm,
    required this.isDay,
  });

  WeatherVisual get visual =>
      OpenMeteoWeatherService.visualForCode(weatherCode, isDay: isDay);
}

class WeatherLocation {
  final double latitude;
  final double longitude;
  final String cityName;
  final String? adminArea;
  final bool fromDevice;

  const WeatherLocation({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    this.adminArea,
    this.fromDevice = false,
  });

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'cityName': cityName,
    'adminArea': adminArea,
    'fromDevice': fromDevice,
  };

  factory WeatherLocation.fromJson(Map<String, dynamic> json) {
    return WeatherLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      cityName: json['cityName'] as String? ?? '',
      adminArea: json['adminArea'] as String?,
      fromDevice: json['fromDevice'] as bool? ?? false,
    );
  }

  String displayLabel({String? profilePlace, String language = 'en'}) {
    if (_isHumanLabel(cityName)) return cityName.trim();
    if (adminArea != null && adminArea!.trim().isNotEmpty) {
      return adminArea!.trim();
    }
    final place = (profilePlace ?? '').trim();
    if (place.isNotEmpty) return OpenMeteoWeatherService._cityFromPlace(place);
    return OpenMeteoWeatherService._currentLocationLabel(language);
  }

  bool get needsLabelRefresh =>
      !_isHumanLabel(cityName) &&
      (adminArea == null || adminArea!.trim().isEmpty);

  WeatherLocation copyWith({
    String? cityName,
    String? adminArea,
    bool? fromDevice,
  }) {
    return WeatherLocation(
      latitude: latitude,
      longitude: longitude,
      cityName: cityName ?? this.cityName,
      adminArea: adminArea ?? this.adminArea,
      fromDevice: fromDevice ?? this.fromDevice,
    );
  }

  static bool _isHumanLabel(String value) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty && !_looksLikeCoords(trimmed);
  }

  static bool _looksLikeCoords(String value) {
    return RegExp(r'^-?\d+\.\d+\s*,\s*-?\d+\.\d+$').hasMatch(value.trim());
  }
}

class GeocodingSearchResult {
  final String name;
  final String? adminArea;
  final String? country;
  final double latitude;
  final double longitude;

  const GeocodingSearchResult({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.adminArea,
    this.country,
  });

  String get subtitle {
    final parts = [adminArea, country].whereType<String>().where((p) => p.isNotEmpty);
    return parts.join(', ');
  }

  WeatherLocation toWeatherLocation() => WeatherLocation(
    latitude: latitude,
    longitude: longitude,
    cityName: name,
    adminArea: adminArea,
  );
}

class WeatherHourlyPoint {
  final DateTime time;
  final double temperatureC;
  final int weatherCode;
  final int precipitationProbability;
  final bool isDay;

  const WeatherHourlyPoint({
    required this.time,
    required this.temperatureC,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.isDay,
  });
}

class WeatherDailyPoint {
  final DateTime date;
  final double maxTempC;
  final double minTempC;
  final int weatherCode;
  final int precipitationProbability;
  final double precipitationSumMm;
  final String sunrise;
  final String sunset;
  final double uvIndexMax;
  final double windSpeedMaxKmh;

  const WeatherDailyPoint({
    required this.date,
    required this.maxTempC,
    required this.minTempC,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.precipitationSumMm,
    required this.sunrise,
    required this.sunset,
    required this.uvIndexMax,
    required this.windSpeedMaxKmh,
  });
}

class WeatherForecast {
  final WeatherLocation location;
  final double temperatureC;
  final double feelsLikeC;
  final int weatherCode;
  final bool isDay;
  final double maxTempToday;
  final double minTempToday;
  final double windSpeedKmh;
  final int windDirection;
  final int humidity;
  final double uvIndex;
  final double surfacePressure;
  final String sunrise;
  final String sunset;
  final List<WeatherHourlyPoint> hourly;
  final List<WeatherHourlyPoint> hourlyUpcoming;
  final List<WeatherDailyPoint> daily;

  const WeatherForecast({
    required this.location,
    required this.temperatureC,
    required this.feelsLikeC,
    required this.weatherCode,
    required this.isDay,
    required this.maxTempToday,
    required this.minTempToday,
    required this.windSpeedKmh,
    required this.windDirection,
    required this.humidity,
    required this.uvIndex,
    required this.surfacePressure,
    required this.sunrise,
    required this.sunset,
    required this.hourly,
    required this.hourlyUpcoming,
    required this.daily,
  });
}

class OpenMeteoWeatherService {
  OpenMeteoWeatherService._();

  static final instance = OpenMeteoWeatherService._();

  static const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';
  static const _reverseGeocodeUrl =
      'https://geocoding-api.open-meteo.com/v1/reverse';
  static const _searchGeocodeUrl =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const _savedLocationKey = 'weather_selected_location_v1';
  static const _cacheTtl = Duration(minutes: 20);

  Future<WeatherSnapshot> fetchCurrentWeather(String? place) async {
    final forecast = await fetchForecast(profilePlace: place);
    return WeatherSnapshot(
      temperatureC: forecast.temperatureC,
      weatherCode: forecast.weatherCode,
      cloudCover: 0,
      rainMm: 0,
      isDay: forecast.isDay,
    );
  }

  Future<WeatherForecast> fetchForecast({
    String? profilePlace,
    bool preferDeviceLocation = true,
    WeatherLocation? overrideLocation,
  }) async {
    final WeatherLocation location;
    if (overrideLocation != null) {
      location = overrideLocation;
    } else {
      location = await resolveLocation(
        profilePlace: profilePlace,
        preferDevice: preferDeviceLocation,
      );
    }
    final cacheKey =
        'open_meteo_forecast_v3_${location.latitude.toStringAsFixed(3)}_${location.longitude.toStringAsFixed(3)}';
    final prefs = await SharedPreferences.getInstance();
    final cachedAt = prefs.getInt('${cacheKey}_at');
    final cachedRaw = prefs.getString(cacheKey);
    if (cachedAt != null &&
        cachedRaw != null &&
        DateTime.now().millisecondsSinceEpoch - cachedAt <
            _cacheTtl.inMilliseconds) {
      try {
        return _parseForecast(
          jsonDecode(cachedRaw) as Map<String, dynamic>,
          location,
        );
      } catch (_) {
        // fall through to network
      }
    }

    final uri = Uri.parse(_forecastUrl).replace(
      queryParameters: {
        'latitude': location.latitude.toStringAsFixed(4),
        'longitude': location.longitude.toStringAsFixed(4),
        'timezone': 'auto',
        'forecast_days': '8',
        'current': [
          'temperature_2m',
          'relative_humidity_2m',
          'apparent_temperature',
          'is_day',
          'weather_code',
          'surface_pressure',
          'wind_speed_10m',
          'wind_direction_10m',
        ].join(','),
        'hourly': [
          'temperature_2m',
          'precipitation_probability',
          'weather_code',
          'is_day',
        ].join(','),
        'daily': [
          'weather_code',
          'temperature_2m_max',
          'temperature_2m_min',
          'precipitation_probability_max',
          'precipitation_sum',
          'sunrise',
          'sunset',
          'uv_index_max',
          'wind_speed_10m_max',
        ].join(','),
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Weather request failed (${response.statusCode})');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    await prefs.setString(cacheKey, jsonEncode(payload));
    await prefs.setInt(
      '${cacheKey}_at',
      DateTime.now().millisecondsSinceEpoch,
    );
    return _parseForecast(payload, location);
  }

  Future<List<GeocodingSearchResult>> searchLocations(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final uri = Uri.parse(_searchGeocodeUrl).replace(
      queryParameters: {
        'name': trimmed,
        'count': '12',
        'language': 'en',
        'format': 'json',
      },
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return const [];

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final results = payload['results'] as List<dynamic>? ?? [];
    return results.map((raw) {
      final item = raw as Map<String, dynamic>;
      return GeocodingSearchResult(
        name: (item['name'] as String?)?.trim() ?? '',
        adminArea: (item['admin1'] as String?)?.trim(),
        country: (item['country'] as String?)?.trim(),
        latitude: (item['latitude'] as num).toDouble(),
        longitude: (item['longitude'] as num).toDouble(),
      );
    }).where((item) => item.name.isNotEmpty).toList();
  }

  Future<WeatherLocation?> loadSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedLocationKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      var location = WeatherLocation.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      if (WeatherLocation._looksLikeCoords(location.cityName)) {
        location = location.copyWith(cityName: '');
      }
      if (location.needsLabelRefresh) {
        location = await enrichLocationLabel(location);
        await saveSelectedLocation(location);
      }
      return location;
    } catch (_) {
      return null;
    }
  }

  Future<WeatherLocation> enrichLocationLabel(WeatherLocation location) async {
    if (!location.needsLabelRefresh) return location;
    final geocoded = await _reverseGeocode(
      location.latitude,
      location.longitude,
    );
    if (geocoded.name.isEmpty && geocoded.adminArea == null) {
      return location;
    }
    return location.copyWith(
      cityName: geocoded.name.isNotEmpty ? geocoded.name : location.cityName,
      adminArea: geocoded.adminArea ?? location.adminArea,
    );
  }

  Future<void> saveSelectedLocation(WeatherLocation? location) async {
    final prefs = await SharedPreferences.getInstance();
    if (location == null) {
      await prefs.remove(_savedLocationKey);
      return;
    }
    await prefs.setString(_savedLocationKey, jsonEncode(location.toJson()));
  }

  Future<WeatherLocation> locationFromProfilePlace(String? place) async {
    final normalized = (place ?? '').trim();
    final birthLocation = FreeAstrologyApiService.resolveIndianLocation(normalized);
    return WeatherLocation(
      latitude: birthLocation.latitude,
      longitude: birthLocation.longitude,
      cityName: _cityFromPlace(normalized),
      adminArea: _adminFromPlace(normalized),
    );
  }

  Future<WeatherLocation?> fetchDeviceLocation() => _tryDeviceLocation();

  Future<WeatherLocation> resolveLocation({
    String? profilePlace,
    bool preferDevice = true,
  }) async {
    if (preferDevice) {
      final deviceLocation = await _tryDeviceLocation();
      if (deviceLocation != null) return deviceLocation;
    }

    final place = (profilePlace ?? '').trim();
    final birthLocation = FreeAstrologyApiService.resolveIndianLocation(place);
    final cityName = _cityFromPlace(place);
    return WeatherLocation(
      latitude: birthLocation.latitude,
      longitude: birthLocation.longitude,
      cityName: cityName,
      adminArea: _adminFromPlace(place),
    );
  }

  Future<WeatherLocation?> _tryDeviceLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final geocoded = await _reverseGeocode(
        position.latitude,
        position.longitude,
      );
      return WeatherLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: geocoded.name,
        adminArea: geocoded.adminArea,
        fromDevice: true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<({String name, String? adminArea})> _reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.parse(_reverseGeocodeUrl).replace(
      queryParameters: {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'count': '1',
        'language': 'en',
        'format': 'json',
      },
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      return (name: '', adminArea: null);
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final results = payload['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      return (name: '', adminArea: null);
    }

    final first = results.first as Map<String, dynamic>;
    final name = _pickPlaceName(first);
    final admin = (first['admin1'] as String?)?.trim();
    return (
      name: name ?? '',
      adminArea: admin?.isNotEmpty == true ? admin : null,
    );
  }

  static String? _pickPlaceName(Map<String, dynamic> item) {
    for (final key in ['name', 'admin2', 'admin3', 'admin1']) {
      final value = (item[key] as String?)?.trim();
      if (value != null && value.isNotEmpty && !WeatherLocation._looksLikeCoords(value)) {
        return value;
      }
    }
    return null;
  }

  static String _currentLocationLabel(String language) {
    switch (language) {
      case 'bn':
        return 'বর্তমান অবস্থান';
      case 'hi':
        return 'वर्तमान स्थान';
      default:
        return 'Current location';
    }
  }

  WeatherForecast _parseForecast(
    Map<String, dynamic> payload,
    WeatherLocation location,
  ) {
    final current = payload['current'] as Map<String, dynamic>? ?? {};
    final hourly = payload['hourly'] as Map<String, dynamic>? ?? {};
    final daily = payload['daily'] as Map<String, dynamic>? ?? {};

    final hourlyTimes = (hourly['time'] as List<dynamic>? ?? [])
        .cast<String>();
    final hourlyTemps = (hourly['temperature_2m'] as List<dynamic>? ?? [])
        .cast<num>();
    final hourlyRain = (hourly['precipitation_probability'] as List<dynamic>? ??
            [])
        .cast<num>();
    final hourlyCodes = (hourly['weather_code'] as List<dynamic>? ?? [])
        .cast<num>();
    final hourlyDay = (hourly['is_day'] as List<dynamic>? ?? []).cast<num>();

    final now = DateTime.now();
    final hourlyPoints = <WeatherHourlyPoint>[];
    for (var i = 0; i < hourlyTimes.length; i++) {
      final time = DateTime.parse(hourlyTimes[i]);
      hourlyPoints.add(
        WeatherHourlyPoint(
          time: time,
          temperatureC: hourlyTemps[i].toDouble(),
          weatherCode: hourlyCodes[i].round(),
          precipitationProbability: _safePercent(hourlyRain.elementAtOrNull(i)),
          isDay: (hourlyDay.elementAtOrNull(i) ?? 1) == 1,
        ),
      );
    }

    final upcomingHourly = hourlyPoints
        .where((point) => !point.time.isBefore(now.subtract(const Duration(hours: 1))))
        .take(24)
        .toList();

    final dailyTimes = (daily['time'] as List<dynamic>? ?? []).cast<String>();
    final dailyMax = (daily['temperature_2m_max'] as List<dynamic>? ?? [])
        .cast<num>();
    final dailyMin = (daily['temperature_2m_min'] as List<dynamic>? ?? [])
        .cast<num>();
    final dailyCodes = (daily['weather_code'] as List<dynamic>? ?? [])
        .cast<num>();
    final dailyRain = (daily['precipitation_probability_max'] as List<dynamic>? ??
            [])
        .cast<num>();
    final dailyRainSum = (daily['precipitation_sum'] as List<dynamic>? ?? [])
        .cast<num>();
    final dailySunrise = (daily['sunrise'] as List<dynamic>? ?? [])
        .cast<String>();
    final dailySunset = (daily['sunset'] as List<dynamic>? ?? []).cast<String>();
    final dailyUv = (daily['uv_index_max'] as List<dynamic>? ?? []).cast<num>();
    final dailyWind = (daily['wind_speed_10m_max'] as List<dynamic>? ?? [])
        .cast<num>();

    final dailyPoints = <WeatherDailyPoint>[];
    for (var i = 0; i < dailyTimes.length; i++) {
      dailyPoints.add(
        WeatherDailyPoint(
          date: DateTime.parse(dailyTimes[i]),
          maxTempC: dailyMax[i].toDouble(),
          minTempC: dailyMin[i].toDouble(),
          weatherCode: dailyCodes[i].round(),
          precipitationProbability: _safePercent(dailyRain.elementAtOrNull(i)),
          precipitationSumMm: dailyRainSum.elementAtOrNull(i)?.toDouble() ?? 0,
          sunrise: _formatIsoTime(dailySunrise.elementAtOrNull(i) ?? ''),
          sunset: _formatIsoTime(dailySunset.elementAtOrNull(i) ?? ''),
          uvIndexMax: dailyUv.elementAtOrNull(i)?.toDouble() ?? 0,
          windSpeedMaxKmh: dailyWind.elementAtOrNull(i)?.toDouble() ?? 0,
        ),
      );
    }

    final today = dailyPoints.isNotEmpty ? dailyPoints.first : null;

    return WeatherForecast(
      location: location,
      temperatureC: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
      feelsLikeC: (current['apparent_temperature'] as num?)?.toDouble() ?? 0,
      weatherCode: (current['weather_code'] as num?)?.round() ?? 0,
      isDay: (current['is_day'] as num?)?.round() == 1,
      maxTempToday: today?.maxTempC ?? 0,
      minTempToday: today?.minTempC ?? 0,
      windSpeedKmh: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      windDirection: (current['wind_direction_10m'] as num?)?.round() ?? 0,
      humidity: (current['relative_humidity_2m'] as num?)?.round() ?? 0,
      uvIndex: today?.uvIndexMax ?? 0,
      surfacePressure: (current['surface_pressure'] as num?)?.toDouble() ?? 0,
      sunrise: today?.sunrise ?? '--',
      sunset: today?.sunset ?? '--',
      hourly: hourlyPoints,
      hourlyUpcoming: upcomingHourly,
      daily: dailyPoints,
    );
  }

  static int _safePercent(num? value) {
    if (value == null || value.isNaN) return 0;
    return value.round().clamp(0, 100);
  }

  static WeatherVisual visualForCode(int code, {required bool isDay}) {
    if (code == 0) return isDay ? WeatherVisual.sunny : WeatherVisual.night;
    if (code == 1) return isDay ? WeatherVisual.partlyCloudy : WeatherVisual.nightCloudy;
    if (code == 2) return isDay ? WeatherVisual.partlyCloudy : WeatherVisual.nightCloudy;
    if (code == 3) return isDay ? WeatherVisual.overcast : WeatherVisual.nightCloudy;
    if (code <= 48) return WeatherVisual.fog;
    if (code <= 55) return WeatherVisual.drizzle;
    if (code <= 57) return WeatherVisual.drizzle;
    if (code <= 65) return WeatherVisual.rain;
    if (code <= 67) return WeatherVisual.heavyRain;
    if (code <= 77) return WeatherVisual.snow;
    if (code <= 82) return WeatherVisual.rain;
    if (code <= 86) return WeatherVisual.snow;
    if (code <= 99) return WeatherVisual.thunderstorm;
    return WeatherVisual.cloudy;
  }

  static String weatherLabel(int code, {String language = 'en'}) {
    final en = _weatherLabelEn(code);
    if (language == 'bn') return _weatherLabelBn(code, fallback: en);
    if (language == 'hi') return _weatherLabelHi(code, fallback: en);
    return en;
  }

  static String windDirectionLabel(int degrees) {
    const labels = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((degrees + 22.5) % 360 / 45).floor();
    return labels[index];
  }

  static String windCategory(double kmh, {String language = 'en'}) {
    if (kmh < 6) {
      return language == 'bn'
          ? 'শান্ত'
          : language == 'hi'
          ? 'शांत'
          : 'Calm';
    }
    if (kmh < 12) {
      return language == 'bn'
          ? 'হালকা বাতাস'
          : language == 'hi'
          ? 'हल्की हवा'
          : 'Light breeze';
    }
    if (kmh < 20) {
      return language == 'bn'
          ? 'নরম বাতাস'
          : language == 'hi'
          ? 'मध्यम हवा'
          : 'Gentle breeze';
    }
    return language == 'bn'
        ? 'তীব্র বাতাস'
        : language == 'hi'
        ? 'तेज हवा'
        : 'Strong wind';
  }

  static String humidityCategory(int humidity, {String language = 'en'}) {
    if (humidity >= 85) {
      return language == 'bn'
          ? 'খুব উচ্চ আর্দ্রতা'
          : language == 'hi'
          ? 'बहुत अधिक नमी'
          : 'Very high humidity';
    }
    if (humidity >= 70) {
      return language == 'bn'
          ? 'উচ্চ আর্দ্রতা'
          : language == 'hi'
          ? 'उच्च नमी'
          : 'High humidity';
    }
    if (humidity >= 45) {
      return language == 'bn'
          ? 'স্বাভাবিক আর্দ্রতা'
          : language == 'hi'
          ? 'सामान्य नमी'
          : 'Comfortable humidity';
    }
    return language == 'bn'
        ? 'কম আর্দ্রতা'
        : language == 'hi'
        ? 'कम नमी'
        : 'Low humidity';
  }

  static String uvCategory(double uv, {String language = 'en'}) {
    if (uv <= 2) {
      return language == 'bn'
          ? 'খুবই কম (নিরাপদ)'
          : language == 'hi'
          ? 'बहुत कम (सुरक्षित)'
          : 'Very low (safe)';
    }
    if (uv <= 5) {
      return language == 'bn'
          ? 'মাঝারি'
          : language == 'hi'
          ? 'मध्यम'
          : 'Moderate';
    }
    if (uv <= 7) {
      return language == 'bn'
          ? 'উচ্চ'
          : language == 'hi'
          ? 'उच्च'
          : 'High';
    }
    return language == 'bn'
        ? 'খুবই উচ্চ (ঝুঁকিপূর্ণ)'
        : language == 'hi'
        ? 'बहुत उच्च (जोखिम)'
        : 'Very high (risky)';
  }

  static String pressureCategory(double hPa, {String language = 'en'}) {
    if (hPa >= 1013) {
      return language == 'bn'
          ? 'স্বাভাবিক চাপ'
          : language == 'hi'
          ? 'सामान्य दबाव'
          : 'Normal pressure';
    }
    if (hPa >= 1000) {
      return language == 'bn'
          ? 'হালকা চাপ'
          : language == 'hi'
          ? 'हल्का दबाव'
          : 'Slightly low';
    }
    return language == 'bn'
        ? 'নিম্ন চাপ'
        : language == 'hi'
        ? 'कम दबाव'
        : 'Low pressure';
  }

  static String _weatherLabelEn(int code) {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Fog';
    if (code <= 57) return 'Drizzle';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain showers';
    if (code <= 86) return 'Snow showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Cloudy';
  }

  static String _weatherLabelBn(int code, {required String fallback}) {
    if (code == 0) return 'পরিষ্কার আকাশ';
    if (code <= 3) return 'আংশিক মেঘলা';
    if (code <= 48) return 'কুয়াশা';
    if (code <= 57) return 'গুঁড়ি গুঁড়ি বৃষ্টি';
    if (code <= 67) return 'বৃষ্টি';
    if (code <= 77) return 'তুষার';
    if (code <= 82) return 'বৃষ্টি';
    if (code <= 86) return 'তুষারপাত';
    if (code <= 99) return 'বজ্রবৃষ্টি';
    return fallback;
  }

  static String _weatherLabelHi(int code, {required String fallback}) {
    if (code == 0) return 'साफ आसमान';
    if (code <= 3) return 'आंशिक बादल';
    if (code <= 48) return 'कोहरा';
    if (code <= 57) return 'बूंदाबांदी';
    if (code <= 67) return 'बारिश';
    if (code <= 77) return 'बर्फ';
    if (code <= 82) return 'बारिश';
    if (code <= 86) return 'बर्फबारी';
    if (code <= 99) return 'आंधी-तूफान';
    return fallback;
  }

  static String _formatIsoTime(String iso) {
    if (iso.isEmpty) return '--';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '--';
    var hour = dt.hour;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  static String _cityFromPlace(String place) {
    final trimmed = place.trim();
    if (trimmed.isEmpty) return 'Kolkata';
    final parts = trimmed.split(',');
    return parts.first.trim().isEmpty ? 'Kolkata' : parts.first.trim();
  }

  static String? _adminFromPlace(String place) {
    final parts = place.split(',');
    if (parts.length < 2) return null;
    return parts.sublist(1).join(',').trim();
  }

  static String _formatCoords(double lat, double lon) {
    return '${lat.toStringAsFixed(2)}, ${lon.toStringAsFixed(2)}';
  }
}

extension _ListSafeAccess<T> on List<T> {
  T? elementAtOrNull(int index) {
    if (index < 0 || index >= length) return null;
    return this[index];
  }
}
