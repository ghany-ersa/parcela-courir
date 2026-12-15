import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/event.dart';
import 'package:parcela_courir/models/package_status.dart';

import 'helpers/app_harness.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('opens on the first courier; switching shows their packages', (
    tester,
  ) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(
        packages: [
          samplePackage(id: 'a1', courierId: 'courier-1'),
          samplePackage(id: 'b1', courierId: 'courier-2'),
        ],
      ),
    );
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    expect(find.text('TRK-a1'), findsOneWidget);
    expect(harness.courierSettings.selectedId, 'courier-1');

    await tester.tap(find.byKey(const ValueKey('courier-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kurir courier-2').last);
    await tester.pumpAndSettle();

    expect(find.text('TRK-b1'), findsOneWidget);
    expect(find.text('TRK-a1'), findsNothing);
    expect(harness.courierSettings.selectedId, 'courier-2');
  });

  testWidgets('detail -> timeline -> add an event with text and location', (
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
            note: 'Paket diambil kurir',
            timestamp: DateTime.utc(2026, 12, 14, 2),
          ),
        ],
      ),
    );
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('TRK-a1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    expect(find.text('Paket diambil kurir'), findsOneWidget);

    await tester.tap(find.text('Tambah timeline'));
    await tester.pumpAndSettle();
    // The event takes the package's status; the courier does not pick one.
    expect(find.text(PackageStatus.pickedUp.label), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sampai di Pos A');
    await tester.enterText(fields.at(1), 'Pos Blimbing');
    await tester.tap(find.text('Simpan timeline'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Timeline Package'), findsOneWidget);
    expect(find.text('Sampai di Pos A'), findsOneWidget);
    expect(find.text('Pos Blimbing'), findsOneWidget);
    final added = harness.events.events.last;
    expect(added.status, PackageStatus.pickedUp);
    expect(added.location, 'Pos Blimbing');
  });

  testWidgets('a status change shows up on the timeline', (tester) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(id: 'a1')]),
    );
    await tester.pumpWidget(harness.app(initialLocation: '/packages/a1'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ubah status'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<PackageStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(PackageStatus.outForDelivery.label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan status'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    expect(
      find.text(PackageStatus.outForDelivery.defaultEventNote),
      findsOneWidget,
    );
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
    expect(find.text('Belum ada paket'), findsOneWidget);
  });
}
