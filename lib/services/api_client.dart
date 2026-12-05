import 'dart:convert';
import 'dart:io';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Shared JSON over HTTP. Uses dart:io, so it does not run on web.
class ApiClient {
  ApiClient({required this.baseUrl, HttpClient? httpClient})
    : _http = httpClient ?? HttpClient();

  static const _timeout = Duration(seconds: 15);

  final String baseUrl;
  final HttpClient _http;

  Future<dynamic> get(List<String> path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(List<String> path, Map<String, dynamic> body) =>
      _send('POST', path, body: body);

  Future<dynamic> patch(List<String> path, Map<String, dynamic> body) =>
      _send('PATCH', path, body: body);

  Future<dynamic> _send(
    String method,
    List<String> path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final base = Uri.parse(baseUrl);
    final uri = base.replace(
      pathSegments: [...base.pathSegments.where((s) => s.isNotEmpty), ...path],
      queryParameters: query,
    );

    Future<dynamic> run() async {
      final request = await _http.openUrl(method, uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(body)));
      }
      final response = await request.close();
      final text = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(response.statusCode, '$method $uri failed: $text');
      }
      return jsonDecode(text);
    }

    return run().timeout(_timeout);
  }
}
