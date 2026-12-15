import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/event.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/services/api_client.dart';
import 'package:parcela_courir/services/courier_service.dart';
import 'package:parcela_courir/services/event_service.dart';
import 'package:parcela_courir/services/package_service.dart';

import '../mock_server/server.dart';

/// Checks that the app's services and the placeholder API agree on every
/// endpoint, over real HTTP.
void main() {
  late HttpServer server;
  late PackageService packages;
  late EventService events;
  late CourierService couriers;

  setUp(() async {
    server = await startMockServer(
      seedFile: File('mock_server/db.json'),
      port: 0,
    );
    final api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');
    packages = PackageService(api);
    events = EventService(api);
    couriers = CourierService(api);
  });

  tearDown(() => server.close(force: true));

  test('GET /couriers', () async {
    expect((await couriers.fetchCouriers()).first.id, 'courier-1');
  });

  test('GET /packages?courierId= returns only that courier', () async {
    final list = await packages.fetchPackages('courier-2');
    expect(list, isNotEmpty);
    expect(list.every((p) => p.courierId == 'courier-2'), isTrue);
  });

  test('GET /packages/:id, and 404 for an unknown id', () async {
    expect((await packages.fetchPackage('pkg-1001')).trackingNo, 'PCL-24001');
    await expectLater(
      packages.fetchPackage('nope'),
      throwsA(
        isA<ApiException>().having((e) => e.isNotFound, 'isNotFound', true),
      ),
    );
  });

  test('PATCH /packages/:id changes the status', () async {
    final saved = await packages.updateStatus(
      'pkg-1002',
      PackageStatus.delivered,
    );
    expect(saved.status, PackageStatus.delivered);
    expect(
      (await packages.fetchPackage('pkg-1002')).status,
      PackageStatus.delivered,
    );
  });

  test('POST /events adds to GET /events?packageId=', () async {
    final before = await events.fetchEvents('pkg-1003');
    await events.addEvent(
      Event(
        id: 'evt-test',
        packageId: 'pkg-1003',
        status: PackageStatus.pickedUp,
        note: 'Diambil dari gudang',
        timestamp: DateTime.utc(2026, 12, 15, 8),
      ),
    );

    final after = await events.fetchEvents('pkg-1003');
    expect(after.length, before.length + 1);
    expect(after.last.note, 'Diambil dari gudang');
  });
}
