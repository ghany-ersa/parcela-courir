import 'package:material_ui/material_ui.dart';

import '../models/package.dart';
import '../providers/package_provider.dart';
import '../screens/add_event_screen.dart';
import '../screens/home_screen.dart';
import '../screens/package_timeline_screen.dart';
import '../services/event_service.dart';

// TODO: aktifkan import setelah screen dibuat.
// import '../screens/package_detail_screen.dart
import '../screens/update_status_screen.dart';

class AppRouter {
  const AppRouter({
    required this.packageProvider,
    required this.eventService,
  });

  final PackageProvider packageProvider;
  final EventService eventService;

  static const home = '/';

  static String packageDetail(String id) =>
      '/packages/${Uri.encodeComponent(id)}';

  static String packageTimeline(String id) =>
      '${packageDetail(id)}/events';

  static String addEvent(String id) =>
      '${packageTimeline(id)}/new';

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
      final package = _findPackage(segments[1]);

      if (package != null) {
        page = AddEventScreen(
          package: package,
          eventService: eventService,
        );
      }
    }
    final Widget? page = switch (segments) {
      [] => HomeScreen(provider: packageProvider),
      ['packages', final id, 'status'] => UpdateStatusScreen(
  packageId: id,
  provider: packageProvider,
),
      // TODO: aktifkan tiap route setelah screen-nya dibuat. Setiap screen
      // menerima parameter `packageId`.
      // ['packages', final id] => PackageDetailScreen(packageId: id),
      // ['packages', final id, 'events'] => PackageTimelineScreen(packageId: id),
      // ['packages', final id, 'events', 'new'] => AddEventScreen(packageId: id),
      // ['packages', final id, 'status'] => UpdateStatusScreen(packageId: id),
      _ => null,
    };

    if (page == null) return null;

    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page!,
    );
  }

  Package? _findPackage(String id) {
    for (final package in packageProvider.packages) {
      if (package.id == id) return package;
    }
    return null;
  }
}