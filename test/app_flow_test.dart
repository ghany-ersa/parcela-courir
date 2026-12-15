import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/event.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/services/location_service.dart';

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
    // The form opened with the pin on the courier's current position.
    expect(
      find.textContaining('Lokasi Anda saat ini: Lat -7.97500, Long 112.62490'),
      findsOneWidget,
    );
    await tester.tap(find.text('Simpan timeline'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Timeline Package'), findsOneWidget);
    expect(find.text('Sampai di Pos A'), findsOneWidget);
    expect(find.text('Pos Blimbing'), findsOneWidget);
    final added = harness.events.events.last;
    expect(added.status, PackageStatus.pickedUp);
    expect(added.location, 'Pos Blimbing');
    expect(added.lat, -7.975);
    expect(added.long, 112.6249);
    // The timeline now shows the route map with the new point.
    expect(find.byType(FlutterMap), findsOneWidget);
  });

  testWidgets('suggestions follow the status and fill the event text', (
    tester,
  ) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(id: 'a1')]),
    );
    await tester.pumpWidget(
      harness.app(initialLocation: '/packages/a1/events/new'),
    );
    await tester.pumpAndSettle();
    TextField eventField() => tester.widget<TextField>(
      find.descendant(
        of: find.byType(TextFormField).first,
        matching: find.byType(TextField),
      ),
    );

    // picked_up: pick-up and hub suggestions, and a matching example.
    expect(find.text('Contoh: Paket diambil kurir'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Sampai di Pos …'), findsOneWidget);
    expect(
      find.widgetWithText(ActionChip, 'Penerima tidak di rumah'),
      findsNothing,
    );

    // A started text: filled without "…", ready to finish.
    await tester.tap(find.widgetWithText(ActionChip, 'Sampai di Pos …'));
    await tester.pumpAndSettle();
    expect(eventField().controller!.text, 'Sampai di Pos ');
    expect(eventField().focusNode!.hasFocus, isTrue);

    // A full text replaces it and can be saved as is.
    await tester.tap(
      find.widgetWithText(ActionChip, 'Paket transit di gudang'),
    );
    await tester.pumpAndSettle();
    expect(eventField().controller!.text, 'Paket transit di gudang');
    await tester.tap(find.text('Simpan timeline'));
    await tester.pumpAndSettle();
    expect(harness.events.events.single.note, 'Paket transit di gudang');
  });

  testWidgets('a failed package suggests delivery problems instead', (
    tester,
  ) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(
        packages: [samplePackage(id: 'f1', status: PackageStatus.failed)],
      ),
    );
    await tester.pumpWidget(
      harness.app(initialLocation: '/packages/f1/events/new'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contoh: Penerima tidak di rumah'), findsOneWidget);
    expect(
      find.widgetWithText(ActionChip, 'Alamat tidak ditemukan'),
      findsOneWidget,
    );
    expect(find.widgetWithText(ActionChip, 'Sampai di Pos …'), findsNothing);
  });

  testWidgets('opens on the current location; a tap or clear replaces it', (
    tester,
  ) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(id: 'a1')]),
    );
    await tester.pumpWidget(
      harness.app(initialLocation: '/packages/a1/events/new'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Lokasi Anda saat ini'), findsOneWidget);

    await tester.tap(find.byType(FlutterMap), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lokasi Anda saat ini'), findsNothing);
    expect(find.textContaining('Lat -7.9'), findsOneWidget);

    await tester.tap(find.text('Hapus titik'));
    await tester.pumpAndSettle();
    expect(
      find.text('Ketuk peta untuk menandai lokasi kejadian.'),
      findsOneWidget,
    );
  });

  testWidgets('without location access the form opens quietly', (tester) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(id: 'a1')]),
    );
    harness.location.error = const LocationException('Izin lokasi ditolak.');
    await tester.pumpWidget(
      harness.app(initialLocation: '/packages/a1/events/new'),
    );
    await tester.pumpAndSettle();

    // No pin and no error until the courier asks for the location.
    expect(
      find.text('Ketuk peta untuk menandai lokasi kejadian.'),
      findsOneWidget,
    );
    expect(find.text('Izin lokasi ditolak.'), findsNothing);

    await tester.tap(find.text('Gunakan lokasi saya'));
    await tester.pumpAndSettle();
    expect(find.text('Izin lokasi ditolak.'), findsOneWidget);
  });

  testWidgets('selecting an event with a point highlights it', (tester) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(id: 'a1')]),
      events: FakeEventService(
        events: [
          for (final (i, place) in ['Gudang Malang', 'Pos Blimbing'].indexed)
            Event(
              id: 'e$i',
              packageId: 'a1',
              status: PackageStatus.pickedUp,
              note: 'Sampai di $place',
              location: place,
              lat: -7.98 + i * 0.04,
              long: 112.63 + i * 0.01,
              timestamp: DateTime.utc(2026, 12, 14, 2 + i),
            ),
        ],
      ),
    );
    await tester.pumpWidget(
      harness.app(initialLocation: '/packages/a1/events'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Sampai di Gudang Malang'));
    await tester.pumpAndSettle();
    final card = tester.widget<Card>(
      find.ancestor(
        of: find.text('Sampai di Gudang Malang'),
        matching: find.byType(Card),
      ),
    );
    expect(card.color, isNotNull);
  });

  for (final width in [360.0, 1000.0]) {
    testWidgets('the status form suggests notes for the chosen status '
        '(${width.toInt()} px)', (tester) async {
      final hasFonts = await loadRealFonts();
      setWindow(tester, width, 1600);
      final harness = AppHarness(
        packages: FakePackageService(
          packages: [
            samplePackage(id: 'a1', status: PackageStatus.outForDelivery),
          ],
        ),
      );
      await tester.pumpWidget(
        harness.app(initialLocation: '/packages/a1/status'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ActionChip), findsNothing);

      await tester.tap(find.byType(DropdownButtonFormField<PackageStatus>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(PackageStatus.failed.label).last);
      await tester.pumpAndSettle();

      expect(find.text('Boleh kosong: "Pengiriman gagal"'), findsOneWidget);
      expect(
        find.widgetWithText(ActionChip, 'Penerima tidak di rumah'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull); // No overflow with the chips.

      final chip = find.widgetWithText(ActionChip, 'Alamat tidak ditemukan');
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
      final save = find.text('Simpan status');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      final event = harness.events.events.single;
      expect(event.status, PackageStatus.failed);
      expect(event.note, 'Alamat tidak ditemukan');
      if (!hasFonts) markTestSkipped('Real fonts not found.');
    });
  }

  testWidgets('a status change keeps where it happened', (tester) async {
    setWindow(tester, 1000, 1600);
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(id: 'a1')]),
    );
    await tester.pumpWidget(
      harness.app(initialLocation: '/packages/a1/status'),
    );
    await tester.pumpAndSettle();

    // The map starts on the courier's current position.
    expect(find.textContaining('Lokasi Anda saat ini'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<PackageStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(PackageStatus.outForDelivery.label).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Lokasi (opsional)'),
      'Pos Klojen',
    );
    await tester.tap(find.text('Simpan status'));
    await tester.pumpAndSettle();

    final event = harness.events.events.single;
    expect(event.status, PackageStatus.outForDelivery);
    expect(event.location, 'Pos Klojen');
    expect(event.lat, -7.975);
    expect(event.long, 112.6249);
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

  testWidgets('events at the same spot share one pin', (tester) async {
    setWindow(tester, 1000, 1600);
    Event at(int i, double lat) => Event(
      id: 'e$i',
      packageId: 'a1',
      status: PackageStatus.pickedUp,
      note: 'Event $i',
      lat: lat,
      long: 112.63,
      timestamp: DateTime.utc(2026, 12, 14, i),
    );
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(id: 'a1')]),
      events: FakeEventService(
        events: [at(1, -7.98), at(2, -7.98), at(3, -7.94)],
      ),
    );
    await tester.pumpWidget(
      harness.app(initialLocation: '/packages/a1/events'),
    );
    await tester.pumpAndSettle();

    expect(find.text('1–2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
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
