import 'package:flutter/material.dart';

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
      setState(() => _error = 'Gagal mengambil timeline: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openCreateEvent() async {
    final result = await Navigator.pushNamed<bool>(
      context,
      AppRouter.addEvent(widget.packageId),
    );

    if (result == true) {
      await _loadEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timeline Package'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _loadEvents,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateEvent,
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

    return RefreshIndicator(
      onRefresh: _loadEvents,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: _events.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          return _TimelineEventTile(event: _events[index]);
        },
      ),
    );
  }
}

class _TimelineEventTile extends StatelessWidget {
  const _TimelineEventTile({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final localTimestamp = event.timestamp.toLocal();
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(localTimestamp);
    final time = TimeOfDay.fromDateTime(localTimestamp).format(context);

    final hasLocation = event.location?.trim().isNotEmpty == true;
    final eventText = event.note?.trim();

    return Card(
      child: ListTile(
        leading: const Icon(Icons.radio_button_checked),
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
  }
}

String _statusLabel(PackageStatus status) => switch (status) {
      PackageStatus.created => 'Package dibuat',
      PackageStatus.pickedUp => 'Package diambil kurir',
      PackageStatus.outForDelivery => 'Dalam pengantaran',
      PackageStatus.delivered => 'Package diterima',
      PackageStatus.failed => 'Pengantaran gagal',
    };