import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/models/event.dart';
import 'package:parcela_courir/models/package.dart';
import 'package:parcela_courir/models/package_status.dart';

void main() {
  group('PackageStatus.fromValue', () {
    test('reads the API values', () {
      expect(PackageStatus.fromValue('picked_up'), PackageStatus.pickedUp);
      expect(
        PackageStatus.fromValue('out_for_delivery'),
        PackageStatus.outForDelivery,
      );
    });

    test('rejects an unknown value', () {
      expect(
        () => PackageStatus.fromValue('lost'),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Package', () {
    test('reads and writes the same JSON', () {
      final json = {
        'id': 'pkg-1',
        'trackingNo': 'TRK-1',
        'recipientName': 'Budi Santoso',
        'address': 'Jl. Veteran No. 1, Malang',
        'courierId': null,
        'status': 'delivered',
        'estimatedDelivery': '2026-12-20T09:30:00.000Z',
      };

      final package = Package.fromJson(json);

      expect(package.status, PackageStatus.delivered);
      expect(package.courierId, isNull);
      expect(package.estimatedDelivery, DateTime.utc(2026, 12, 20, 9, 30));
      expect(package.toJson(), json);
    });
  });

  group('Event', () {
    test('accepts whole-number coordinates and missing optional fields', () {
      final event = Event.fromJson({
        'id': 'evt-1',
        'packageId': 'pkg-1',
        'status': 'failed',
        'timestamp': '2026-12-14T08:00:00Z',
        'lat': -7,
        'long': 112,
      });

      expect(event.status, PackageStatus.failed);
      expect(event.lat, -7.0);
      expect(event.long, 112.0);
      expect(event.note, isNull);
      expect(event.location, isNull);
    });
  });
}
