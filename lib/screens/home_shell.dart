import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../providers/courier_provider.dart';
import '../providers/package_provider.dart';
import 'package_list_screen.dart';
import 'widgets/state_views.dart';

/// The home route. Adds the courier picker, the loading, error and empty
/// states, and the offline notice around [PackageListScreen].
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final couriers = context.watch<CourierProvider>();
    final packages = context.watch<PackageProvider>();
    final cachedAt = packages.cachedAt;

    return Scaffold(
      body: Column(
        children: [
          if (cachedAt != null)
            OfflineBanner(
              message:
                  'Offline. Menampilkan data tersimpan '
                  '${formatDateTime(cachedAt)}.',
              onRetry: packages.isLoading ? null : packages.load,
            ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: cachedAt != null,
              child: _content(couriers, packages),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _CourierBar(couriers: couriers, packages: packages),
    );
  }

  Widget _content(CourierProvider couriers, PackageProvider packages) {
    if (couriers.selectedId == null) {
      if (couriers.couriers.isEmpty && couriers.isLoading) {
        return const _Framed(LoadingView(label: 'Memuat daftar kurir…'));
      }
      if (couriers.couriers.isEmpty && couriers.error != null) {
        return _Framed(
          MessageView.error(message: couriers.error!, onAction: couriers.load),
        );
      }
      return const _Framed(
        MessageView(
          icon: Icons.person_search_outlined,
          title: 'Pilih kurir',
          message:
              'Pilih kurir di bagian bawah layar untuk melihat paket '
              'yang ditugaskan kepadanya.',
        ),
      );
    }

    if (packages.packages.isEmpty) {
      if (packages.isLoading) {
        return const _Framed(LoadingView(label: 'Memuat paket…'));
      }
      if (packages.error != null) {
        return _Framed(
          MessageView.error(message: packages.error!, onAction: packages.load),
        );
      }
      return _Framed(
        MessageView(
          icon: Icons.inventory_2_outlined,
          title: 'Belum ada paket',
          message: 'Kurir ini belum mendapat paket.',
          actionLabel: 'Muat ulang',
          onAction: packages.load,
        ),
      );
    }

    return PackageListScreen(packages: packages.packages);
  }
}

/// Gives a state view the same app bar the list has.
class _Framed extends StatelessWidget {
  const _Framed(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppConfig.appName)),
      body: child,
    );
  }
}

class _CourierBar extends StatelessWidget {
  const _CourierBar({required this.couriers, required this.packages});

  final CourierProvider couriers;
  final PackageProvider packages;

  @override
  Widget build(BuildContext context) {
    final selectedId = couriers.selectedId;
    final selectedIsListed = couriers.couriers.any((c) => c.id == selectedId);
    final busy = couriers.isLoading || packages.isLoading;

    return Material(
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: [
              const Icon(Icons.badge_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const ValueKey('courier-dropdown'),
                    isExpanded: true,
                    value: selectedIsListed ? selectedId : null,
                    hint: Text(selectedId ?? 'Pilih kurir'),
                    items: [
                      for (final courier in couriers.couriers)
                        DropdownMenuItem(
                          value: courier.id,
                          child: Text(
                            '${courier.name} · ${courier.id}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: couriers.couriers.isEmpty
                        ? null
                        : couriers.select,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: busy
                    ? null
                    : () {
                        couriers.load();
                        packages.load();
                      },
                icon: busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
