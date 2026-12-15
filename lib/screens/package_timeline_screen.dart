import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/event.dart';
import '../models/package_status.dart';
import '../router/app_router.dart';
import '../services/event_service.dart';
import 'widgets/maps/timeline_map.dart';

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

class _PackageTimelineScreenState
    extends State<PackageTimelineScreen> {
  List<Event> _events = [];
  bool _isLoading = true;
  String? _error;
  String? _selectedEventId;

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
    final result = await context.push<bool>(
      AppRouter.addEvent(widget.packageId),
    );

    if (result == true) await _loadEvents();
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
      return const Center(
        child: Text('Belum ada riwayat package.'),
      );
    }

    final list = RefreshIndicator(
      onRefresh: _loadEvents,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: _events.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final event = _events[index];
          final localTime = event.timestamp.toLocal();
          final date = MaterialLocalizations.of(context)
              .formatMediumDate(localTime);
          final time =
              TimeOfDay.fromDateTime(localTime).format(context);
          final eventText = event.note?.trim();
          final hasLocation =
              event.location?.trim().isNotEmpty == true;

          return Card(
            color: event.id == _selectedEventId
                ? Theme.of(context).colorScheme.secondaryContainer
                : null,
            child: ListTile(
              onTap: event.hasPosition
                  ? () => setState(() => _selectedEventId = event.id)
                  : null,
              trailing: event.hasPosition
                  ? const Icon(Icons.place_outlined, semanticLabel: 'Ada di peta')
                  : null,
              leading: Icon(_statusIcon(event.status)),
              title: Text(
                eventText?.isNotEmpty == true
                    ? eventText!
                    : _statusLabel(event.status),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasLocation) Text(event.location!.trim()),
                  const SizedBox(height: 4),
                  Text('$date · $time'),
                ],
              ),
              isThreeLine: hasLocation,
            ),
          );
        },
      ),
    );

    if (!_events.any((event) => event.hasPosition)) return list;
    return Column(
      children: [
        TimelineMap(
          events: _events,
          selectedId: _selectedEventId,
          onSelect: (event) => setState(() => _selectedEventId = event.id),
        ),
        Expanded(child: list),
      ],
    );
  }
}

String _statusLabel(PackageStatus status) => switch (status) {
      PackageStatus.created => 'Package dibuat',
      PackageStatus.pickedUp => 'Package diambil kurir',
      PackageStatus.outForDelivery => 'Dalam pengantaran',
      PackageStatus.delivered => 'Package diterima',
      PackageStatus.failed => 'Pengantaran gagal',
    };

IconData _statusIcon(PackageStatus status) => switch (status) {
      PackageStatus.created => Icons.inventory_2_outlined,
      PackageStatus.pickedUp => Icons.shopping_bag_outlined,
      PackageStatus.outForDelivery =>
        Icons.local_shipping_outlined,
      PackageStatus.delivered => Icons.check_circle_outline,
      PackageStatus.failed => Icons.error_outline,
    };