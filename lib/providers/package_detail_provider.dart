import 'package:flutter/foundation.dart';

import '../models/package.dart';
import '../services/api_client.dart';
import '../services/package_service.dart';

/// Holds one package for the detail page, loaded with GET /packages/:id.
class PackageDetailProvider extends ChangeNotifier {
  PackageDetailProvider({
    required this._service,
    required this.packageId,
    this._fallback,
  });

  final PackageService _service;
  final String packageId;

  /// Where to find a saved copy when the API cannot be reached.
  final Package? Function(String id)? _fallback;

  Package? _package;
  bool _isLoading = false;
  bool _notFound = false;
  bool _isShowingCache = false;
  String? _error;
  bool _disposed = false;

  Package? get package => _package;
  bool get isLoading => _isLoading;
  bool get notFound => _notFound;
  bool get isShowingCache => _isShowingCache;
  String? get error => _error;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    _notify();

    try {
      _package = await _service.fetchPackage(packageId);
      _notFound = false;
      _isShowingCache = false;
    } catch (error) {
      if (error is ApiException && error.isNotFound) {
        _package = null;
        _notFound = true;
        _isShowingCache = false;
      } else {
        _error = userMessage(error);
        final saved = _fallback?.call(packageId);
        if (saved != null) {
          _package = saved;
          _isShowingCache = true;
        }
      }
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
