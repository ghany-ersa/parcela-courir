import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';

import '../models/package.dart';

/// Packages as they were last loaded from the API.
class CachedPackages {
  const CachedPackages({required this.packages, required this.savedAt});

  final List<Package> packages;
  final DateTime savedAt;
}

/// The only layer that talks to Hive for packages.
///
/// Keeps the last list loaded for each courier, so it survives an app restart
/// and can be shown when the API cannot be reached.
class PackageRepository {
  PackageRepository(this._box);

  static const boxName = 'package_cache';

  final Box<String> _box;

  Future<CachedPackages?> load(String courierId) async {
    final raw = _box.get(courierId);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return CachedPackages(
        packages: [
          for (final item in json['packages'] as List)
            Package.fromJson(item as Map<String, dynamic>),
        ],
        savedAt: DateTime.parse(json['savedAt'] as String),
      );
    } on FormatException {
      return null; // Unreadable cache: behave as if there is none.
    } on TypeError {
      return null;
    }
  }

  Future<void> save(
    String courierId,
    List<Package> packages, {
    DateTime? savedAt,
  }) {
    return _box.put(
      courierId,
      jsonEncode({
        'savedAt': (savedAt ?? DateTime.now()).toUtc().toIso8601String(),
        'packages': [for (final package in packages) package.toJson()],
      }),
    );
  }
}
