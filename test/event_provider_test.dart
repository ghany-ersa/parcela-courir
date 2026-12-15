import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/providers/event_provider.dart';
import 'package:parcela_courir/services/location_service.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeEventService service;
  late FakeLocationService location;
  late EventProvider provider;

  setUp(() {
    service = FakeEventService();
    location = FakeLocationService();
    provider = EventProvider(service: service, location: location);
  });

  test('saves the event with the package\'s current status', () async {
    final package = samplePackage(status: PackageStatus.pickedUp);

    await provider.addEvent(
      package,
      note: '  Sampai di Pos A  ',
      location: '  Pos Blimbing ',
    );

    final event = service.events.single;
    expect(event.packageId, package.id);
    expect(event.status, PackageStatus.pickedUp);
    expect(event.note, 'Sampai di Pos A');
    expect(event.location, 'Pos Blimbing');
    expect(provider.isSaving, isFalse);
  });

  test('saves the map position', () async {
    await provider.addEvent(
      samplePackage(),
      note: 'Sampai di Pos A',
      position: const LatLng(-7.9419, 112.6463),
    );

    final event = service.events.single;
    expect(event.lat, -7.9419);
    expect(event.long, 112.6463);
  });

  test('locate returns the device position', () async {
    location.position = const LatLng(-7.95, 112.61);

    expect(await provider.locate(), const LatLng(-7.95, 112.61));
    expect(provider.isLocating, isFalse);
  });

  test('locate passes on a readable error', () async {
    location.error = const LocationException('Izin lokasi ditolak.');

    await expectLater(provider.locate(), throwsA(isA<LocationException>()));
    expect(provider.isLocating, isFalse);
  });

  test('leaves out an empty location', () async {
    await provider.addEvent(
      samplePackage(),
      note: 'Sampai di Pos B',
      location: ' ',
    );

    expect(service.events.single.location, isNull);
  });

  test('rejects an empty note without calling the API', () async {
    expect(
      () => provider.addEvent(samplePackage(), note: '   '),
      throwsArgumentError,
    );
    expect(service.events, isEmpty);
  });

  test('is not left saving when the API fails', () async {
    service.failing = true;

    await expectLater(
      provider.addEvent(samplePackage(), note: 'Sampai di Pos A'),
      throwsA(anything),
    );
    expect(provider.isSaving, isFalse);
  });
}
