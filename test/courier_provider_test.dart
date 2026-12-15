import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/providers/courier_provider.dart';

import 'helpers/fakes.dart';

void main() {
  test('picks the first courier on first launch and saves it', () async {
    final repository = FakeCourierRepository();
    final provider = CourierProvider(
      courierIds: const ['c1', 'c2'],
      repository: repository,
    );

    await provider.load();

    expect(provider.selectedId, 'c1');
    expect(repository.selectedId, 'c1');
  });

  test('restores the courier picked before a restart', () async {
    final provider = CourierProvider(
      courierIds: const ['c1', 'c2'],
      repository: FakeCourierRepository(selectedId: 'c2'),
    );

    await provider.load();

    expect(provider.selectedId, 'c2');
  });

  test('falls back to the first courier when the saved one is gone', () async {
    final repository = FakeCourierRepository(selectedId: 'old');
    final provider = CourierProvider(
      courierIds: const ['c1'],
      repository: repository,
    );

    await provider.load();

    expect(provider.selectedId, 'c1');
    expect(repository.selectedId, 'c1');
  });

  test('remembers a new pick', () async {
    final repository = FakeCourierRepository();
    final provider = CourierProvider(
      courierIds: const ['c1', 'c2'],
      repository: repository,
    );
    await provider.load();

    await provider.select('c2');

    expect(provider.selectedId, 'c2');
    expect(repository.selectedId, 'c2');
  });
}
