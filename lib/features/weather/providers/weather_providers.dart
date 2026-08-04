import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/open_meteo_weather_service.dart';
import '../../profile/providers/profile_providers.dart';

class WeatherLocationController extends StateNotifier<WeatherLocation?> {
  WeatherLocationController(this._service) : super(null) {
    _restore();
  }

  final OpenMeteoWeatherService _service;

  Future<void> _restore() async {
    state = await _service.loadSavedLocation();
  }

  Future<void> select(WeatherLocation location) async {
    state = location;
    await _service.saveSelectedLocation(location);
  }

  Future<void> useDeviceLocation() async {
    final device = await _service.fetchDeviceLocation();
    if (device != null) {
      await select(device);
    }
  }

  Future<void> useProfilePlace(String? place) async {
    await select(await _service.locationFromProfilePlace(place));
  }

  Future<void> clearSaved() async {
    state = null;
    await _service.saveSelectedLocation(null);
  }
}

final weatherLocationControllerProvider =
    StateNotifierProvider<WeatherLocationController, WeatherLocation?>((ref) {
      return WeatherLocationController(OpenMeteoWeatherService.instance);
    });

final weatherForecastProvider = FutureProvider.autoDispose<WeatherForecast>((
  ref,
) async {
  final profile = ref.watch(profileProvider);
  final selected = ref.watch(weatherLocationControllerProvider);
  return OpenMeteoWeatherService.instance.fetchForecast(
    profilePlace: profile.placeOfBirth,
    preferDeviceLocation: selected == null,
    overrideLocation: selected,
  );
});

final weatherLocationSearchProvider = FutureProvider.autoDispose
    .family<List<GeocodingSearchResult>, String>((ref, query) {
      return OpenMeteoWeatherService.instance.searchLocations(query);
    });
