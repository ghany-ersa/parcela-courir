import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/event.dart';
import '../models/package_status.dart';
import '../router/app_router.dart';
import '../services/event_service.dart';

class PackageTimelineScreen extends StatefulWidget {
  const PackageTimelineScreen({
    super.key,
    required this.packageId,
    required this.eventService,
  });

  final String packageId;
  final EventService eventService;

  @override
  State<PackageTimelineScreen> createState() =>
      _PackageTimelineScreenState();
}

class _PackageTimelineScreenState extends State<PackageTimelineScreen> {
  List<Event> _events = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final events =
          await widget.eventService.fetchEvents(widget.packageId);

      events.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      if (!mounted) return;
      setState(() => _events = events);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Gagal mengambil riwayat: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openCreateForm() async {
    final result = await context.push<Event>(
      AppRouter.addEvent(widget.packageId),
    );

    if (result is Event) {
      await _loadEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Timeline Package'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _loadEvents,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add),
        label: const Text('Tambah timeline'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _events.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _events.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _loadEvents,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_events.isEmpty) {
      return const Center(child: Text('Belum ada riwayat package.'));
    }

    return RefreshIndicator(
      onRefresh: _loadEvents,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: _events.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final event = _events[index];
          final date = MaterialLocalizations.of(context)
              .formatMediumDate(event.timestamp.toLocal());
          final time = TimeOfDay.fromDateTime(
            event.timestamp.toLocal(),
          ).format(context);

          return Card(
            child: ListTile(
              leading: Icon(
                _statusIcon(event.status),
                color: _statusColor(event.status),
              ),
              title: Text(_statusLabel(event.status)),
              subtitle: Text(
                [
                  if (event.note?.trim().isNotEmpty == true)
                    event.note!.trim(),
                  '$date · $time',
                ].join('\n'),
              ),
              isThreeLine: event.note?.trim().isNotEmpty == true,
            ),
          );
        },
      ),
    );
  }

  String _statusLabel(PackageStatus status) => switch (status) {
        PackageStatus.created => 'Created',
        PackageStatus.pickedUp => 'Picked up',
        PackageStatus.outForDelivery => 'Out for delivery',
        PackageStatus.delivered => 'Delivered',
        PackageStatus.failed => 'Failed',
      };

  IconData _statusIcon(PackageStatus status) => switch (status) {
        PackageStatus.created => Icons.inventory_2_outlined,
        PackageStatus.pickedUp => Icons.shopping_bag_outlined,
        PackageStatus.outForDelivery => Icons.local_shipping_outlined,
        PackageStatus.delivered => Icons.check_circle_outline,
        PackageStatus.failed => Icons.error_outline,
      };

  Color _statusColor(PackageStatus status) => switch (status) {
        PackageStatus.created => Colors.blueGrey,
        PackageStatus.pickedUp => Colors.blue,
        PackageStatus.outForDelivery => Colors.orange,
        PackageStatus.delivered => Colors.green,
        PackageStatus.failed => Colors.red,
      };
}