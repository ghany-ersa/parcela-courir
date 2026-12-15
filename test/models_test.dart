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

  group('PackageStatus transitions', () {
    test('only move forward, one step at a time', () {
      expect(PackageStatus.created.nextStatuses, [PackageStatus.pickedUp]);
      expect(PackageStatus.pickedUp.nextStatuses, [
        PackageStatus.outForDelivery,
      ]);
      expect(PackageStatus.outForDelivery.nextStatuses, [
        PackageStatus.delivered,
        PackageStatus.failed,
      ]);
    });

    test('delivered and failed are final', () {
      expect(PackageStatus.delivered.isFinal, isTrue);
      expect(PackageStatus.failed.isFinal, isTrue);
      expect(PackageStatus.outForDelivery.isFinal, isFalse);
    });

    test('every status has a default timeline text', () {
      for (final status in PackageStatus.values) {
        expect(status.defaultEventNote, isNotEmpty);
      }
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
    test('reads the shared server\'s format, without optional fields', () {
      final event = Event.fromJson({
        'id': 'e6',
        'packageId': '2',
        'status': 'picked_up',
        'note': 'Paket diambil kurir',
        'timestamp': '2026-12-04T03:15:00Z',
      });

      expect(event.status, PackageStatus.pickedUp);
      expect(event.note, 'Paket diambil kurir');
      expect(event.location, isNull);
      expect(event.timestamp, DateTime.utc(2026, 12, 4, 3, 15));
    });
  });
}
