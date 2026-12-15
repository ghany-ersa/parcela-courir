import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/package_provider.dart';
import '../screens/add_event_screen.dart';
import '../screens/home_shell.dart';
import '../screens/not_found_screen.dart';
import '../screens/package_detail_shell.dart';
import '../screens/package_timeline_screen.dart';
import '../screens/update_status_screen.dart';
import '../services/event_service.dart';

abstract final class AppRouter {
  static const home = '/';

  static String packageDetail(String id) =>
      '/packages/${Uri.encodeComponent(id)}';

  static String packageTimeline(String id) =>
      '${packageDetail(id)}/events';

  static String addEvent(String id) =>
      '${packageTimeline(id)}/new';

  static String updateStatus(String id) =>
      '${packageDetail(id)}/status';

  static GoRouter create({String initialLocation = home}) {
    return GoRouter(
      initialLocation: initialLocation,
      errorBuilder: (context, state) =>
          NotFoundScreen(location: state.uri.toString()),
      routes: [
        GoRoute(
          path: home,
          builder: (context, state) => const HomeShell(),
          routes: [
            GoRoute(
              path: 'packages/:id',
              builder: (context, state) =>
                  PackageDetailShell(
                    packageId: state.pathParameters['id']!,
                  ),
              routes: [
                GoRoute(
                  path: 'events',
                  builder: (context, state) =>
                      PackageTimelineScreen(
                        packageId: state.pathParameters['id']!,
                        eventService: context.read<EventService>(),
                      ),
                  routes: [
                    GoRoute(
                      path: 'new',
                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        final package =
                            context.read<PackageProvider>().packageById(id);

                        if (package == null) {
                          return NotFoundScreen(
                            location: state.uri.toString(),
                          );
                        }

                        return AddEventScreen(
                          package: package,
                          eventService: context.read<EventService>(),
                        );
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: 'status',
                  builder: (context, state) =>
                      UpdateStatusScreen(
                        packageId: state.pathParameters['id']!,
                        provider: context.read<PackageProvider>(),
                      ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}