import 'package:flutter/material.dart';
import '../models/weather_day.dart';

String _dayEmoji(String icon) {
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

String _formatDate(String datetime) {
  try {
    final date = DateTime.parse(datetime);
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[date.weekday - 1]}  ${date.day}';
  } catch (_) {
    return datetime;
  }
}

class WeatherDayCard extends StatelessWidget {
  final WeatherDay day;

  const WeatherDayCard({required this.day, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          // Left: day name + rain probability bar
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatDate(day.datetime),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.water_drop,
                        size: 12, color: Color(0xFF81D4FA)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: day.precipprob / 100,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF81D4FA)),
                          minHeight: 4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${day.precipprob.toStringAsFixed(0)}%',
                      style: const TextStyle(
                          color: Colors.white60, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Center: weather emoji
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              _dayEmoji(day.icon),
              style: const TextStyle(fontSize: 32),
            ),
          ),
          // Right: H / L temps
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${day.tempmax.toStringAsFixed(0)}°',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
              Text(
                '${day.tempmin.toStringAsFixed(0)}°',
                style: const TextStyle(
                    color: Colors.white54, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
