import 'package:weather_app/core/constants/api_config.dart';

class ApiConstants {
  static const String weatherBaseUrl =
      'https://weather.visualcrossing.com/VisualCrossingWebServices/rest/services/timeline';
  static const String weatherApiKey = ApiConfig.weatherApiKey; // Replace with a real Visual Crossing API key before running
  static const String fallbackLocation = 'New York City';
}
