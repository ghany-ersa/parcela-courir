import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/package.dart';
import '../../providers/package_provider.dart';
import '../../router/app_router.dart';
import 'state_views.dart';

/// Builds a page for one package of the selected courier. Shows loading while
/// the list loads (for example after a browser refresh), and not-found when
/// the courier has no package with [packageId].
class PackageGate extends StatelessWidget {
  const PackageGate({
    super.key,
    required this.packageId,
    required this.title,
    required this.builder,
  });

  final String packageId;
  final String title;
  final Widget Function(Package package) builder;

  @override
  Widget build(BuildContext context) {
    final packages = context.watch<PackageProvider>();
    final package = packages.packageById(packageId);
    if (package != null) return builder(package);

    final waiting = packages.isLoading || packages.courierId == null;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: waiting
          ? const LoadingView(label: 'Memuat paket…')
          : MessageView(
              icon: Icons.search_off,
              title: 'Paket tidak ditemukan',
              message: 'Tidak ada paket dengan ID "$packageId".',
              actionLabel: 'Ke daftar paket',
              onAction: () => context.go(AppRouter.home),
            ),
    );
  }
}
