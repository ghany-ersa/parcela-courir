import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// OpenStreetMap tiles and the attribution their usage policy requires.
abstract final class MapTiles {
  /// Where maps open when there is no point yet: Malang.
  static const defaultCenter = LatLng(-7.9666, 112.6326);

  /// Tests set this to avoid loading tiles from the network.
  @visibleForTesting
  static TileProvider? testTileProvider;

  static Widget layer() => TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'com.example.parcela_courir',
    tileProvider: testTileProvider,
  );

  static Widget attribution() =>
      SimpleAttributionLayer.singleLink(text: '© OpenStreetMap contributors');
}
