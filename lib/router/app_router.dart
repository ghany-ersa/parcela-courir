import 'package:flutter/material.dart';

import '../providers/package_provider.dart';
import '../screens/add_event_screen.dart';
import '../screens/home_screen.dart';
import '../screens/package_timeline_screen.dart';
import '../services/event_service.dart';

import '../screens/update_status_screen.dart';

// TODO: aktifkan setelah PackageDetailScreen menerima `packageId`.
// import '../screens/package_detail_screen.dart';

class AppRouter {
  const AppRouter({required this.packageProvider, required this.eventService});

  final PackageProvider packageProvider;
  final EventService eventService;

  static const home = '/';

  static String packageDetail(String packageId) =>
      '/packages/${Uri.encodeComponent(packageId)}';

  static String updateStatus(String packageId) =>
      '${packageDetail(packageId)}/status';

  static String packageTimeline(String packageId) =>
      '/packages/${Uri.encodeComponent(packageId)}/events';

  static String addEvent(String packageId) =>
      '${packageTimeline(packageId)}/new';

  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final segments = Uri.parse(settings.name ?? '').pathSegments;

    final Widget? page = switch (segments) {
      [] => HomeScreen(provider: packageProvider),
      ['packages', final id, 'events'] => PackageTimelineScreen(
        packageId: id,
        eventService: eventService,
      ),
      ['packages', final id, 'events', 'new'] => AddEventScreen(
        packageId: id,
        eventService: eventService,
      ),
      ['packages', final id, 'status'] => UpdateStatusScreen(
        packageId: id,
        provider: packageProvider,
      ),
      // TODO: aktifkan setelah PackageDetailScreen menerima `packageId`.
      // ['packages', final id] => PackageDetailScreen(packageId: id),
      _ => null,
    };

    if (page == null) return null;

    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => page);
  }
}
