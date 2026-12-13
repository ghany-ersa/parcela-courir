import 'package:flutter/material.dart';

import '../providers/package_provider.dart';
import '../screens/add_event_screen.dart';
import '../screens/home_screen.dart';
import '../screens/package_timeline_screen.dart';
import '../services/event_service.dart';

class AppRouter {
  const AppRouter({
    required this.packageProvider,
    required this.eventService,
  });

  final PackageProvider packageProvider;
  final EventService eventService;

  static const home = '/';

  static String packageTimeline(String packageId) =>
      '/packages/${Uri.encodeComponent(packageId)}/events';

  static String addEvent(String packageId) =>
      '${packageTimeline(packageId)}/new';

  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final segments = Uri.parse(settings.name ?? '').pathSegments;

    Widget? page;

    if (segments.isEmpty) {
      page = HomeScreen(provider: packageProvider);
    } else if (segments.length == 3 &&
        segments[0] == 'packages' &&
        segments[2] == 'events') {
      page = PackageTimelineScreen(
        packageId: segments[1],
        eventService: eventService,
      );
    } else if (segments.length == 4 &&
        segments[0] == 'packages' &&
        segments[2] == 'events' &&
        segments[3] == 'new') {
      page = AddEventScreen(
        packageId: segments[1],
        eventService: eventService,
      );
    }

    if (page == null) return null;

    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page!,
    );
  }
}