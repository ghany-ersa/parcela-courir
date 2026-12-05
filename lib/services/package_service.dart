import '../models/package.dart';
import '../models/package_status.dart';
import 'api_client.dart';

class PackageService {
  const PackageService(this._api);

  final ApiClient _api;

  /// GET /packages?courierId=
  Future<List<Package>> fetchPackages(String courierId) async {
    final json = await _api.get(['packages'], query: {'courierId': courierId});
    return (json as List)
        .map((item) => Package.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// GET /packages/:id
  Future<Package> fetchPackage(String id) async {
    final json = await _api.get(['packages', id]);
    return Package.fromJson(json as Map<String, dynamic>);
  }

  /// PATCH /packages/:id
  Future<Package> updateStatus(String id, PackageStatus status) async {
    final json = await _api.patch(['packages', id], {'status': status.value});
    return Package.fromJson(json as Map<String, dynamic>);
  }
}
