
import 'package:flutter/material.dart';

import '../models/package.dart';
import '../models/package_status.dart';
import 'package_detail_screen.dart' show PackageDetailScreen;

// Application colors.
const _navy = Color(0xFF142F3B);
const _primary = Color(0xFF087E65);
const _background = Color(0xFFF5F8F7);
const _muted = Color(0xFF65777D);
const _border = Color(0xFFDFE7E3);

// Temporary entry point for UI testing.
void main() {
  final now = DateTime.now();

  final packages = <Package>[
    Package(
      id: 'pkg-001',
      trackingNo: 'PCL-24001',
      recipientName: 'Aditya Pratama',
      address: 'Jl. Soekarno Hatta, Malang',
      courierId: 'courier-001',
      status: PackageStatus.outForDelivery,
      estimatedDelivery: now.add(
        const Duration(hours: 3),
      ),
    ),
    Package(
      id: 'pkg-002',
      trackingNo: 'PCL-24002',
      recipientName: 'Nabila Putri',
      address: 'Jl. Veteran, Malang',
      courierId: 'courier-001',
      status: PackageStatus.pickedUp,
      estimatedDelivery: now.add(
        const Duration(hours: 5),
      ),
    ),
    Package(
      id: 'pkg-003',
      trackingNo: 'PCL-24003',
      recipientName: 'Rizky Saputra',
      address: 'Jl. Ijen, Malang',
      courierId: 'courier-001',
      status: PackageStatus.delivered,
      estimatedDelivery: now,
    ),
    Package(
      id: 'pkg-004',
      trackingNo: 'PCL-24004',
      recipientName: 'Dewi Maharani',
      address: 'Jl. Bandung, Malang',
      courierId: 'courier-001',
      status: PackageStatus.created,
      estimatedDelivery: now.add(
        const Duration(days: 1),
      ),
    ),
    Package(
      id: 'pkg-005',
      trackingNo: 'PCL-24005',
      recipientName: 'Fajar Ramadhan',
      address: 'Jl. Sigura-gura, Malang',
      courierId: 'courier-001',
      status: PackageStatus.failed,
      estimatedDelivery: now.subtract(
        const Duration(hours: 2),
      ),
    ),
  ];

  runApp(
    MaterialApp(
      title: 'Parcela Courir',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _primary,
        scaffoldBackgroundColor: _background,
      ),
      home: PackageListScreen(
        packages: packages,
        isDemo: true,
      ),
    ),
  );
}

// Status presentation.
String _statusLabel(PackageStatus status) {
  return switch (status) {
    PackageStatus.created => 'Created',
    PackageStatus.pickedUp => 'Picked up',
    PackageStatus.outForDelivery => 'Out for delivery',
    PackageStatus.delivered => 'Delivered',
    PackageStatus.failed => 'Failed',
  };
}

Color _statusColor(PackageStatus status) {
  return switch (status) {
    PackageStatus.created => const Color(0xFF64748B),
    PackageStatus.pickedUp => const Color(0xFF2563EB),
    PackageStatus.outForDelivery => const Color(0xFFB45309),
    PackageStatus.delivered => _primary,
    PackageStatus.failed => const Color(0xFFDC2626),
  };
}

IconData _statusIcon(PackageStatus status) {
  return switch (status) {
    PackageStatus.created => Icons.inventory_2_outlined,
    PackageStatus.pickedUp => Icons.shopping_bag_outlined,
    PackageStatus.outForDelivery => Icons.local_shipping_outlined,
    PackageStatus.delivered => Icons.check_circle_outline,
    PackageStatus.failed => Icons.error_outline,
  };
}

String _formatDate(DateTime? date) {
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
      '${local.year} • $hour:$minute';
}

// Main package list screen.
class PackageListScreen extends StatefulWidget {
  const PackageListScreen({
    super.key,
    required this.packages,
    this.isDemo = false,
  });

  final List<Package> packages;
  final bool isDemo;

  @override
  State<PackageListScreen> createState() =>
      _PackageListScreenState();
}

