import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/event.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/services/api_client.dart';
import 'package:parcela_courir/services/event_service.dart';
import 'package:parcela_courir/services/package_service.dart';

import '../mock_server/server.dart';

/// Checks that the app's services and the placeholder API agree on every
/// endpoint, over real HTTP. The placeholder mirrors the shared server.
void main() {
  late HttpServer server;
  late PackageService packages;
  late EventService events;

  setUp(() async {
    server = await startMockServer(
      seedFile: File('mock_server/db.json'),
      port: 0,
    );
    final api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');
    packages = PackageService(api);
    events = EventService(api);
  });

  tearDown(() => server.close(force: true));

  test('GET /packages?courierId= returns only that courier', () async {
    final list = await packages.fetchPackages('c1');
    expect(list.map((p) => p.id), ['1', '2', '3']);
    expect(list.every((p) => p.courierId == 'c1'), isTrue);
  });

  test('GET /packages/:id, and 404 for an unknown id', () async {
    expect((await packages.fetchPackage('2')).trackingNo, 'PCL0002');
    await expectLater(
      packages.fetchPackage('999'),
      throwsA(
        isA<ApiException>().having((e) => e.isNotFound, 'isNotFound', true),
      ),
    );
  });

  test('GET /events?packageId= returns the timeline in order', () async {
    final timeline = await events.fetchEvents('2');
    expect(timeline.first.status, PackageStatus.created);
    expect(timeline.map((e) => e.note), contains('Sampai di Pos A'));
    expect(timeline.last.status, PackageStatus.outForDelivery);
  });

  test('PATCH /packages/:id moves the status one step forward', () async {
    final saved = await packages.updateStatus(
      '3',
      PackageStatus.outForDelivery,
    );
    expect(saved.status, PackageStatus.outForDelivery);
    expect((await packages.fetchPackage('3')).status, saved.status);
  });

  test('PATCH /packages/:id rejects a skipped or final status', () async {
    final rejected = isA<ApiException>().having(
      (e) => e.statusCode,
      'statusCode',
      409,
    );
    // picked_up cannot jump to delivered.
    await expectLater(
      packages.updateStatus('3', PackageStatus.delivered),
      throwsA(rejected),
    );
    // delivered is final.
    await expectLater(
      packages.updateStatus('1', PackageStatus.failed),
      throwsA(rejected),
    );
  });

  test('POST /events adds to the timeline', () async {
    final before = await events.fetchEvents('3');
    await events.addEvent(
      Event(
        id: 'evt-test',
        packageId: '3',
        status: PackageStatus.pickedUp,
        note: 'Sampai di Pos B',
        location: 'Pos Lowokwaru',
        lat: -7.9437,
        long: 112.6143,
        timestamp: DateTime.utc(2026, 12, 15, 8),
      ),
    );

    final after = await events.fetchEvents('3');
    expect(after.length, before.length + 1);
    expect(after.last.note, 'Sampai di Pos B');
    expect(after.last.location, 'Pos Lowokwaru');
    expect(after.last.lat, -7.9437);
    expect(after.last.long, 112.6143);
  });

  test('GET /events includes map coordinates', () async {
    final timeline = await events.fetchEvents('2');
    expect(timeline.every((e) => e.hasPosition), isTrue);
  });
}
