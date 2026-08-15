// Core layer smoke tests.
// Full widget tests for WeatherScreen are added in Task 9.6.

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather_hour.dart';
import 'package:weather_app/models/weather_day.dart';
import 'package:weather_app/models/weather.dart';

void main() {
  group('WeatherHour.fromJson', () {
    test('parses all required fields', () {
      final json = {
        'datetime': '12:00:00',
        'temp': 72,
        'feelslike': 70.5,
        'humidity': 55.0,
        'precipprob': 10.0,
        'windspeed': 8.0,
        'conditions': 'Partly cloudy',
        'icon': 'partly-cloudy-day',
        'preciptype': null,
      };
      final hour = WeatherHour.fromJson(json);
      expect(hour.datetime, '12:00:00');
      expect(hour.temp, 72.0);
      expect(hour.feelslike, 70.5);
      expect(hour.conditions, 'Partly cloudy');
      expect(hour.preciptype, isNull);
    });

    test('parses preciptype list when present', () {
      final json = {
        'datetime': '13:00:00',
        'temp': 60.0,
        'feelslike': 58.0,
        'humidity': 80.0,
        'precipprob': 70.0,
        'windspeed': 12.0,
        'conditions': 'Rain',
        'icon': 'rain',
        'preciptype': ['rain'],
      };
      final hour = WeatherHour.fromJson(json);
      expect(hour.preciptype, ['rain']);
    });
  });

  group('WeatherDay.fromJson', () {
    Map<String, dynamic> hourJson() => {
          'datetime': '00:00:00',
          'temp': 65.0,
          'feelslike': 63.0,
          'humidity': 60.0,
          'precipprob': 5.0,
          'windspeed': 6.0,
          'conditions': 'Clear',
          'icon': 'clear-night',
          'preciptype': null,
        };

    test('parses all required fields', () {
      final json = {
        'datetime': '2024-01-15',
        'tempmax': 76.0,
        'tempmin': 60.0,
        'temp': 68.0,
        'feelslike': 66.0,
        'humidity': 55.0,
        'precipprob': 10.0,
        'windspeed': 9.0,
        'conditions': 'Partly cloudy',
        'description': 'Partly cloudy throughout the day.',
        'icon': 'partly-cloudy-day',
        'sunrise': '06:30:00',
        'sunset': '19:45:00',
        'hours': [hourJson()],
        'preciptype': null,
      };
      final day = WeatherDay.fromJson(json);
      expect(day.datetime, '2024-01-15');
      expect(day.tempmax, 76.0);
      expect(day.tempmin, 60.0);
      expect(day.hours.length, 1);
      expect(day.preciptype, isNull);
    });
  });

  group('Weather.fromJson', () {
    Map<String, dynamic> hourJson() => {
          'datetime': '00:00:00',
          'temp': 65.0,
          'feelslike': 63.0,
          'humidity': 60.0,
          'precipprob': 5.0,
          'windspeed': 6.0,
          'conditions': 'Clear',
          'icon': 'clear-night',
          'preciptype': null,
        };

    Map<String, dynamic> dayJson() => {
          'datetime': '2024-01-15',
          'tempmax': 76.0,
          'tempmin': 60.0,
          'temp': 68.0,
          'feelslike': 66.0,
          'humidity': 55.0,
          'precipprob': 10.0,
          'windspeed': 9.0,
          'conditions': 'Partly cloudy',
          'description': 'Partly cloudy throughout the day.',
          'icon': 'partly-cloudy-day',
          'sunrise': '06:30:00',
          'sunset': '19:45:00',
          'hours': [hourJson()],
          'preciptype': null,
        };

    test('parses top-level fields and nested days', () {
      final json = {
        'resolvedAddress': 'New York City, NY, United States',
        'address': 'New York City',
        'timezone': 'America/New_York',
        'description': 'Similar temperatures continuing with a chance of rain.',
        'days': [dayJson(), dayJson()],
      };
      final weather = Weather.fromJson(json);
      expect(weather.resolvedAddress, 'New York City, NY, United States');
      expect(weather.timezone, 'America/New_York');
      expect(weather.days.length, 2);
    });
  });
}
