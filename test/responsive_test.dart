import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/event.dart';
import 'package:parcela_courir/models/package.dart';
import 'package:parcela_courir/models/package_status.dart';

import 'helpers/app_harness.dart';
import 'helpers/fakes.dart';

/// Every page must lay out without overflow at 360 px (small phone) and
/// 1000 px (tablet or browser) wide.
void main() {
  final long = Package(
    id: 'p1',
    trackingNo: 'PCL-2400123456789',
    recipientName: 'Muhammad Aditya Pratama Nugroho Wicaksono',
    address:
        'Jl. Soekarno Hatta No. 123, Kelurahan Jatimulyo, Kecamatan '
        'Lowokwaru, Kota Malang, Jawa Timur 65141',
    courierId: 'courier-1',
    status: PackageStatus.outForDelivery,
    estimatedDelivery: DateTime.utc(2026, 12, 15, 9),
  );

  final pages = {
    'list': '/',
    'detail': '/packages/p1',
    'timeline': '/packages/p1/events',
    'add event': '/packages/p1/events/new',
    'update status': '/packages/p1/status',
    'not found': '/packages/missing',
    'error page': '/no/such/page',
  };

  for (final width in [360.0, 1000.0]) {
    for (final MapEntry(key: name, value: location) in pages.entries) {
      testWidgets('$name page fits at ${width.toInt()} px', (tester) async {
        final hasFonts = await loadRealFonts();
        setWindow(tester, width, 780);
        final harness = AppHarness(
          packages: FakePackageService(
            packages: [
              long,
              for (var i = 0; i < 4; i++)
                samplePackage(id: 'x$i', status: PackageStatus.values[i]),
            ],
          ),
          events: FakeEventService(
            events: [
              Event(
                id: 'e1',
                packageId: 'p1',
                status: PackageStatus.failed,
                note: 'Penerima tidak di rumah, paket akan dikirim ulang besok',
                location: 'Jl. Soekarno Hatta No. 123, Jatimulyo, Lowokwaru',
                lat: -7.9437,
                long: 112.6143,
                timestamp: DateTime.utc(2026, 12, 14, 7, 30),
              ),
              Event(
                id: 'e0',
                packageId: 'p1',
                status: PackageStatus.pickedUp,
                note: 'Sampai di Pos A',
                location: 'Pos Blimbing',
                lat: -7.9419,
                long: 112.6463,
                timestamp: DateTime.utc(2026, 12, 14, 3),
              ),
            ],
          ),
          courierSettings: FakeCourierRepository(selectedId: 'courier-1'),
        );

        await tester.pumpWidget(harness.app(initialLocation: location));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        if (!hasFonts) {
          markTestSkipped('Real fonts not found; checked with the test font.');
        }
      });
    }
  }
}
