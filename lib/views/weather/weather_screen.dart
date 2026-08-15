import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_constants.dart';
import '../../core/preferences/unit_preferences.dart';
import '../../models/favorite_location.dart';
import '../../models/weather.dart';
import '../../models/weather_day.dart';
import '../../viewmodels/weather_view_model.dart';
import '../../viewmodels/favorites_view_model.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/weather_screen_state.dart';
import '../../widgets/weather_day_card.dart';
import '../../widgets/weather_hour_card.dart';
import '../favorites/favorites_screen.dart';
import '../auth/login_screen.dart';

// ── Gradient helper ──────────────────────────────────────────────────────────

LinearGradient gradientForIcon(String icon) {
  if (icon.contains('clear') && icon.contains('day')) {
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF1565C0), Color(0xFF42A5F5), Color(0xFF80DEEA)],
    );
  }
  if (icon.contains('clear') && icon.contains('night')) {
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF0D0D2B), Color(0xFF1A237E), Color(0xFF283593)],
    );
  }
  if (icon.contains('rain') ||
      icon.contains('thunder') ||
      icon.contains('storm')) {
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF263238), Color(0xFF37474F), Color(0xFF546E7A)],
    );
  }
  if (icon.contains('snow') ||
      icon.contains('sleet') ||
      icon.contains('ice')) {
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF78909C), Color(0xFFB0BEC5), Color(0xFFECEFF1)],
    );
  }
  if (icon.contains('fog') || icon.contains('wind')) {
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF455A64), Color(0xFF607D8B), Color(0xFF90A4AE)],
    );
  }
  if (icon.contains('cloud') || icon.contains('cloudy')) {
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF37474F), Color(0xFF546E7A), Color(0xFF78909C)],
    );
  }
  return const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1976D2), Color(0xFF42A5F5), Color(0xFFB3E5FC)],
  );
}

const LinearGradient kDefaultGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF1565C0), Color(0xFF42A5F5), Color(0xFF80DEEA)],
);

// ── Emoji helper ─────────────────────────────────────────────────────────────

String iconEmoji(String icon) {
  if (icon.contains('clear') && icon.contains('day')) return '☀️';
  if (icon.contains('clear') && icon.contains('night')) return '🌙';
  if (icon.contains('partly-cloudy') && icon.contains('day')) return '⛅';
  if (icon.contains('partly-cloudy') && icon.contains('night')) return '🌛';
  if (icon.contains('thunder') || icon.contains('storm')) return '⛈️';
  if (icon.contains('rain')) return '🌧️';
  if (icon.contains('drizzle') || icon.contains('showers')) return '🌦️';
  if (icon.contains('snow')) return '❄️';
  if (icon.contains('sleet') || icon.contains('ice')) return '🌨️';
  if (icon.contains('fog')) return '🌫️';
  if (icon.contains('wind')) return '💨';
  if (icon.contains('cloud') || icon.contains('cloudy')) return '☁️';
  return '🌡️';
}

// ── Screen ───────────────────────────────────────────────────────────────────

/// WeatherScreen keeps a ConsumerStatefulWidget only to own the
/// TextEditingController lifecycle (create + dispose).
/// All UI state (gradient, query, address, validation) lives in
/// [weatherScreenProvider] — zero setState calls.
class WeatherScreen extends ConsumerStatefulWidget {
  const WeatherScreen({super.key});

  @override
  ConsumerState<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends ConsumerState<WeatherScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ── Convenience accessor ──────────────────────────────────────────────────

  WeatherScreenNotifier get _ui =>
      ref.read(weatherScreenProvider.notifier);

  // ── Search / refresh / retry ──────────────────────────────────────────────

