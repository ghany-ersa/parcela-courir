import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/providers/package_provider.dart';

import 'helpers/fakes.dart';

void main() {
  late FakePackageService service;
  late FakePackageRepository repository;
  late PackageProvider provider;

  setUp(() {
    service = FakePackageService(packages: [samplePackage()]);
    repository = FakePackageRepository();
    provider = PackageProvider(
      service: service,
      repository: repository,
      courierId: 'courier-1',
    );
  });

  test('load shows packages from the API and caches them', () async {
    await provider.load();

    expect(service.requestedCourierIds, ['courier-1']);
    expect(provider.packages.single.id, 'pkg-1');
    expect(repository.saved.single.id, 'pkg-1');
    expect(provider.error, isNull);
    expect(provider.isLoading, isFalse);
  });

  test(
    'load keeps the cached list and reports an error when the API fails',
    () async {
      repository.saved = [samplePackage(id: 'cached')];
      service.failing = true;

      await provider.load();

      expect(provider.packages.single.id, 'cached');
      expect(provider.error, isNotNull);
      expect(provider.isLoading, isFalse);
    },
  );

  test('updateStatus replaces the package in the list and the cache', () async {
    await provider.load();

    final saved = await provider.updateStatus('pkg-1', PackageStatus.delivered);

    expect(saved.status, PackageStatus.delivered);
    expect(provider.packageById('pkg-1')!.status, PackageStatus.delivered);
    expect(repository.saved.single.status, PackageStatus.delivered);
    expect(provider.isSaving, isFalse);
  });
}
