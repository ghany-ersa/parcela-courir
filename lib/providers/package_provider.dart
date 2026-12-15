import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../models/event.dart';
import '../models/package.dart';
import '../models/package_status.dart';
import '../repositories/package_repository.dart';
import '../services/api_client.dart';
import '../services/event_service.dart';
import '../services/package_service.dart';

/// Holds the packages of the selected courier. Widgets read it and never call
/// services or repositories.
class PackageProvider extends ChangeNotifier {
  PackageProvider({
    required this._service,
    required this._events,
    required this._repository,
  });

  final PackageService _service;
  final EventService _events;
  final PackageRepository _repository;

  String? _courierId;
  List<Package> _packages = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  DateTime? _cachedAt;
  int _request = 0;

  String? get courierId => _courierId;
  List<Package> get packages => _packages;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;

  /// Set when the API failed and [packages] come from the Hive cache: the
  /// time that cache was saved.
  DateTime? get cachedAt => _cachedAt;

  Package? packageById(String id) {
    for (final package in _packages) {
      if (package.id == id) return package;
    }
    return null;
  }

  /// Switches to another courier and loads their packages.
  void selectCourier(String? courierId) {
    if (courierId == _courierId) return;
    _courierId = courierId;
    _packages = const [];
    _error = null;
    _cachedAt = null;
    if (courierId != null) {
      load();
    } else {
      _request++; // Ignore any load still running for the old courier.
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Shows the cached list at once, then refreshes it from the API. If the API
  /// fails, the cached list stays visible and [cachedAt] says how old it is.
  Future<void> load() async {
    final courierId = _courierId;
    if (courierId == null || _isSaving) return;
    final request = ++_request;
    _isLoading = true;
    _error = null;
    notifyListeners();

    CachedPackages? cached;
    try {
      cached = await _repository.load(courierId);
      if (request != _request) return;
      if (cached != null && _packages.isEmpty) {
        _packages = List.unmodifiable(cached.packages);
        notifyListeners();
      }

      final fresh = await _service.fetchPackages(courierId);
      if (request != _request) return;
      _packages = List.unmodifiable(fresh);
      _cachedAt = null;
      await _saveCache();
    } catch (error) {
      if (request != _request) return;
      _error = userMessage(error);
      debugPrint('PackageProvider.load failed: ${_detailsOf(error)}');
      if (cached != null) {
        _packages = List.unmodifiable(cached.packages);
        _cachedAt = cached.savedAt;
      }
    } finally {
      if (request == _request) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Changes the status with PATCH /packages/:id, then records it on the
  /// timeline with POST /events, using [note] or the status's default text,
  /// and the [location] name and map [position] where it happened.
  ///
  /// Only the next statuses of the current one are allowed. Throws if either
  /// call fails; when only the timeline call fails, [packages] already shows
  /// the new status.
  Future<Package> updateStatus(
    String id,
    PackageStatus status, {
    String? note,
    String? location,
    LatLng? position,
  }) async {
    if (_isLoading || _isSaving) {
      throw StateError('Permintaan lain sedang diproses.');
    }

    final current = packageById(id);
    if (current == null) {
      throw StateError('Paket tidak ditemukan.');
    }
    if (current.status == status) return current;
    if (!current.status.nextStatuses.contains(status)) {
      throw StateError(
        'Status ${current.status.label} tidak bisa diubah ke ${status.label}.',
      );
    }

    _isSaving = true;
    notifyListeners();

    try {
      final saved = await _service.updateStatus(id, status);

      if (saved.id != id || saved.status != status) {
        throw const FormatException('Respons pembaruan status tidak sesuai.');
      }

      _packages = List.unmodifiable([
        for (final package in _packages) package.id == id ? saved : package,
      ]);
      // The server has saved the status even if the local cache write fails.
      await _saveCache();

      final text = note?.trim();
      final place = location?.trim();
      final now = DateTime.now().toUtc();
      await _events.addEvent(
        Event(
          id: 'evt-${now.microsecondsSinceEpoch}',
          packageId: id,
          status: status,
          note: text == null || text.isEmpty ? status.defaultEventNote : text,
          location: place == null || place.isEmpty ? null : place,
          lat: position?.latitude,
          long: position?.longitude,
          timestamp: now,
        ),
      );
      return saved;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> _saveCache() async {
    final courierId = _courierId;
    if (courierId == null) return;
    try {
      await _repository.save(courierId, _packages);
    } catch (error) {
      debugPrint('Gagal memperbarui cache paket: $error');
    }
  }
}

String _detailsOf(Object error) =>
    error is ApiException ? (error.details ?? error.message) : '$error';
