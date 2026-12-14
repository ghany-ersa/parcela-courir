import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/courier.dart';
import 'package:parcela_courir/providers/courier_provider.dart';

import 'helpers/fakes.dart';

void main() {
  test('restores the courier picked before a restart', () async {
    final provider = CourierProvider(
      service: FakeCourierService(),
      repository: FakeCourierRepository(selectedId: 'courier-2'),
    );

    await provider.load();

    expect(provider.couriers.map((c) => c.id), ['courier-1', 'courier-2']);
    expect(provider.selectedId, 'courier-2');
  });

  test('remembers a new pick', () async {
    final repository = FakeCourierRepository();
    final provider = CourierProvider(
      service: FakeCourierService(),
      repository: repository,
    );
    await provider.load();

    await provider.select('courier-1');

    expect(provider.selectedId, 'courier-1');
    expect(repository.selectedId, 'courier-1');
  });

  test('drops a saved pick the server no longer has', () async {
    final repository = FakeCourierRepository(selectedId: 'gone');
    final provider = CourierProvider(
      service: FakeCourierService(),
      repository: repository,
    );

    await provider.load();

    expect(provider.selectedId, isNull);
    expect(repository.selectedId, isNull);
  });

  test('keeps the saved list when the API fails', () async {
    final repository = FakeCourierRepository()
      ..couriers = const [Courier(id: 'courier-9', name: 'Saved')];
    final provider = CourierProvider(
      service: FakeCourierService()..failing = true,
      repository: repository,
    );

    await provider.load();

    expect(provider.couriers.single.id, 'courier-9');
    expect(provider.error, isNotNull);
  });
}
