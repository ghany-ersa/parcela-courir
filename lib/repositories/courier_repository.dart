import 'package:hive_ce/hive_ce.dart';

/// The only layer that talks to Hive for couriers.
///
/// Remembers which courier was picked, so the app opens on the same courier
/// after a restart.
class CourierRepository {
  CourierRepository(this._box);

  static const boxName = 'courier_settings';
  static const _selectedKey = 'selectedCourierId';

  final Box<String> _box;

  Future<String?> loadSelectedId() async => _box.get(_selectedKey);

  Future<void> saveSelectedId(String? id) =>
      id == null ? _box.delete(_selectedKey) : _box.put(_selectedKey, id);
}
