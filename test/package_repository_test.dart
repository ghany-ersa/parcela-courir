import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/repositories/courier_repository.dart';
import 'package:parcela_courir/repositories/package_repository.dart';

import 'helpers/fakes.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('parcela_hive_');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('cached packages survive closing and reopening Hive', () async {
    final savedAt = DateTime.utc(2026, 12, 14, 2, 30);
    var box = await Hive.openBox<String>(PackageRepository.boxName);
    await PackageRepository(box).save('courier-1', [
      samplePackage(id: 'p1', status: PackageStatus.outForDelivery),
    ], savedAt: savedAt);

    await Hive.close(); // Same as quitting the app.
    Hive.init(dir.path);
    box = await Hive.openBox<String>(PackageRepository.boxName);
    final cached = await PackageRepository(box).load('courier-1');

    expect(cached!.packages.single.id, 'p1');
    expect(cached.packages.single.status, PackageStatus.outForDelivery);
    expect(cached.savedAt, savedAt);
    expect(await PackageRepository(box).load('courier-2'), isNull);
  });

  test('ignores an unreadable cache entry', () async {
    final box = await Hive.openBox<String>(PackageRepository.boxName);
    await box.put('courier-1', 'not json');

    expect(await PackageRepository(box).load('courier-1'), isNull);
  });

  test('remembers and clears the selected courier', () async {
    final box = await Hive.openBox<String>(CourierRepository.boxName);
    final repository = CourierRepository(box);

    await repository.saveSelectedId('courier-2');
    expect(await repository.loadSelectedId(), 'courier-2');

    await repository.saveSelectedId(null);
    expect(await repository.loadSelectedId(), isNull);
  });
}
