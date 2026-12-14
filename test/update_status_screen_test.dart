import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/providers/package_provider.dart';
import 'package:parcela_courir/screens/update_status_screen.dart';

import 'helpers/fakes.dart';

void main() {
  late FakePackageService service;
  late PackageProvider provider;

  setUp(() async {
    service = FakePackageService(packages: [samplePackage()]);
    provider = PackageProvider(
      service: service,
      repository: FakePackageRepository(),
    )..selectCourier('courier-1');
    while (provider.isLoading) {
      await Future<void>.delayed(Duration.zero);
    }
  });

  /// Opens the screen on top of a home page, as the app does.
  Future<void> openScreen(WidgetTester tester, String packageId) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => UpdateStatusScreen(
                    packageId: packageId,
                    provider: provider,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('saves the chosen status and returns to the previous page', (
    tester,
  ) async {
    await openScreen(tester, 'pkg-1');

    expect(find.text('TRK-pkg-1'), findsOneWidget);
    expect(find.text(PackageStatus.pickedUp.label), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<PackageStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(PackageStatus.delivered.label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan status'));
    await tester.pumpAndSettle();

    expect(service.packages.single.status, PackageStatus.delivered);
    expect(find.byType(UpdateStatusScreen), findsNothing);
    expect(
      find.text('Status TRK-pkg-1: ${PackageStatus.delivered.label}.'),
      findsOneWidget,
    );
  });

  testWidgets('shows a not-found message for an unknown package', (
    tester,
  ) async {
    await openScreen(tester, 'missing');

    expect(find.text('Paket tidak ditemukan.'), findsOneWidget);
    expect(find.text('Simpan status'), findsNothing);
  });
}
