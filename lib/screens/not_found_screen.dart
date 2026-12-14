import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import 'widgets/state_views.dart';

/// The router's error page, for any address the app does not know.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
      body: MessageView(
        icon: Icons.travel_explore,
        title: 'Halaman tidak ditemukan',
        message: 'Alamat "$location" tidak ada di aplikasi ini.',
        actionLabel: 'Ke daftar paket',
        onAction: () => context.go(AppRouter.home),
      ),
    );
  }
}
