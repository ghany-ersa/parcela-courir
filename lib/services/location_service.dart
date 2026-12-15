import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// The device's location could not be read. [message] is safe to show.
class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The only layer that talks to the device's GPS (or the browser's location).
class LocationService {
  const LocationService();

  Future<LatLng> currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationException(
          'Layanan lokasi di perangkat sedang mati.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const LocationException(
          'Izin lokasi ditolak. Tandai titiknya langsung di peta.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LatLng(position.latitude, position.longitude);
    } on LocationException {
      rethrow;
    } on TimeoutException {
      throw const LocationException(
        'Lokasi belum ditemukan. Coba lagi atau tandai di peta.',
      );
    } catch (_) {
      throw const LocationException(
        'Lokasi tidak bisa dibaca. Tandai titiknya langsung di peta.',
      );
    }
  }
}
