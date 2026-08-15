import 'package:http/http.dart' as http;

class ApiClient {
  // Single responsibility: execute one HTTP GET and return the raw response.
  Future<http.Response> get(String url) async {
    // Uri.parse converts the String URL into a structured Uri object that
    // the http package requires — it validates the scheme, host, path, etc.
    final uri = Uri.parse(url);

    // http.get sends the HTTP GET request to the server and returns a
    // Future<http.Response> that resolves once the full response is received.
    final response = await http.get(uri);

    // The response is returned unmodified — status code checking and JSON
    // decoding happen in the repository layer, not here.
    return response;
  }
}