  void _search() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      _ui.setValidationMessage('Please enter a location');
      return;
    }
    _ui.clearValidationAndSetQuery(trimmed);
    ref.read(weatherViewModelProvider.notifier).fetchWeather(trimmed);
  }

  void _refresh() {
    final loc = _controller.text.trim().isEmpty
        ? ApiConstants.fallbackLocation
        : _controller.text.trim();
    _ui.setQuery(loc);
    ref.read(weatherViewModelProvider.notifier).fetchWeather(loc);
  }

  void _retry() {
    final loc = _controller.text.trim().isEmpty
        ? ApiConstants.fallbackLocation
        : _controller.text.trim();
    _ui.setQuery(loc);
    ref.read(weatherViewModelProvider.notifier).fetchWeather(loc);
  }

  // ── Favourite toggle ──────────────────────────────────────────────────────

  void _toggleFavorite() {
    final uiState = ref.read(weatherScreenProvider);
    if (uiState.currentQuery.isEmpty) return;

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) _showSignInBanner();

    final fav = FavoriteLocation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: uiState.currentAddress.isNotEmpty
          ? uiState.currentAddress
          : uiState.currentQuery,
      query: uiState.currentQuery,
    );
    ref.read(favoritesViewModelProvider.notifier).toggle(fav);
  }

  void _showSignInBanner() {
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        backgroundColor: Colors.black87,
        content: const Text(
          'Sign in to sync favourites across devices.',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            child: const Text('Sign In',
                style: TextStyle(color: Colors.lightBlueAccent)),
          ),
          TextButton(
            onPressed: () =>
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
            child: const Text('Dismiss',
                style: TextStyle(color: Colors.white54)),
          ),
        ],
      ),
    );
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
    });
  }

  // ── Open favourites ───────────────────────────────────────────────────────

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FavoritesScreen(
          onSelect: (query, name) {
            _controller.text = query;
            _ui.clearValidationAndSetQuery(query);
            _ui.setAddress(name);
            ref.read(weatherViewModelProvider.notifier).fetchWeather(query);
          },
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(weatherScreenProvider);
    final weatherState = ref.watch(weatherViewModelProvider);

    // React to new weather data: update gradient and cache resolved address.
    ref.listen(weatherViewModelProvider, (_, next) {
      next.whenData((weather) {
        if (weather.days.isEmpty) return;

        final g = gradientForIcon(weather.days[0].icon);
        if (g != ref.read(weatherScreenProvider).currentGradient) {
          _ui.setGradient(g);
        }

        _ui.applyResolvedAddress(
          resolvedAddress: weather.resolvedAddress,
          address: weather.address,
        );
      });
    });

    final isFav = uiState.currentQuery.isNotEmpty
        ? ref.watch(isFavoriteProvider(uiState.currentQuery))
        : false;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(gradient: uiState.currentGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(isFav),
              if (uiState.validationMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 24, bottom: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      uiState.validationMessage,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ),
              Expanded(
                child: weatherState.when(
                  loading: () => _buildLoading(),
                  error: (e, _) => _buildError(e),
                  data: (weather) =>
                      _WeatherContent(weather: weather, onRetry: _retry),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Unit toggle ───────────────────────────────────────────────────────────

  void _toggleUnit() {
    final current = ref.read(unitGroupProvider);
    ref.read(unitGroupProvider.notifier).state =
        current == UnitGroup.metric ? UnitGroup.us : UnitGroup.metric;
    // WeatherViewModel.build() watches unitGroupProvider, so Riverpod will
    // automatically re-fetch with the new unit — no manual call needed.
  }

  // ── Top bar ───────────────────────────────────────────────────────────────

  Widget _buildTopBar(bool isFav) {
    final unitGroup = ref.watch(unitGroupProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(30),
                border:
                    Border.all(color: Colors.white.withValues(alpha: 0.35)),
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search city...',
                  hintStyle: const TextStyle(color: Colors.white60),
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.search, color: Colors.white70),
                    onPressed: _search,
                    tooltip: 'Search',
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.refresh_rounded,
                        color: Colors.white70),
                    onPressed: _refresh,
                    tooltip: 'Refresh',
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 14),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Unit toggle: shows the unit you will switch TO (e.g. "°F" when
          // currently in metric mode).
          _CircleButton(
            tooltip: unitGroup == UnitGroup.metric
                ? 'Switch to Fahrenheit'
                : 'Switch to Celsius',
            onPressed: _toggleUnit,
            child: Text(
              unitGroup.toggleLabel,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 6),
          _CircleButton(
            tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
            onPressed: _toggleFavorite,
            child: Icon(
              isFav ? Icons.star_rounded : Icons.star_border_rounded,
              color: isFav ? Colors.amber : Colors.white70,
              size: 22,
            ),
          ),
          const SizedBox(width: 6),
          _CircleButton(
            tooltip: 'Favourite locations',
            onPressed: _openFavorites,
            child: const Icon(Icons.bookmarks_rounded,
                color: Colors.white70, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text(
            'Fetching weather...',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildError(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                color: Colors.white54, size: 72),
            const SizedBox(height: 16),
            Text(
              error.toString(),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text('Try Again',
                  style: TextStyle(color: Colors.white)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white54),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small circle icon button ──────────────────────────────────────────────────

class _CircleButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final String tooltip;

  const _CircleButton({
    required this.child,
    required this.onPressed,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border:
                Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

// ── Weather content ──────────────────────────────────────────────────────────

class _WeatherContent extends ConsumerWidget {
  final Weather weather;
  final VoidCallback onRetry;

  const _WeatherContent({required this.weather, required this.onRetry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (weather.days.isEmpty) {
      return const Center(
        child: Text(
          'No weather data available',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    final today = weather.days[0];
    final unitGroup = ref.watch(unitGroupProvider);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroSection(weather: weather, today: today, unitGroup: unitGroup),
          const SizedBox(height: 24),
          _StatsRow(today: today, unitGroup: unitGroup),
          const SizedBox(height: 12),
          _SunriseSunsetBar(today: today),
          const SizedBox(height: 24),
          _HourlySection(today: today),
          const SizedBox(height: 24),
          _ForecastSection(weather: weather),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ── Hero section ─────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  final Weather weather;
  final WeatherDay today;
  final UnitGroup unitGroup;

  const _HeroSection({
    required this.weather,
    required this.today,
    required this.unitGroup,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  weather.resolvedAddress,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(iconEmoji(today.icon), style: const TextStyle(fontSize: 90)),
          const SizedBox(height: 8),
          Text(
            '${today.temp.toStringAsFixed(0)}${unitGroup.degreeSymbol}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 88,
              fontWeight: FontWeight.w200,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            today.conditions,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 20,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TempBadge(
                  label: 'H',
                  temp: today.tempmax,
                  hot: true,
                  unitGroup: unitGroup),
              const SizedBox(width: 12),
              _TempBadge(
                  label: 'L',
                  temp: today.tempmin,
                  hot: false,
                  unitGroup: unitGroup),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              weather.description,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _TempBadge extends StatelessWidget {
  final String label;
  final double temp;
  final bool hot;
  final UnitGroup unitGroup;

  const _TempBadge({
    required this.label,
    required this.temp,
    required this.hot,
    required this.unitGroup,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: ${temp.toStringAsFixed(0)}${unitGroup.degreeSymbol}',
        style: TextStyle(
          color: hot ? Colors.orange[200] : Colors.lightBlue[200],
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }
}

// ── Stats row ─────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final WeatherDay today;
  final UnitGroup unitGroup;

  const _StatsRow({required this.today, required this.unitGroup});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _StatTile(
            icon: Icons.thermostat,
            value: '${today.feelslike.toStringAsFixed(0)}${unitGroup.degreeSymbol}',
            label: 'Feels Like',
          ),
          _StatTile(
            icon: Icons.water_drop,
            value: '${today.humidity.toStringAsFixed(0)}%',
            label: 'Humidity',
          ),
          _StatTile(
            icon: Icons.air,
            value: today.windspeed.toStringAsFixed(1),
            label: 'Wind ${unitGroup.windUnit}',
          ),
          _StatTile(
            icon: Icons.umbrella,
            value: '${today.precipprob.toStringAsFixed(0)}%',
            label: 'Rain',
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatTile(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sunrise/Sunset ────────────────────────────────────────────────────────────

class _SunriseSunsetBar extends StatelessWidget {
  final WeatherDay today;

  const _SunriseSunsetBar({required this.today});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              const Text('🌅', style: TextStyle(fontSize: 30)),
              const SizedBox(height: 4),
              Text(
                today.sunrise,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
              const Text('Sunrise',
                  style: TextStyle(color: Colors.white60, fontSize: 11)),
            ],
          ),
          Container(width: 1, height: 48, color: Colors.white24),
          Column(
            children: [
              const Text('🌇', style: TextStyle(fontSize: 30)),
              const SizedBox(height: 4),
              Text(
                today.sunset,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
              const Text('Sunset',
                  style: TextStyle(color: Colors.white60, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Hourly section ────────────────────────────────────────────────────────────

class _HourlySection extends StatelessWidget {
  final WeatherDay today;

  const _HourlySection({required this.today});

  @override
  Widget build(BuildContext context) {
    if (today.hours.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            'Hourly',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16),
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: min(24, today.hours.length),
            itemBuilder: (ctx, i) => WeatherHourCard(hour: today.hours[i]),
          ),
        ),
      ],
    );
  }
}

// ── Forecast section ──────────────────────────────────────────────────────────

class _ForecastSection extends StatelessWidget {
  final Weather weather;

  const _ForecastSection({required this.weather});

  @override
  Widget build(BuildContext context) {
    final forecastDays =
        weather.days.length > 1 ? weather.days.sublist(1) : <WeatherDay>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            '${forecastDays.length}-Day Forecast',
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16),
          ),
        ),
        ...forecastDays.map((day) => WeatherDayCard(day: day)),
      ],
    );
  }
}
