import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../core/location/location_service.dart';
import '../core/preferences/unit_preferences.dart';
import '../repositories/weather_repository.dart';
import '../models/weather.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepository(ref.read(apiClientProvider)),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

final weatherViewModelProvider =
    AsyncNotifierProvider<WeatherViewModel, Weather>(WeatherViewModel.new);

// ── ViewModel ─────────────────────────────────────────────────────────────────

class WeatherViewModel extends AsyncNotifier<Weather> {
  /// Stores the last requested location string so the view can trigger a retry
  /// without needing to track the location itself.
  String? _lastLocation;

  /// Called automatically by Riverpod when the provider is first read.
  /// Fetches the device's current location (or fallback) and loads weather data.
  /// Also watches [unitGroupProvider] so a unit change automatically re-fetches
  /// with the new unit group.
  @override
  Future<Weather> build() async {
    // Watch unitGroup — Riverpod will rebuild (re-call build) whenever it changes.
    ref.watch(unitGroupProvider);

    final location = _lastLocation ??
        await ref.read(locationServiceProvider).getCurrentLocation();
    _lastLocation = location;
    return _fetch(location);
  }

  /// Manually fetch weather for [location] (e.g. from a search field or retry).
  /// Sets loading state immediately, then resolves to data or error via
  /// [AsyncValue.guard].
  Future<void> fetchWeather(String location) async {
    _lastLocation = location;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetch(location));
  }

  /// Delegates the actual network call to [WeatherRepository], forwarding the
  /// currently selected [UnitGroup] so the API returns data in the right units.
  Future<Weather> _fetch(String location) {
    final unitGroup = ref.read(unitGroupProvider);
    return ref
        .read(weatherRepositoryProvider)
        .fetchWeather(location, unitGroup: unitGroup);
  }
}
