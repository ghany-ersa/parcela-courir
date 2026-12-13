import 'package:flutter/foundation.dart';
import '../models/package_status.dart';
import '../models/package.dart';
import '../repositories/package_repository.dart';
import '../services/package_service.dart';

/// Holds state. Widgets read it and never call services or repositories.
class PackageProvider extends ChangeNotifier {
  PackageProvider({
    required this._service,
    required this._repository,
    required this._courierId,
  });

  final PackageService _service;
  final PackageRepository _repository;
  final String _courierId;

  List<Package> _packages = const [];
  bool _isLoading = false;
  String? _error;

  List<Package> get packages => _packages;
  bool get isLoading => _isLoading;
  String? get error => _error;

bool _isSaving = false;
bool get isSaving => _isSaving;

Package? packageById(String id) {
  for (final package in _packages) {
    if (package.id == id) return package;
  }
  return null;
}

Future<Package> updateStatus(String id, PackageStatus status) async {
  if (_isLoading || _isSaving) {
    throw StateError('Permintaan lain sedang diproses.');
  }

  final current = packageById(id);
  if (current == null) {
    throw StateError('Paket tidak ditemukan.');
  }
  if (current.status == status) return current;

  _isSaving = true;
  notifyListeners();

  try {
    final saved = await _service.updateStatus(id, status);

    if (saved.id != id || saved.status != status) {
      throw const FormatException('Respons pembaruan status tidak sesuai.');
    }

    _packages = List.unmodifiable([
      for (final package in _packages)
        package.id == id ? saved : package,
    ]);

    try {
      await _repository.saveAll(_packages);
    } catch (error) {
      // Server sudah menyimpan status meski penulisan cache lokal gagal.
      debugPrint('Gagal memperbarui cache paket: $error');
    }

    return saved;
  } finally {
    _isSaving = false;
    notifyListeners();
  }
}

  /// Shows cached packages first, then refreshes them from the API.
  Future<void> load() async {
    if (_isLoading || _isSaving) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _packages = await _repository.getAll();
      notifyListeners();

      final fresh = await _service.fetchPackages(_courierId);
      await _repository.saveAll(fresh);
      _packages = fresh;
    } catch (e) {
      _error = 'Could not load packages';
      debugPrint('PackageProvider.load failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
