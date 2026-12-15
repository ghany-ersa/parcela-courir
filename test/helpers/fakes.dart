import 'package:parcela_courir/models/courier.dart';
import 'package:parcela_courir/models/event.dart';
import 'package:parcela_courir/models/package.dart';
import 'package:parcela_courir/models/package_status.dart';
import 'package:parcela_courir/repositories/courier_repository.dart';
import 'package:parcela_courir/repositories/package_repository.dart';
import 'package:parcela_courir/services/api_client.dart';
import 'package:parcela_courir/services/courier_service.dart';
import 'package:parcela_courir/services/event_service.dart';
import 'package:parcela_courir/services/package_service.dart';

const offline = ApiException(
  0,
  'Tidak dapat terhubung ke server. Periksa koneksi lalu coba lagi.',
);

Package samplePackage({
  String id = 'pkg-1',
  String courierId = 'courier-1',
  PackageStatus status = PackageStatus.pickedUp,
}) => Package(
  id: id,
  trackingNo: 'TRK-$id',
  recipientName: 'Budi Santoso',
  address: 'Jl. Veteran No. 1, Malang',
  courierId: courierId,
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
    if (failing) throw offline;
    return [
      for (final p in packages)
        if (p.courierId == courierId) p,
    ];
  }

  @override
  Future<Package> fetchPackage(String id) async {
    if (failing) throw offline;
    for (final p in packages) {
      if (p.id == id) return p;
    }
    throw const ApiException(404, 'Data tidak ditemukan.');
  }

  @override
  Future<Package> updateStatus(String id, PackageStatus status) async {
    if (failing) throw offline;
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

class FakeEventService implements EventService {
  FakeEventService({List<Event> events = const []}) : events = List.of(events);

  List<Event> events;

  @override
  Future<List<Event>> fetchEvents(String packageId) async => [
    for (final e in events)
      if (e.packageId == packageId) e,
  ];

  @override
  Future<Event> addEvent(Event event) async {
    events.add(event);
    return event;
  }
}

class FakeCourierService implements CourierService {
  FakeCourierService({List<Courier>? couriers})
    : couriers =
          couriers ??
          const [
            Courier(id: 'courier-1', name: 'Andi'),
            Courier(id: 'courier-2', name: 'Rina'),
          ];

  List<Courier> couriers;
  bool failing = false;

  @override
  Future<List<Courier>> fetchCouriers() async {
    if (failing) throw offline;
    return List.of(couriers);
  }
}

/// Keeps the cache in memory, so tests do not depend on local storage.
class FakePackageRepository implements PackageRepository {
  final saved = <String, CachedPackages>{};

  @override
  Future<CachedPackages?> load(String courierId) async => saved[courierId];

  @override
  Future<void> save(
    String courierId,
    List<Package> packages, {
    DateTime? savedAt,
  }) async {
    saved[courierId] = CachedPackages(
      packages: List.of(packages),
      savedAt: savedAt ?? DateTime.now(),
    );
  }
}

class FakeCourierRepository implements CourierRepository {
  FakeCourierRepository({this.selectedId});

  List<Courier> couriers = const [];
  String? selectedId;

  @override
  Future<List<Courier>> loadCouriers() async => couriers;

  @override
  Future<void> saveCouriers(List<Courier> value) async => couriers = value;

  @override
  Future<String?> loadSelectedId() async => selectedId;

  @override
  Future<void> saveSelectedId(String? id) async => selectedId = id;
}
