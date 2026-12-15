import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/main.dart';

import 'fakes.dart';

/// The whole app wired to fakes, so tests can reach into the fakes.
class AppHarness {
  AppHarness({
    FakePackageService? packages,
    FakeEventService? events,
    this.courierIds = const ['courier-1', 'courier-2'],
    FakePackageRepository? packageCache,
    FakeCourierRepository? courierSettings,
  }) : packages = packages ?? FakePackageService(),
       events = events ?? FakeEventService(),
       packageCache = packageCache ?? FakePackageRepository(),
       courierSettings = courierSettings ?? FakeCourierRepository();

  final FakePackageService packages;
  final FakeEventService events;
  final List<String> courierIds;
  final FakePackageRepository packageCache;
  final FakeCourierRepository courierSettings;

  MainApp app({String initialLocation = '/'}) => MainApp(
    packageService: packages,
    eventService: events,
    courierIds: courierIds,
    packageRepository: packageCache,
    courierRepository: courierSettings,
    initialLocation: initialLocation,
  );
}

/// Sets the test window to [width] x [height] logical pixels.
void setWindow(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Loads Roboto and the Material icons from the Flutter SDK, so text has its
/// real width instead of the wider test font. Returns false if not found.
Future<bool> loadRealFonts() async {
  final fontsDir = _findMaterialFonts();
  if (fontsDir == null) return false;
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File('${fontsDir.path}/$file').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await load('Roboto', [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
    'Roboto-Light.ttf',
  ]);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
  return true;
}

Directory? _findMaterialFonts() {
  final roots = [
    if (Platform.environment['FLUTTER_ROOT'] case final root?)
      Directory('$root/bin/cache/artifacts'),
    for (
      var dir = File(Platform.resolvedExecutable).parent;
      dir.parent.path != dir.path;
      dir = dir.parent
    )
      dir,
  ];
  for (final root in roots) {
    final candidate = Directory('${root.path}/material_fonts');
    if (File('${candidate.path}/Roboto-Regular.ttf').existsSync()) {
      return candidate;
    }
  }
  return null;
}
