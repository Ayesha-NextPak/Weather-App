import 'weather_day.dart';

class Weather {
  final String resolvedAddress;
  final String address;
  final String timezone;
  final String description;
  final List<WeatherDay> days;

  Weather({
    required this.resolvedAddress,
    required this.address,
    required this.timezone,
    required this.description,
    required this.days,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      resolvedAddress: json['resolvedAddress'] as String,
      address: json['address'] as String,
      timezone: json['timezone'] as String,
      description: json['description'] as String,
      days: (json['days'] as List)
          .map((d) => WeatherDay.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }
}
