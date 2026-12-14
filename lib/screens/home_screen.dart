import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../providers/package_provider.dart';
import '../router/app_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.provider});

  final PackageProvider provider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
      ),
      body: ListenableBuilder(
        listenable: provider,
        builder: (context, _) {
          if (provider.packages.isEmpty) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return Center(
              child: Text(provider.error ?? 'Tidak ada package'),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.load,
            child: ListView.builder(
              itemCount: provider.packages.length,
              itemBuilder: (context, index) {
                final package = provider.packages[index];

                return ListTile(
                  leading: const Icon(Icons.local_shipping_outlined),
                  title: Text(package.trackingNo),
                  subtitle: Text(
                    '${package.recipientName} · ${package.status.value}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRouter.packageTimeline(package.id),
                    );
                  },
                );
              },
            ),
          return ListView.builder(
  itemCount: provider.packages.length,
  itemBuilder: (context, index) {
    final package = provider.packages[index];

    return ListTile(
      title: Text(package.trackingNo),
      subtitle: Text(package.status.label),
      trailing: TextButton(
        onPressed: () {
          Navigator.pushNamed(
            context,
            AppRouter.updateStatus(package.id),
          );
        },
        child: const Text('Ubah status'),
      ),
    );
  }
}
  },
);
        },
      ),
    );
  }
}
