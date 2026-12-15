import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parcela_courir/main.dart';
import 'package:parcela_courir/screens/widgets/maps/map_tiles.dart';

import 'fakes.dart';

/// The whole app wired to fakes, so tests can reach into the fakes.
class AppHarness {
  AppHarness({
    FakePackageService? packages,
    FakeEventService? events,
    FakeLocationService? location,
    this.courierIds = const ['courier-1', 'courier-2'],
    FakePackageRepository? packageCache,
    FakeCourierRepository? courierSettings,
  }) : packages = packages ?? FakePackageService(),
       events = events ?? FakeEventService(),
       location = location ?? FakeLocationService(),
       packageCache = packageCache ?? FakePackageRepository(),
       courierSettings = courierSettings ?? FakeCourierRepository();

  final FakePackageService packages;
  final FakeEventService events;
  final FakeLocationService location;
  final List<String> courierIds;
  final FakePackageRepository packageCache;
  final FakeCourierRepository courierSettings;

  MainApp app({String initialLocation = '/'}) {
    // Maps draw blank tiles instead of loading OpenStreetMap.
    MapTiles.testTileProvider = BlankTileProvider();
    return MainApp(
      packageService: packages,
      eventService: events,
      courierIds: courierIds,
      locationService: location,
      packageRepository: packageCache,
      courierRepository: courierSettings,
      initialLocation: initialLocation,
    );
  }
}

/// A transparent 1x1 PNG for every map tile.
class BlankTileProvider extends TileProvider {
  static final _png = Uint8List.fromList(const [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0A,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0x00,
    0x01,
    0x00,
    0x00,
    0x05,
    0x00,
    0x01,
    0x0D,
    0x0A,
    0x2D,
    0xB4,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]);

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_png);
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
