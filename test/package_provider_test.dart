import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/providers/package_provider.dart';

import 'helpers/fakes.dart';

void main() {
  late FakePackageService service;
  late FakePackageRepository repository;
  late PackageProvider provider;

  setUp(() {
    service = FakePackageService(
      packages: [
        samplePackage(id: 'a1', courierId: 'courier-1'),
        samplePackage(id: 'b1', courierId: 'courier-2'),
      ],
    );
    repository = FakePackageRepository();
    provider = PackageProvider(service: service, repository: repository);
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

  test('updateStatus replaces the package in the list and the cache', () async {
    provider.selectCourier('courier-1');
    await settle();

    final saved = await provider.updateStatus('a1', PackageStatus.delivered);

    expect(saved.status, PackageStatus.delivered);
    expect(provider.packageById('a1')!.status, PackageStatus.delivered);
    expect(
      repository.saved['courier-1']!.packages.single.status,
      PackageStatus.delivered,
    );
    expect(provider.isSaving, isFalse);
  });
}
