// Placeholder REST API that mirrors the shared server
// (https://parcela.mgm-lab.net), for offline development and the tests.
// Run it from the project root:
//
//   dart run mock_server/server.dart
//
// Environment variables: PORT (default 8080), HOST (default 127.0.0.1; use
// 0.0.0.0 to reach it from a phone on the same network) and MOCK_DELAY_MS
// (slows every response, to show loading states).
//
// Data comes from db.json and lives in memory: changes are lost on restart.

import 'dart:convert';
import 'dart:io';

import 'package:parcela_courir/models/package_status.dart';

final statuses = {for (final status in PackageStatus.values) status.value};

const _endpoints = [
  'GET /packages?courierId=',
  'GET /packages?trackingNo=',
  'GET /packages/:id',
  'GET /events?packageId=',
  'PATCH /packages/:id',
  'POST /events',
];

Future<void> main() async {
  final env = Platform.environment;
  final server = await startMockServer(
    seedFile: File.fromUri(Platform.script.resolve('db.json')),
    port: int.tryParse(env['PORT'] ?? '') ?? 8080,
    host: env['HOST'] ?? '127.0.0.1',
    delay: Duration(
      milliseconds: int.tryParse(env['MOCK_DELAY_MS'] ?? '') ?? 0,
    ),
    log: stdout.writeln,
  );
  stdout.writeln(
    'Mock API running on http://${server.address.host}:${server.port}',
  );
}

Future<HttpServer> startMockServer({
  required File seedFile,
  int port = 8080,
  String host = '127.0.0.1',
  Duration delay = Duration.zero,
  void Function(String line)? log,
}) async {
  final seed =
      jsonDecode(await seedFile.readAsString()) as Map<String, dynamic>;
  final store = _Store(seed);
  final server = await HttpServer.bind(host, port);
  server.listen((request) async {
    final status = await _handle(request, store, delay);
    log?.call('${request.method} ${request.uri} -> $status');
  });
  return server;
}

class _Store {
  _Store(Map<String, dynamic> seed)
    : packages = _maps(seed['packages']),
      events = _maps(seed['events']);

  final List<Map<String, dynamic>> packages;
  final List<Map<String, dynamic>> events;
  int _nextEventId = 1;

  static List<Map<String, dynamic>> _maps(Object? list) => [
    for (final item in (list as List? ?? const []))
      Map.of(item as Map<String, dynamic>),
  ];

  Map<String, dynamic>? package(String id) {
    for (final package in packages) {
      if (package['id'] == id) return package;
    }
    return null;
  }

  String newEventId() {
    while (events.any((e) => e['id'] == 'evt-$_nextEventId')) {
      _nextEventId++;
    }
    return 'evt-${_nextEventId++}';
  }
}

class _HttpError implements Exception {
  const _HttpError(this.status, this.message);
  final int status;
  final String message;
}

Future<int> _handle(HttpRequest request, _Store store, Duration delay) async {
  final response = request.response;
  response.headers
    ..set('Access-Control-Allow-Origin', '*')
    ..set('Access-Control-Allow-Methods', 'GET, POST, PATCH, OPTIONS')
    ..set('Access-Control-Allow-Headers', 'Content-Type, Accept');

  int status;
  Object? body;
  try {
    if (request.method == 'OPTIONS') {
      status = HttpStatus.noContent;
    } else {
      if (delay > Duration.zero) await Future<void>.delayed(delay);
      (status, body) = await _route(request, store);
    }
  } on _HttpError catch (error) {
    status = error.status;
    body = {'message': error.message};
  } catch (error) {
    status = HttpStatus.internalServerError;
    body = {'message': 'Internal error: $error'};
  }

  response.statusCode = status;
  if (body != null) {
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(body));
  }
  await response.close();
  return status;
}

Future<(int, Object?)> _route(HttpRequest request, _Store store) async {
  final path = request.uri.pathSegments.where((s) => s.isNotEmpty).toList();
  final query = request.uri.queryParameters;

  switch ((request.method, path)) {
    case ('GET', []):
      return (
        HttpStatus.ok,
        {'name': 'Parcela mock API', 'endpoints': _endpoints},
      );

    case ('GET', ['packages']):
      final courierId = query['courierId'];
      final trackingNo = query['trackingNo'];
      return (
        HttpStatus.ok,
        [
          for (final package in store.packages)
            if ((courierId == null || package['courierId'] == courierId) &&
                (trackingNo == null || package['trackingNo'] == trackingNo))
              package,
        ],
      );

    case ('GET', ['packages', final id]):
      return (HttpStatus.ok, _requirePackage(store, id));

    case ('PATCH', ['packages', final id]):
      final package = _requirePackage(store, id);
      final input = await _readJson(request);
      final status = input['status'];
      if (status is! String || !statuses.contains(status)) {
        throw _HttpError(400, 'status must be one of ${statuses.join(', ')}');
      }
      final current = PackageStatus.fromValue(package['status'] as String);
      if (!current.nextStatuses.any((next) => next.value == status)) {
        throw _HttpError(
          409,
          'Cannot change status from ${current.value} to $status',
        );
      }
      package['status'] = status;
      return (HttpStatus.ok, package);

    case ('GET', ['events']):
      final packageId = query['packageId'];
      final events =
          [
            for (final event in store.events)
              if (packageId == null || event['packageId'] == packageId) event,
          ]..sort(
            (a, b) =>
                (a['timestamp'] as String).compareTo(b['timestamp'] as String),
          );
      return (HttpStatus.ok, events);

    case ('POST', ['events']):
      final input = await _readJson(request);
      final packageId = input['packageId'];
      if (packageId is! String || store.package(packageId) == null) {
        throw const _HttpError(400, 'packageId must name an existing package');
      }
      final status = input['status'];
      if (status is! String || !statuses.contains(status)) {
        throw _HttpError(400, 'status must be one of ${statuses.join(', ')}');
      }
      final timestamp = input['timestamp'];
      if (timestamp != null &&
          (timestamp is! String || DateTime.tryParse(timestamp) == null)) {
        throw const _HttpError(400, 'timestamp must be an ISO 8601 date');
      }
      for (final key in ['lat', 'long']) {
        if (input[key] != null && input[key] is! num) {
          throw _HttpError(400, '$key must be a number');
        }
      }
      final id = input['id'];
      final event = {
        'id': id is String && !store.events.any((e) => e['id'] == id)
            ? id
            : store.newEventId(),
        'packageId': packageId,
        'status': status,
        'note': input['note'],
        'timestamp': timestamp ?? DateTime.now().toUtc().toIso8601String(),
        'location': input['location'],
        'lat': input['lat'],
        'long': input['long'],
      };
      store.events.add(event);
      return (HttpStatus.created, event);
  }
  throw _HttpError(404, 'No route for ${request.method} ${request.uri.path}');
}

Map<String, dynamic> _requirePackage(_Store store, String id) =>
    store.package(id) ?? (throw const _HttpError(404, 'Package not found'));

Future<Map<String, dynamic>> _readJson(HttpRequest request) async {
  final text = await utf8.decoder.bind(request).join();
  try {
    final json = jsonDecode(text);
    if (json is Map<String, dynamic>) return json;
  } on FormatException {
    // Falls through to the error below.
  }
  throw const _HttpError(400, 'Body must be a JSON object');
}
