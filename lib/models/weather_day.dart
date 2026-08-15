import 'weather_hour.dart';

class WeatherDay {
  final String datetime;
  final double tempmax;
  final double tempmin;
  final double temp;
  final double feelslike;
  final double humidity;
  final double precipprob;
  final double windspeed;
  final String conditions;
  final String description;
  final String icon;
  final String sunrise;
  final String sunset;
  final List<WeatherHour> hours;
  final List<String>? preciptype;

  WeatherDay({
    required this.datetime,
    required this.tempmax,
    required this.tempmin,
    required this.temp,
    required this.feelslike,
    required this.humidity,
    required this.precipprob,
    required this.windspeed,
    required this.conditions,
    required this.description,
    required this.icon,
    required this.sunrise,
    required this.sunset,
    required this.hours,
    this.preciptype,
  });

  factory WeatherDay.fromJson(Map<String, dynamic> json) {
    return WeatherDay(
      datetime: json['datetime'] as String,
      tempmax: (json['tempmax'] as num).toDouble(),
      tempmin: (json['tempmin'] as num).toDouble(),
      temp: (json['temp'] as num).toDouble(),
      feelslike: (json['feelslike'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      precipprob: (json['precipprob'] as num).toDouble(),
      windspeed: (json['windspeed'] as num).toDouble(),
      conditions: json['conditions'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      sunrise: json['sunrise'] as String,
      sunset: json['sunset'] as String,
      hours: (json['hours'] as List)
          .map((h) => WeatherHour.fromJson(h as Map<String, dynamic>))
          .toList(),
      preciptype: (json['preciptype'] as List?)?.cast<String>(),
    );
  }
}
