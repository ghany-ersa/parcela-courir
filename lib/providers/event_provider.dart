import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../models/event.dart';
import '../models/package.dart';
import '../services/event_service.dart';
import '../services/location_service.dart';

/// Adds progress events to a package's timeline, such as "Sampai di Pos A",
/// and finds the courier's position for them.
class EventProvider extends ChangeNotifier {
  EventProvider({required this._service, required this._location});

  final EventService _service;
  final LocationService _location;

  bool _isSaving = false;
  bool _isLocating = false;

  bool get isSaving => _isSaving;
  bool get isLocating => _isLocating;

  /// The device's current position. Throws [LocationException], whose message
  /// can be shown as is.
  Future<LatLng> locate() async {
    if (_isLocating) throw StateError('Lokasi sedang dicari.');
    _isLocating = true;
    notifyListeners();
    try {
      return await _location.currentPosition();
    } finally {
      _isLocating = false;
      notifyListeners();
    }
  }

  /// Saves an event with POST /events. The event always takes the package's
  /// current status: the courier describes what happened, not a status.
  Future<Event> addEvent(
    Package package, {
    required String note,
    String? location,
    LatLng? position,
  }) async {
    final text = note.trim();
    if (text.isEmpty) throw ArgumentError.value(note, 'note', 'is empty');
    if (_isSaving) throw StateError('Permintaan lain sedang diproses.');

    _isSaving = true;
    notifyListeners();
    try {
      final place = location?.trim();
      final now = DateTime.now().toUtc();
      return await _service.addEvent(
        Event(
          id: 'evt-${now.microsecondsSinceEpoch}',
          packageId: package.id,
          status: package.status,
          note: text,
          location: place == null || place.isEmpty ? null : place,
          lat: position?.latitude,
          long: position?.longitude,
          timestamp: now,
        ),
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
