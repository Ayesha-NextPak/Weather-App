import 'package:flutter/material.dart';
import '../models/weather_hour.dart';

String _hourEmoji(String icon) {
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

String _formatHour(String datetime) {
  final parts = datetime.split(':');
  if (parts.isEmpty) return datetime;
  final h = int.tryParse(parts[0]) ?? 0;
  if (h == 0) return '12 AM';
  if (h == 12) return '12 PM';
  return h < 12 ? '$h AM' : '${h - 12} PM';
}

class WeatherHourCard extends StatelessWidget {
  final WeatherHour hour;

  const WeatherHourCard({required this.hour, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 66,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _formatHour(hour.datetime),
            style: const TextStyle(color: Colors.white60, fontSize: 11),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(_hourEmoji(hour.icon), style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            '${hour.temp.toStringAsFixed(0)}°',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
