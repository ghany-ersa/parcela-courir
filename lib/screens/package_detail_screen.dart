
import 'package:flutter/material.dart';

import '../models/package.dart';
import '../models/package_status.dart';

// Temporary entry point for UI preview.
void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF087E65),
      ),
      home: PackageDetailScreen(
        package: Package(
          id: 'pkg-001',
          trackingNo: 'PCL-24001',
          recipientName: 'Aditya Pratama',
          address: 'Jl. Soekarno Hatta, Malang',
          courierId: 'courier-001',
          status: PackageStatus.outForDelivery,
          estimatedDelivery: DateTime(2026, 12, 5, 16),
        ),
      ),
    ),
  );
}

class PackageDetailScreen extends StatelessWidget {
  const PackageDetailScreen({
    super.key,
    required this.package,
  });

  final Package package;

  static const navy = Color(0xFF142F3B);
  static const primary = Color(0xFF087E65);
  static const background = Color(0xFFF5F8F7);
  static const muted = Color(0xFF65777D);
  static const border = Color(0xFFDFE7E3);

  String get statusLabel => switch (package.status) {
        PackageStatus.created => 'Created',
        PackageStatus.pickedUp => 'Picked up',
        PackageStatus.outForDelivery => 'Out for delivery',
        PackageStatus.delivered => 'Delivered',
        PackageStatus.failed => 'Failed',
      };

  Color get statusColor => switch (package.status) {
        PackageStatus.created => const Color(0xFF64748B),
        PackageStatus.pickedUp => const Color(0xFF2563EB),
        PackageStatus.outForDelivery => const Color(0xFFB45309),
        PackageStatus.delivered => primary,
        PackageStatus.failed => const Color(0xFFDC2626),
      };

  IconData get statusIcon => switch (package.status) {
        PackageStatus.created => Icons.inventory_2_outlined,
        PackageStatus.pickedUp => Icons.shopping_bag_outlined,
        PackageStatus.outForDelivery => Icons.local_shipping_outlined,
        PackageStatus.delivered => Icons.check_circle_outline,
        PackageStatus.failed => Icons.error_outline,
      };

  String formatDate(DateTime? date) {
    if (date == null) return 'Not scheduled';

    final local = date.toLocal();

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '${local.day} ${months[local.month - 1]} '
        '${local.year}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'Package Detail',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
            ),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildPackageHeader(),

                const SizedBox(height: 28),

                _sectionTitle('Delivery information'),

                const SizedBox(height: 14),

                _card(
                  Column(
                    children: [
                      _infoRow(
                        icon: Icons.person_outline,
                        title: 'Recipient name',
                        value: package.recipientName,
                      ),
                      const Divider(color: border),
                      _infoRow(
                        icon: Icons.location_on_outlined,
                        title: 'Delivery address',
                        value: package.address,
                      ),
                      const Divider(color: border),
                      _infoRow(
                        icon: Icons.calendar_today_outlined,
                        title: 'Estimated delivery',
                        value: formatDate(
                          package.estimatedDelivery,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                _sectionTitle('Package information'),

                const SizedBox(height: 14),

                _card(
                  Column(
                    children: [
                      _infoRow(
                        icon: Icons.tag,
                        title: 'Package ID',
                        value: package.id,
                      ),
                      const Divider(color: border),
                      _infoRow(
                        icon: Icons.badge_outlined,
                        title: 'Courier ID',
                        value: package.courierId ??
                            'Not assigned',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Center(
                  child: Text(
                    'PARCELA • COURIER WORKSPACE',
                    style: TextStyle(
                      color: muted,
                      fontSize: 10,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPackageHeader() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            navy,
            Color(0xFF24594F),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x25142F3B),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -45,
            top: -60,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x0FFFFFFF),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'TRACKING NUMBER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                SelectableText(
                  package.trackingNo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 18),

                _statusBadge(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          statusColor.withAlpha(22),
          Colors.white,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusIcon,
            color: statusColor,
            size: 17,
          ),
          const SizedBox(width: 7),
          Text(
            statusLabel,
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: navy,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: primary.withAlpha(18),
              borderRadius:
                  BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: primary,
              size: 23,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
