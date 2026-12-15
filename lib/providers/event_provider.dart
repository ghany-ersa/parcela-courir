import 'package:flutter/foundation.dart';

import '../models/event.dart';
import '../models/package.dart';
import '../services/event_service.dart';

/// Adds progress events to a package's timeline, such as "Sampai di Pos A".
class EventProvider extends ChangeNotifier {
  EventProvider({required this._service});

  final EventService _service;

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  /// Saves an event with POST /events. The event always takes the package's
  /// current status: the courier describes what happened, not a status.
  Future<Event> addEvent(
    Package package, {
    required String note,
    String? location,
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
          timestamp: now,
        ),
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
