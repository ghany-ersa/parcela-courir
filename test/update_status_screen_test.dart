import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/screens/update_status_screen.dart';

import 'helpers/app_harness.dart';
import 'helpers/fakes.dart';

void main() {
  final dropdown = find.byType(DropdownButtonFormField<PackageStatus>);
  final save = find.text('Simpan status');
  final note = find.widgetWithText(TextField, 'Catatan (opsional)');

  /// Scrolls to the save button first: with the suggestions and the map the
  /// form is taller than the test window.
  Future<void> tapSave(WidgetTester tester) async {
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
  }

  Future<AppHarness> openScreen(
    WidgetTester tester,
    PackageStatus status, {
    String id = 'pkg-1',
    double width = 1000,
  }) async {
    setWindow(tester, width, 920);
    final harness = AppHarness(
      packages: FakePackageService(packages: [samplePackage(status: status)]),
      courierSettings: FakeCourierRepository(selectedId: 'courier-1'),
    );
    await tester.pumpWidget(
      harness.app(initialLocation: '/packages/$id/status'),
    );
    await tester.pumpAndSettle();
    return harness;
  }

  Future<void> choose(WidgetTester tester, PackageStatus status) async {
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(status.label).last);
    await tester.pumpAndSettle();
  }

  const transitions = {
    PackageStatus.created: [PackageStatus.pickedUp],
    PackageStatus.pickedUp: [PackageStatus.outForDelivery],
    PackageStatus.outForDelivery: [
      PackageStatus.delivered,
      PackageStatus.failed,
    ],
  };

  for (final entry in transitions.entries) {
    testWidgets('only shows valid choices for ${entry.key.value}', (
      tester,
    ) async {
      await openScreen(tester, entry.key);
      expect(find.text('TRK-pkg-1'), findsOneWidget);
      expect(find.text(entry.key.label), findsOneWidget);
      expect(find.text('Catatan (opsional)'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Simpan status'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      final options = tester.widgetList<DropdownMenuItem<PackageStatus>>(
        find.byType(DropdownMenuItem<PackageStatus>),
      );
      expect(options.map((item) => item.value).toSet(), entry.value.toSet());
    });
  }

  for (final status in [PackageStatus.delivered, PackageStatus.failed]) {
    testWidgets('hides the entire form for ${status.value}', (tester) async {
      await openScreen(tester, status);
      expect(find.text(status.label), findsOneWidget);
      expect(find.textContaining('sudah final'), findsOneWidget);
      expect(dropdown, findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(save, findsNothing);
    });
  }

  testWidgets('saves one trimmed note and returns to the previous page', (
    tester,
  ) async {
    final app = await openScreen(tester, PackageStatus.pickedUp);
    await choose(tester, PackageStatus.outForDelivery);
    await tester.enterText(note, '  Menuju lokasi  ');
    await tapSave(tester);
    await tester.pumpAndSettle();

    expect(app.packages.packages.single.status, PackageStatus.outForDelivery);
    final event = app.events.events.single;
    expect(event.packageId, 'pkg-1');
    expect(event.status, PackageStatus.outForDelivery);
    expect(event.note, 'Menuju lokasi');
    expect(find.byType(UpdateStatusScreen), findsNothing);
    expect(find.text('Status TRK-pkg-1: Dalam pengantaran.'), findsOneWidget);
  });

  testWidgets('can scroll to save with the keyboard open on a phone', (
    tester,
  ) async {
    final app = await openScreen(
      tester,
      PackageStatus.outForDelivery,
      width: 360,
    );
    await choose(tester, PackageStatus.delivered);
    await tester.enterText(note, 'Diterima Budi');
    tester.view.viewInsets = const FakeViewPadding(bottom: 420);
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tapSave(tester);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(app.events.events.single.note, 'Diterima Budi');
    expect(app.packages.packages.single.status, PackageStatus.delivered);
  });

  testWidgets('accepts a blank note and lets the provider supply the text', (
    tester,
  ) async {
    final app = await openScreen(tester, PackageStatus.created);
    await choose(tester, PackageStatus.pickedUp);
    await tester.enterText(note, '   ');
    await tapSave(tester);
    await tester.pumpAndSettle();
    expect(app.packages.packages.single.status, PackageStatus.pickedUp);
    expect(app.events.events.single.note?.trim(), isNotEmpty);
  });

  testWidgets('keeps the draft when saving fails and allows a retry', (
    tester,
  ) async {
    final app = await openScreen(tester, PackageStatus.outForDelivery);
    app.packages.failing = true;
    await choose(tester, PackageStatus.failed);
    await tester.enterText(note, 'Penerima tidak di rumah');
    await tapSave(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('belum terkonfirmasi'), findsOneWidget);
    expect(
      find.widgetWithText(TextField, 'Penerima tidak di rumah'),
      findsOneWidget,
    );
    expect(app.packages.packages.single.status, PackageStatus.outForDelivery);
    expect(app.events.events, isEmpty);

    app.packages.failing = false;
    await tapSave(tester);
    await tester.pumpAndSettle();
    expect(app.events.events.single.status, PackageStatus.failed);
    expect(app.events.events.single.note, 'Penerima tidak di rumah');
  });

  testWidgets('shows a not-found message for an unknown package', (
    tester,
  ) async {
    await openScreen(tester, PackageStatus.created, id: 'missing');
    expect(find.text('Paket tidak ditemukan.'), findsOneWidget);
    expect(save, findsNothing);
  });
}
