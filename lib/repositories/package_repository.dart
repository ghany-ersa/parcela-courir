import '../models/package.dart';

/// The only layer that talks to Hive.
class PackageRepository {
  // TODO: replace this in-memory list with a Hive box.
  List<Package> _cache = const [];

  Future<List<Package>> getAll() async => _cache;

  Future<void> saveAll(List<Package> packages) async {
    _cache = List.unmodifiable(packages);
  }
}
