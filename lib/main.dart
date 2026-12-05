import 'package:flutter/material.dart';

import 'config.dart';
import 'providers/package_provider.dart';
import 'repositories/package_repository.dart';
import 'router/app_router.dart';
import 'services/api_client.dart';
import 'services/package_service.dart';

void main() {
  final packageProvider = PackageProvider(
    service: PackageService(ApiClient(baseUrl: AppConfig.apiBaseUrl)),
    repository: PackageRepository(),
    courierId: AppConfig.courierId,
  )..load();

  runApp(MainApp(router: AppRouter(packageProvider: packageProvider)));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.router});

  final AppRouter router;
  //final package 

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      initialRoute: AppRouter.home,
      onGenerateRoute: router.onGenerateRoute,
    );
  }
}
