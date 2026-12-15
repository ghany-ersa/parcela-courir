import 'package:flutter/foundation.dart';

import '../repositories/courier_repository.dart';

/// Holds which courier is picked. There is no login: the courier is chosen
/// from a fixed list and remembered between launches.
class CourierProvider extends ChangeNotifier {
  CourierProvider({required List<String> courierIds, required this._repository})
    : couriers = List.unmodifiable(courierIds);

  final CourierRepository _repository;

  /// The courier IDs to choose from.
  final List<String> couriers;

  String? _selectedId;
  bool _isLoading = false;

  String? get selectedId => _selectedId;
  bool get isLoading => _isLoading;

  /// Restores the courier picked last time, or picks the first one.
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    String? saved;
    try {
      saved = await _repository.loadSelectedId();
    } catch (error) {
      debugPrint('CourierProvider.load failed: $error');
    }
    _isLoading = false;
    await select(
      couriers.contains(saved) ? saved : couriers.firstOrNull,
      force: true,
    );
  }

  Future<void> select(String? id, {bool force = false}) async {
    if (id == _selectedId && !force) return;
    _selectedId = id;
    notifyListeners();
    try {
      await _repository.saveSelectedId(id);
    } catch (error) {
      debugPrint('Could not save the selected courier: $error');
    }
  }
}
