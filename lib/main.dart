import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'providers/courier_provider.dart';
import 'providers/event_provider.dart';
import 'providers/package_provider.dart';
import 'repositories/courier_repository.dart';
import 'repositories/package_repository.dart';
import 'router/app_router.dart';
import 'services/api_client.dart';
import 'services/event_service.dart';
import 'services/location_service.dart';
import 'services/package_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final packageBox = await Hive.openBox<String>(PackageRepository.boxName);
  final courierBox = await Hive.openBox<String>(CourierRepository.boxName);

  final api = ApiClient(baseUrl: AppConfig.apiBaseUrl);
  runApp(
    MainApp(
      packageService: PackageService(api),
      eventService: EventService(api),
      packageRepository: PackageRepository(packageBox),
      courierRepository: CourierRepository(courierBox),
    ),
  );
}

/// Creates the providers and the router. Tests pass fake services and
/// repositories here.
class MainApp extends StatefulWidget {
  const MainApp({
    super.key,
    required this.packageService,
    required this.eventService,
    required this.packageRepository,
    required this.courierRepository,
    this.locationService = const LocationService(),
    this.courierIds = AppConfig.courierIds,
    this.initialLocation = AppRouter.home,
  });

  final PackageService packageService;
  final EventService eventService;
  final List<String> courierIds;
  final PackageRepository packageRepository;
  final CourierRepository courierRepository;
  final LocationService locationService;
  final String initialLocation;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final CourierProvider _couriers;
  late final EventProvider _events;
  late final PackageProvider _packages;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _couriers = CourierProvider(
      courierIds: widget.courierIds,
      repository: widget.courierRepository,
    );
    _events = EventProvider(
      service: widget.eventService,
      location: widget.locationService,
    );
    _packages = PackageProvider(
      service: widget.packageService,
      events: widget.eventService,
      repository: widget.packageRepository,
    );
    // The package list always follows the courier picked in the dropdown.
    _couriers.addListener(_followCourier);
    _router = AppRouter.create(initialLocation: widget.initialLocation);
    _couriers.load();
  }

  void _followCourier() => _packages.selectCourier(_couriers.selectedId);

  @override
  void dispose() {
    _couriers.removeListener(_followCourier);
    _couriers.dispose();
    _events.dispose();
    _packages.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PackageService>.value(value: widget.packageService),
        Provider<EventService>.value(value: widget.eventService),
        ChangeNotifierProvider<CourierProvider>.value(value: _couriers),
        ChangeNotifierProvider<EventProvider>.value(value: _events),
        ChangeNotifierProvider<PackageProvider>.value(value: _packages),
      ],
      child: MaterialApp.router(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF087E65)),
        routerConfig: _router,
      ),
    );
  }
}
