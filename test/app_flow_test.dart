import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/event.dart';
import 'package:parcela_courir/models/package_status.dart';

import 'helpers/app_harness.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('pick a courier, open a package, its timeline and add an event', (
    tester,
  ) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(id: 'a1')]),
      events: FakeEventService(
        events: [
          Event(
            id: 'e1',
            packageId: 'a1',
            status: PackageStatus.pickedUp,
            note: 'Diambil dari gudang',
            timestamp: DateTime.utc(2026, 12, 14, 2),
          ),
        ],
      ),
    );
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    // No courier yet: the app asks for one.
    expect(find.text('Pilih kurir'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('courier-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Andi · courier-1').last);
    await tester.pumpAndSettle();
    expect(harness.courierSettings.selectedId, 'courier-1');

    // Doni's list shows the courier's package; open it.
    await tester.tap(find.text('TRK-a1'));
    await tester.pumpAndSettle();
    expect(find.text('Budi Santoso'), findsWidgets);

    // Mesy's timeline, then her add-event form.
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Diambil dari gudang'), findsOneWidget);

    await tester.tap(find.text('Tambah timeline'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Menuju alamat');
    await tester.tap(find.text('Simpan timeline'));
    await tester.pumpAndSettle();

    // Back on the timeline, which reloaded with the new event.
    expect(find.text('Detail Timeline Package'), findsOneWidget);
    expect(find.textContaining('Menuju alamat'), findsOneWidget);
    expect(harness.events.events, hasLength(2));
  });

  testWidgets('shows the cached list with a notice when the API is down', (
    tester,
  ) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      courierSettings: FakeCourierRepository(selectedId: 'courier-1'),
    );
    await harness.packageCache.save('courier-1', [
      samplePackage(id: 'c1'),
    ], savedAt: DateTime(2026, 12, 14, 9, 30));
    harness.packages.failing = true;
    harness.couriers.failing = true;

    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    expect(find.text('TRK-c1'), findsOneWidget);
    expect(
      find.text('Offline. Menampilkan data tersimpan 14/12/2026 09:30.'),
      findsOneWidget,
    );
  });

  testWidgets('shows an error with a retry when nothing is cached', (
    tester,
  ) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      courierSettings: FakeCourierRepository(selectedId: 'courier-1'),
    );
    harness.packages.failing = true;

    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat'), findsOneWidget);

    harness.packages
      ..failing = false
      ..packages = [samplePackage(id: 'r1')];
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('TRK-r1'), findsOneWidget);
  });

  testWidgets('shows the empty state for a courier without packages', (
    tester,
  ) async {
    final harness = AppHarness(
      courierSettings: FakeCourierRepository(selectedId: 'courier-2'),
    );

    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    expect(find.text('Belum ada paket'), findsOneWidget);
  });

  testWidgets('shows not-found for an unknown package', (tester) async {
    final harness = AppHarness();

    await tester.pumpWidget(harness.app(initialLocation: '/packages/nope'));
    await tester.pumpAndSettle();

    expect(find.text('Paket tidak ditemukan'), findsOneWidget);
  });

  testWidgets('shows the error page for an unknown address', (tester) async {
    final harness = AppHarness();

    await tester.pumpWidget(harness.app(initialLocation: '/no/such/page'));
    await tester.pumpAndSettle();

    expect(find.text('Halaman tidak ditemukan'), findsWidgets);
    await tester.tap(find.text('Ke daftar paket'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih kurir'), findsWidgets);
  });
}
