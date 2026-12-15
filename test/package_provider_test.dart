import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/providers/package_provider.dart';

import 'helpers/fakes.dart';

void main() {
  late FakePackageService service;
  late FakeEventService events;
  late FakePackageRepository repository;
  late PackageProvider provider;

  setUp(() {
    service = FakePackageService(
      packages: [
        samplePackage(id: 'a1', courierId: 'courier-1'),
        samplePackage(id: 'b1', courierId: 'courier-2'),
      ],
    );
    events = FakeEventService();
    repository = FakePackageRepository();
    provider = PackageProvider(
      service: service,
      events: events,
      repository: repository,
    );
  });

  /// Waits until the load started by [PackageProvider.selectCourier] ends.
  Future<void> settle() async {
    while (provider.isLoading) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('loads the selected courier\'s packages and caches them', () async {
    provider.selectCourier('courier-1');
    await settle();

    expect(service.requestedCourierIds, ['courier-1']);
    expect(provider.packages.map((p) => p.id), ['a1']);
    expect(repository.saved['courier-1']!.packages.single.id, 'a1');
    expect(provider.error, isNull);
    expect(provider.cachedAt, isNull);
  });

  test('shows the cached list with its date when the API fails', () async {
    final savedAt = DateTime(2026, 12, 14, 9, 30);
    await repository.save('courier-1', [
      samplePackage(id: 'cached'),
    ], savedAt: savedAt);
    service.failing = true;

    provider.selectCourier('courier-1');
    await settle();

    expect(provider.packages.single.id, 'cached');
    expect(provider.cachedAt, savedAt);
    expect(provider.error, isNotNull);
  });

  test('reports an error with an empty list when there is no cache', () async {
    service.failing = true;

    provider.selectCourier('courier-1');
    await settle();

    expect(provider.packages, isEmpty);
    expect(provider.cachedAt, isNull);
    expect(provider.error, contains('Tidak dapat terhubung'));
  });

  test('switching courier replaces the list', () async {
    provider.selectCourier('courier-1');
    await settle();
    provider.selectCourier('courier-2');
    await settle();

    expect(provider.packages.map((p) => p.id), ['b1']);
  });

  group('updateStatus', () {
    setUp(() async {
      provider.selectCourier('courier-1');
      await settle();
    });

    test('updates the list and the cache, and adds a timeline event', () async {
      final saved = await provider.updateStatus(
        'a1',
        PackageStatus.outForDelivery,
        note: '  Menuju lokasi  ',
      );

      expect(saved.status, PackageStatus.outForDelivery);
      expect(provider.packageById('a1')!.status, PackageStatus.outForDelivery);
      expect(
        repository.saved['courier-1']!.packages.single.status,
        PackageStatus.outForDelivery,
      );
      final event = events.events.single;
      expect(event.packageId, 'a1');
      expect(event.status, PackageStatus.outForDelivery);
      expect(event.note, 'Menuju lokasi');
      expect(provider.isSaving, isFalse);
    });

    test('records where the status changed', () async {
      await provider.updateStatus(
        'a1',
        PackageStatus.outForDelivery,
        location: '  Gudang Malang ',
        position: const LatLng(-7.9826, 112.6308),
      );

      final event = events.events.single;
      expect(event.location, 'Gudang Malang');
      expect(event.lat, -7.9826);
      expect(event.long, 112.6308);
    });

    test('leaves the place empty when none is given', () async {
      await provider.updateStatus('a1', PackageStatus.outForDelivery);

      final event = events.events.single;
      expect(event.location, isNull);
      expect(event.hasPosition, isFalse);
    });

    test('uses the default text when there is no note', () async {
      await provider.updateStatus('a1', PackageStatus.outForDelivery);

      expect(
        events.events.single.note,
        PackageStatus.outForDelivery.defaultEventNote,
      );
    });

    test('rejects a status that is not next', () async {
      // a1 is picked_up: it cannot jump to delivered.
      await expectLater(
        provider.updateStatus('a1', PackageStatus.delivered),
        throwsStateError,
      );
      expect(service.packages.first.status, PackageStatus.pickedUp);
      expect(events.events, isEmpty);
    });

    test('adds no event when the status change fails', () async {
      service.failing = true;

      await expectLater(
        provider.updateStatus('a1', PackageStatus.outForDelivery),
        throwsA(anything),
      );
      expect(provider.packageById('a1')!.status, PackageStatus.pickedUp);
      expect(events.events, isEmpty);
    });

    test('keeps the new status when only the timeline call fails', () async {
      events.failing = true;

      await expectLater(
        provider.updateStatus('a1', PackageStatus.outForDelivery),
        throwsA(anything),
      );
      expect(provider.packageById('a1')!.status, PackageStatus.outForDelivery);
    });
  });
}
