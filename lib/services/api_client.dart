import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// A failed API call.
///
/// [message] is written for users and never contains URLs or server output;
/// [details] holds those for debugging.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message, {this.details});

  /// HTTP status code, or 0 when the server could not be reached.
  final int statusCode;
  final String message;
  final String? details;

  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

/// A message that is safe to show in the UI for any error.
String userMessage(Object error) => error is ApiException
    ? error.message
    : 'Terjadi kesalahan. Coba lagi.';

/// Shared JSON over HTTP. Built on package:http, so it runs on web and mobile.
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  static const timeout = Duration(seconds: 15);

  final String baseUrl;
  final http.Client _http;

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

    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on TimeoutException {
      throw ApiException(
        0,
        'Server terlalu lama merespons. Coba lagi.',
        details: '$method $uri timed out',
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        0,
        'Tidak dapat terhubung ke server. Periksa koneksi lalu coba lagi.',
        details: '$method $uri: ${error.message}',
      );
    }

    final text = utf8.decode(response.bodyBytes);
    final status = response.statusCode;
    if (status < 200 || status >= 300) {
      throw ApiException(
        status,
        switch (status) {
          404 => 'Data tidak ditemukan.',
          >= 500 => 'Server sedang bermasalah (kode $status). Coba lagi nanti.',
          _ => 'Permintaan ditolak server (kode $status).',
        },
        details: '$method $uri -> $status: $text',
      );
    }
    if (text.isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      throw ApiException(
        status,
        'Respons server tidak bisa dibaca.',
        details: '$method $uri returned invalid JSON: $text',
      );
    }
  }
}
