import '../models/package.dart';

/// The only layer that talks HTTP.
class PackageService {
  const PackageService({required this.baseUrl});

  final String baseUrl;

  // TODO: call the API with the HTTP package from the starter repository.
  Future<List<Package>> fetchPackages() async => const [];
}
