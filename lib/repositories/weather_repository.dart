import 'dart:convert';

import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/preferences/unit_preferences.dart';
import '../models/weather.dart';

class WeatherRepository {
  final ApiClient _apiClient;

  WeatherRepository(this._apiClient);

  /// Fetches weather data for the given [location] string (city name, coordinates, etc.)
  /// using the specified [unitGroup] (metric = °C / km/h, us = °F / mph).
  /// Returns a parsed [Weather] model.
  ///
  /// Throws an [Exception] if the HTTP request fails or the response cannot be parsed.
  Future<Weather> fetchWeather(
    String location, {
    UnitGroup unitGroup = UnitGroup.metric,
  }) async {
    // Uri.encodeComponent ensures special characters in the location string
    // (spaces, commas, accented letters, etc.) are percent-encoded so they are
    // safe to embed in a URL path segment.
    final url =
        '${ApiConstants.weatherBaseUrl}/${Uri.encodeComponent(location)}'
        '?key=${ApiConstants.weatherApiKey}'
        '&unitGroup=${unitGroup.queryValue}';

    // _apiClient.get sends an HTTP GET to the constructed URL and returns an
    // http.Response.  All transport-level concerns (socket, TLS, redirects)
    // are handled inside ApiClient — this layer only deals with meaning.
    final response = await _apiClient.get(url);

    // response.statusCode is the HTTP status code returned by the server
    // (200 = OK, 4xx = client error, 5xx = server error, etc.).
    if (response.statusCode == 200) {
      try {
        // response.body is the raw response body as a String.  For a JSON
        // API this is the serialised JSON text we need to decode.
        //
        // jsonDecode() parses that String into a Dart object — a
        // Map<String, dynamic> for a JSON object, a List for a JSON array,
        // etc.  We cast to Map<String, dynamic> because the Visual Crossing
        // API always returns a top-level JSON object.
        final json = jsonDecode(response.body) as Map<String, dynamic>;

        // Weather.fromJson() maps the decoded key/value pairs onto a
        // strongly-typed Weather instance, including nested WeatherDay and
        // WeatherHour lists.
        return Weather.fromJson(json);
      } on FormatException catch (e) {
        // FormatException is thrown by jsonDecode when the body is not valid
        // JSON (e.g. the server returned an HTML error page instead).
        throw Exception('Failed to parse weather JSON: ${e.message}');
      }
    } else {
      // Any non-200 status means the request was not successful.
      // response.statusCode carries the numeric code (e.g. 401, 404, 429)
      // which we surface in the exception message to aid debugging.
      throw Exception('Failed to fetch weather: ${response.statusCode}');
    }
  }
}
