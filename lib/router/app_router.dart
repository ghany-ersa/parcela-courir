import 'package:flutter/material.dart';

import '../providers/package_provider.dart';
import '../screens/home_screen.dart';

class AppRouter {
  const AppRouter({required this.packageProvider});

  static const home = '/';

  final PackageProvider packageProvider;

  Route<void>? onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      home => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => HomeScreen(provider: packageProvider),
      ),
      _ => null,
    };
  }
}
