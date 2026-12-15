import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';

import '../models/courier.dart';

/// The only layer that talks to Hive for couriers.
///
/// Remembers the courier list and which courier was picked, so the app opens
/// on the same courier after a restart.
class CourierRepository {
  CourierRepository(this._box);

  static const boxName = 'courier_settings';
  static const _couriersKey = 'couriers';
  static const _selectedKey = 'selectedCourierId';

  final Box<String> _box;

  Future<List<Courier>> loadCouriers() async {
    final raw = _box.get(_couriersKey);
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          Courier.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  Future<void> saveCouriers(List<Courier> couriers) => _box.put(
    _couriersKey,
    jsonEncode([for (final courier in couriers) courier.toJson()]),
  );

  Future<String?> loadSelectedId() async => _box.get(_selectedKey);

  Future<void> saveSelectedId(String? id) =>
      id == null ? _box.delete(_selectedKey) : _box.put(_selectedKey, id);
}
