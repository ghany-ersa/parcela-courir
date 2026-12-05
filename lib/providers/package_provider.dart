import 'package:flutter/foundation.dart';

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

  /// Shows cached packages first, then refreshes them from the API.
  Future<void> load() async {
    if (_isLoading) return;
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
