import 'package:material_ui/material_ui.dart';

import '../providers/package_provider.dart';
import '../screens/home_screen.dart';

// TODO: aktifkan import setelah screen dibuat.
// import '../screens/add_event_screen.dart';
// import '../screens/package_detail_screen.dart';
// import '../screens/package_timeline_screen.dart';
import '../screens/update_status_screen.dart';

class AppRouter {
  const AppRouter({required this.packageProvider});

  static const home = '/';

  static String packageDetail(String id) =>
      '/packages/${Uri.encodeComponent(id)}';
  static String packageTimeline(String id) => '${packageDetail(id)}/events';
  static String addEvent(String id) => '${packageTimeline(id)}/new';
  static String updateStatus(String id) => '${packageDetail(id)}/status';

  final PackageProvider packageProvider;

  Route<void>? onGenerateRoute(RouteSettings settings) {
    final segments = Uri.parse(settings.name ?? '').pathSegments;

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
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }
}
