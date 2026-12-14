import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:parcela_courir/services/api_client.dart';

void main() {
  test('joins the base path, path segments and query', () async {
    late Uri seen;
    final api = ApiClient(
      baseUrl: 'https://example.test/api/',
      httpClient: MockClient((request) async {
        seen = request.url;
        return http.Response('[]', 200);
      }),
    );

    await api.get(['packages'], query: {'courierId': 'c 1'});

    expect(seen.toString(), 'https://example.test/api/packages?courierId=c+1');
  });

  test('sends JSON and decodes the reply', () async {
    final api = ApiClient(
      baseUrl: 'https://example.test',
      httpClient: MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.headers['Content-Type'], startsWith('application/json'));
        expect(jsonDecode(request.body), {'status': 'delivered'});
        return http.Response('{"ok":true}', 200);
      }),
    );

    expect(await api.patch(['packages', 'p1'], {'status': 'delivered'}), {
      'ok': true,
    });
  });

  test('turns 404 into a not-found ApiException without the URL', () async {
    final api = ApiClient(
      baseUrl: 'https://example.test',
      httpClient: MockClient((_) async => http.Response('nope', 404)),
    );

    final error = await api
        .get(['packages', 'x'])
        .then<ApiException?>(
          (_) => null,
          onError: (Object e) => e as ApiException,
        );

    expect(error!.isNotFound, isTrue);
    expect(error.message, isNot(contains('example.test')));
    expect(error.details, contains('example.test'));
  });

  test('turns a network failure into a friendly message', () async {
    final api = ApiClient(
      baseUrl: 'https://example.test',
      httpClient: MockClient((_) async => throw http.ClientException('down')),
    );

    await expectLater(
      api.get(['couriers']),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 0)
            .having((e) => '$e', 'toString', contains('Tidak dapat terhubung')),
      ),
    );
  });
}
