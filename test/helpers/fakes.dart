import 'package:parcela_courir/models/package.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/repositories/package_repository.dart';
import 'package:parcela_courir/services/api_client.dart';
import 'package:parcela_courir/services/package_service.dart';

Package samplePackage({
  String id = 'pkg-1',
  PackageStatus status = PackageStatus.pickedUp,
}) => Package(
  id: id,
  trackingNo: 'TRK-$id',
  recipientName: 'Budi Santoso',
  address: 'Jl. Veteran No. 1, Malang',
  courierId: 'courier-1',
  status: status,
);

/// Answers like the API without any network.
class FakePackageService implements PackageService {
  FakePackageService({List<Package> packages = const []})
    : packages = List.of(packages);

  List<Package> packages;

  /// When true, every call fails like an unreachable server.
  bool failing = false;

  final requestedCourierIds = <String>[];

  @override
  Future<List<Package>> fetchPackages(String courierId) async {
    requestedCourierIds.add(courierId);
    if (failing) throw const ApiException(503, 'Service unavailable');
    return List.of(packages);
  }

  @override
  Future<Package> fetchPackage(String id) async {
    if (failing) throw const ApiException(503, 'Service unavailable');
    return packages.firstWhere((p) => p.id == id);
  }

  @override
  Future<Package> updateStatus(String id, PackageStatus status) async {
    if (failing) throw const ApiException(503, 'Service unavailable');
    final current = packages.firstWhere((p) => p.id == id);
    final saved = Package(
      id: current.id,
      trackingNo: current.trackingNo,
      recipientName: current.recipientName,
      address: current.address,
      courierId: current.courierId,
      status: status,
      estimatedDelivery: current.estimatedDelivery,
    );
    packages = [for (final p in packages) p.id == id ? saved : p];
    return saved;
  }
}

/// Keeps the cache in memory, so tests do not depend on local storage.
class FakePackageRepository implements PackageRepository {
  FakePackageRepository([List<Package> cached = const []])
    : saved = List.of(cached);

  List<Package> saved;

  @override
  Future<List<Package>> getAll() async => List.of(saved);

  @override
  Future<void> saveAll(List<Package> packages) async {
    saved = List.of(packages);
  }
}
