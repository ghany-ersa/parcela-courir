import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'providers/package_provider.dart';
import 'repositories/package_repository.dart';
import 'router/app_router.dart';
import 'services/api_client.dart';
import 'services/event_service.dart';
import 'services/package_service.dart';

void main() {
  final apiClient = ApiClient(baseUrl: AppConfig.apiBaseUrl);

  final packageProvider = PackageProvider(
    service: PackageService(apiClient),
    repository: PackageRepository(),
    courierId: AppConfig.courierId,
  )..load();

  final eventService = EventService(apiClient);

  runApp(
    MainApp(
      router: AppRouter(
        packageProvider: packageProvider,
        eventService: eventService,
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.router});

  final AppRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      initialRoute: AppRouter.home,
      onGenerateRoute: router.onGenerateRoute,
    );
  }
}