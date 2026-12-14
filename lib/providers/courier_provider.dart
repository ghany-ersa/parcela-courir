import 'package:flutter/foundation.dart';

import '../models/courier.dart';
import '../repositories/courier_repository.dart';
import '../services/api_client.dart';
import '../services/courier_service.dart';

/// Holds the courier list and which courier is picked. There is no login:
/// the courier is chosen from a dropdown and remembered between launches.
class CourierProvider extends ChangeNotifier {
  CourierProvider({required this._service, required this._repository});

  final CourierService _service;
  final CourierRepository _repository;

  List<Courier> _couriers = const [];
  String? _selectedId;
  bool _isLoading = false;
  String? _error;

  List<Courier> get couriers => _couriers;
  String? get selectedId => _selectedId;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Restores the saved list and selection, then refreshes the list.
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_couriers.isEmpty) _couriers = await _repository.loadCouriers();
      _selectedId ??= await _repository.loadSelectedId();
      notifyListeners();

      final fresh = await _service.fetchCouriers();
      _couriers = List.unmodifiable(fresh);
      await _repository.saveCouriers(fresh);
      if (_selectedId != null && !fresh.any((c) => c.id == _selectedId)) {
        await select(null); // The saved courier no longer exists.
      }
    } catch (error) {
      _error = userMessage(error);
      debugPrint('CourierProvider.load failed: ${_detailsOf(error)}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> select(String? id) async {
    if (id == _selectedId) return;
    _selectedId = id;
    notifyListeners();
    await _repository.saveSelectedId(id);
  }
}

String _detailsOf(Object error) =>
    error is ApiException ? (error.details ?? error.message) : '$error';