class _PackageListScreenState
    extends State<PackageListScreen> {
  final _searchController = TextEditingController();

  String _search = '';
  PackageStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _total => widget.packages.length;

  int _countStatus(PackageStatus status) {
    return widget.packages
        .where((package) => package.status == status)
        .length;
  }

  int get _delivered =>
      _countStatus(PackageStatus.delivered);

  int get _onDelivery =>
      _countStatus(PackageStatus.outForDelivery);

  double get _completion =>
      _total == 0 ? 0.0 : _delivered / _total;

  // Search and status filtering.
  List<Package> get _filteredPackages {
    final query = _search.trim().toLowerCase();

    return widget.packages.where((package) {
      final matchesSearch =
          package.trackingNo.toLowerCase().contains(query) ||
          package.recipientName.toLowerCase().contains(query) ||
          package.address.toLowerCase().contains(query);

      final matchesStatus =
          _selectedStatus == null ||
          package.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  // Open the existing package detail screen.
  void _openPackage(Package package) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PackageDetailScreen(
          package: package,
        ),
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _search = '';
      _selectedStatus = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final packages = _filteredPackages;

    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 960,
            ),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    20, 16, 20, 16,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        _buildWelcome(),

                        const SizedBox(height: 24),

                        _buildOverview(),

                        const SizedBox(height: 24),

                        _buildSearch(),

                        const SizedBox(height: 16),

                        _buildFilters(),

                        const SizedBox(height: 24),

                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Assigned packages',
                                style: TextStyle(
                                  color: _navy,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              '${packages.length} packages',
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Showing ${packages.length} '
                          'of $_total packages',
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (packages.isEmpty)
                  SliverToBoxAdapter(
                    child: _buildEmptyState(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: 14,
                          ),
                          child: _buildPackageCard(
                            packages[index],
                          ),
                        ),
                        childCount: packages.length,
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(
                      child: Text(
                        'PARCELA • COURIER WORKSPACE',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Application header.
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: _background,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: _navy,
      toolbarHeight: 76,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _primary,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              color: Colors.white,
              size: 23,
            ),
          ),

          const SizedBox(width: 11),

          const Text(
            'parcela.',
            style: TextStyle(
              color: _navy,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.2,
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 20),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: _primary.withAlpha(18),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'COURIER',
            style: TextStyle(
              color: _primary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  // Welcome section.
  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DELIVERY WORKSPACE',
          style: TextStyle(
            color: _primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'My packages',
          style: TextStyle(
            color: _navy,
            fontSize: 34,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.2,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Manage your deliveries in one place.',
          style: TextStyle(
            color: _muted,
            fontSize: 14,
          ),
        ),

        if (widget.isDemo) ...[
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: _primary.withAlpha(15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'DEMO MODE • Sample data',
              style: TextStyle(
                color: _primary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }

  // Delivery statistics.
  Widget _buildOverview() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            _navy,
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
            right: -50,
            top: -70,
            child: Container(
              width: 230,
              height: 230,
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
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Delivery overview',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.insights,
                      color: Colors.white70,
                      size: 26,
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildMetric(
                        'Total packages',
                        _total,
                      ),
                    ),
                    Expanded(
                      child: _buildMetric(
                        'On delivery',
                        _onDelivery,
                      ),
                    ),
                    Expanded(
                      child: _buildMetric(
                        'Delivered',
                        _delivered,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                const Divider(color: Colors.white24),

                const SizedBox(height: 16),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Delivery completion',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      '${(_completion * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: _completion,
                    minHeight: 7,
                    backgroundColor: Colors.white24,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(
                      Color(0xFF77D9AF),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '$_delivered of $_total packages delivered',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, int value) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // Package search field.
  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() => _search = value);
      },
      decoration: InputDecoration(
        hintText: 'Search tracking number or recipient...',
        hintStyle: const TextStyle(
          color: _muted,
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: _muted,
        ),
        suffixIcon: _search.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _search = '';
                  });
                },
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: _border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: _border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: _primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // Status filter chips.
  Widget _buildFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildFilterChip('All', null),

        ...PackageStatus.values.map(
          (status) => _buildFilterChip(
            _statusLabel(status),
            status,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(
    String label,
    PackageStatus? status,
  ) {
    final selected = _selectedStatus == status;

    final count = status == null
        ? _total
        : _countStatus(status);

    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: selected,
      showCheckmark: false,
      selectedColor: _primary,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? _primary : _border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      labelStyle: TextStyle(
        color: selected ? Colors.white : _muted,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) {
        setState(() {
          _selectedStatus = status;
        });
      },
    );
  }

  // Individual package card.
  Widget _buildPackageCard(Package package) {
    final color = _statusColor(package.status);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openPackage(package),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: color.withAlpha(18),
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                    child: Icon(
                      _statusIcon(package.status),
                      color: color,
                      size: 27,
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TRACKING NUMBER',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          package.trackingNo,
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          package.recipientName,
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: _muted,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                package.address,
                                maxLines: 2,
                                overflow:
                                    TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right,
                    color: _muted,
                    size: 22,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              const Divider(color: _border),

              const SizedBox(height: 10),

              Wrap(
                spacing: 18,
                runSpacing: 12,
                crossAxisAlignment:
                    WrapCrossAlignment.center,
                children: [
                  _buildStatusBadge(package.status),

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule_outlined,
                        size: 15,
                        color: _muted,
                      ),

                      const SizedBox(width: 6),

                      Text(
                        'ETA: ${_formatDate(
                          package.estimatedDelivery,
                        )}',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Colored status badge.
  Widget _buildStatusBadge(PackageStatus status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _statusIcon(status),
            color: color,
            size: 15,
          ),

          const SizedBox(width: 6),

          Text(
            _statusLabel(status),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // Empty result.
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _primary.withAlpha(15),
            ),
            child: const Icon(
              Icons.search_off,
              color: _primary,
              size: 44,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'No packages found',
            style: TextStyle(
              color: _navy,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Try another search or select a different status.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _muted,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 22),

          OutlinedButton.icon(
            onPressed: _clearFilters,
            icon: const Icon(Icons.refresh),
            label: const Text('Clear filters'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _primary,
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 15,
              ),
              side: const BorderSide(color: _border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
