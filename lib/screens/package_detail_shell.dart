import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/package_detail_provider.dart';
import '../providers/package_provider.dart';
import '../router/app_router.dart';
import '../services/package_service.dart';
import 'package_detail_screen.dart';
import 'widgets/state_views.dart';

/// The /packages/:id route. Loads the package with GET /packages/:id, shows the
/// loading, error and not-found states, and adds the Timeline and status
/// buttons below [PackageDetailScreen].
class PackageDetailShell extends StatelessWidget {
  const PackageDetailShell({super.key, required this.packageId});

  final String packageId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PackageDetailProvider(
        service: context.read<PackageService>(),
        packageId: packageId,
        fallback: context.read<PackageProvider>().packageById,
      )..load(),
      child: const _PackageDetailView(),
    );
  }
}

class _PackageDetailView extends StatelessWidget {
  const _PackageDetailView();

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<PackageDetailProvider>();
    final package = detail.package;

    if (package == null) {
      final Widget body;
      if (detail.isLoading) {
        body = const LoadingView(label: 'Memuat detail paket…');
      } else if (detail.notFound) {
        body = MessageView(
          icon: Icons.search_off,
          title: 'Paket tidak ditemukan',
          message: 'Tidak ada paket dengan ID "${detail.packageId}".',
          actionLabel: 'Ke daftar paket',
          onAction: () => context.go(AppRouter.home),
        );
      } else {
        body = MessageView.error(
          message: detail.error ?? 'Detail paket belum bisa dimuat.',
          onAction: detail.load,
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Detail paket')),
        body: body,
      );
    }

    return Scaffold(
      body: Column(
        children: [
          if (detail.isShowingCache)
            OfflineBanner(
              message: 'Offline. Menampilkan data dari daftar tersimpan.',
              onRetry: detail.isLoading ? null : detail.load,
            ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: detail.isShowingCache,
              child: PackageDetailScreen(package: package),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _DetailActions(
        packageId: package.id,
        onReturn: detail.load,
      ),
    );
  }
}

class _DetailActions extends StatelessWidget {
  const _DetailActions({required this.packageId, required this.onReturn});

  final String packageId;
  final Future<void> Function() onReturn;

  @override
  Widget build(BuildContext context) {
    Future<void> open(String location) async {
      await context.push(location);
      await onReturn(); // The status may have changed.
    }

    return Material(
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => open(AppRouter.packageTimeline(packageId)),
                  icon: const Icon(Icons.timeline),
                  label: const Text('Timeline'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => open(AppRouter.updateStatus(packageId)),
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Ubah status'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
