import 'package:flutter/material.dart';

import '../models/event.dart';
import '../models/package.dart';
import '../models/package_status.dart';
import 'add_event_screen.dart';

// Temporary entry point for testing both timeline screens.
void main() {
  final now = DateTime.now().toUtc();

  final package = Package(
    id: 'pkg-001',
    trackingNo: 'PCL-24001',
    recipientName: 'Aditya Pratama',
    address: 'Jl. Soekarno Hatta, Malang',
    courierId: 'courier-001',
    status: PackageStatus.outForDelivery,
    estimatedDelivery: now.add(
      const Duration(hours: 3),
    ),
  );

  final demoEvents = <Event>[
    Event(
      id: 'evt-001',
      packageId: package.id,
      status: PackageStatus.created,
      note: 'Shipment registered in the system.',
      timestamp: now.subtract(
        const Duration(hours: 8),
      ),
    ),
    Event(
      id: 'evt-002',
      packageId: package.id,
      status: PackageStatus.pickedUp,
      note: 'Package collected by the assigned courier.',
      timestamp: now.subtract(
        const Duration(hours: 4),
      ),
    ),
    Event(
      id: 'evt-003',
      packageId: package.id,
      status: PackageStatus.outForDelivery,
      note: 'Package is on the way to the recipient.',
      timestamp: now.subtract(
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
        colorSchemeSeed: timelinePrimary,
        scaffoldBackgroundColor: timelineBackground,
      ),
      home: PackageTimelineScreen(
        package: package,
        isDemo: true,
        loadEvents: (packageId) async {
          return demoEvents
              .where(
                (event) => event.packageId == packageId,
              )
              .toList();
        },
        onSaveEvent: (event) async {
          // Demo only: replace with EventService
          // during backend integration.
          demoEvents.add(event);

          return event;
        },
      ),
    ),
  );
}

class PackageTimelineScreen extends StatefulWidget {
  const PackageTimelineScreen({
    super.key,
    required this.package,
    required this.loadEvents,
    required this.onSaveEvent,
    this.isDemo = false,
  });

  final Package package;

  final Future<List<Event>> Function(String packageId)
      loadEvents;

  final Future<Event> Function(Event event) onSaveEvent;

  final bool isDemo;

  @override
  State<PackageTimelineScreen> createState() =>
      _PackageTimelineScreenState();
}

class _PackageTimelineScreenState
    extends State<PackageTimelineScreen> {
  late Future<List<Event>> _eventsFuture;

  @override
  void initState() {
    super.initState();

    _eventsFuture = _loadHistory();
  }

  Future<List<Event>> _loadHistory() async {
    final events = await widget.loadEvents(
      widget.package.id,
    );

    final history = events
        .where(
          (event) =>
              event.packageId == widget.package.id,
        )
        .toList();

    // Latest events first.
    history.sort(
      (a, b) => b.timestamp.compareTo(a.timestamp),
    );

    return history;
  }

  Future<void> _refresh() async {
    final future = _loadHistory();

    setState(() {
      _eventsFuture = future;
    });

    try {
      await future;
    } catch (error) {
      debugPrint('Load timeline: $error');
    }
  }

  Future<void> _openCreateTimeline() async {
    final result = await Navigator.of(context).push<Event>(
      MaterialPageRoute<Event>(
        builder: (_) => AddEventScreen(
          package: widget.package,
          onSave: widget.onSaveEvent,
        ),
      ),
    );

    if (!mounted || result == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Timeline event created successfully.',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: timelinePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );

    // Refresh history after a new event is saved.
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: timelineBackground,
      appBar: AppBar(
        backgroundColor: timelineBackground,
        foregroundColor: timelineNavy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'Tracking Timeline',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh timeline',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
            ),
            child: RefreshIndicator(
              color: timelinePrimary,
              onRefresh: _refresh,
              child: ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  TimelinePackageHeader(
                    package: widget.package,
                  ),

                  if (widget.isDemo) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'DEMO MODE • Sample data',
                      style: TextStyle(
                        color: timelinePrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),

                  FutureBuilder<List<Event>>(
                    future: _eventsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(48),
                          child: Center(
                            child:
                                CircularProgressIndicator(
                              color: timelinePrimary,
                            ),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return _buildErrorState();
                      }

                      final events =
                          snapshot.data ?? <Event>[];

                      return Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          _buildSummary(events),

                          const SizedBox(height: 28),

                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Delivery history',
                                  style: TextStyle(
                                    color: timelineNavy,
                                    fontSize: 21,
                                    fontWeight:
                                        FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                '${events.length} events',
                                style: const TextStyle(
                                  color: timelineMuted,
                                  fontSize: 12,
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Track every recorded '
                            'delivery activity.',
                            style: TextStyle(
                              color: timelineMuted,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 24),

                          if (events.isEmpty)
                            _buildEmptyState()
                          else
                            ...List.generate(
                              events.length,
                              (index) => _buildTimelineItem(
                                events[index],
                                isLatest: index == 0,
                                isLast:
                                    index ==
                                    events.length - 1,
                              ),
                            ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 26),

                  const Center(
                    child: Text(
                      'PARCELA • COURIER WORKSPACE',
                      style: TextStyle(
                        color: timelineMuted,
                        fontSize: 10,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),

      // Fixed bottom action.
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            20, 12, 20, 16,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color: timelineBorder,
              ),
            ),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 610,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _openCreateTimeline,
                  style: FilledButton.styleFrom(
                    backgroundColor: timelinePrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(
                    Icons.add_circle_outline,
                  ),
                  label: const Text(
                    'Create timeline event',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(List<Event> events) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: timelineBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMetric(
              icon: Icons.history,
              title: 'Total events',
              value: events.length.toString(),
            ),
          ),
          Container(
            height: 65,
            width: 1,
            color: timelineBorder,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: _buildMetric(
              icon: Icons.update,
              title: 'Latest activity',
              value: events.isEmpty
                  ? 'No activity'
                  : timelineStatusLabel(
                      events.first.status,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: timelinePrimary,
          size: 23,
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            color: timelineMuted,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: timelineNavy,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineItem(
    Event event, {
    required bool isLatest,
    required bool isLast,
  }) {
    final color = timelineStatusColor(event.status);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 43,
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isLatest
                        ? color
                        : color.withAlpha(22),
                    border: Border.all(
                      color: color,
                      width: 1.2,
                    ),
                  ),
                  child: Icon(
                    timelineStatusIcon(event.status),
                    color:
                        isLatest ? Colors.white : color,
                    size: 20,
                  ),
                ),

                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: timelineBorder,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                bottom: 18,
              ),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(18),
                  border: Border.all(
                    color: isLatest
                        ? color.withAlpha(90)
                        : timelineBorder,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x06000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    if (isLatest) ...[
                      const Text(
                        'LATEST ACTIVITY',
                        style: TextStyle(
                          color: timelinePrimary,
                          fontSize: 10,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    Text(
                      timelineStatusLabel(event.status),
                      style: TextStyle(
                        color: color,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_outlined,
                          size: 15,
                          color: timelineMuted,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            timelineFormatDate(
                              event.timestamp,
                            ),
                            style: const TextStyle(
                              color: timelineMuted,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: timelineBackground,
                        borderRadius:
                            BorderRadius.circular(11),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DELIVERY NOTE',
                            style: TextStyle(
                              color: timelineMuted,
                              fontSize: 9,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            event.note?.trim()
                                        .isNotEmpty ==
                                    true
                                ? event.note!
                                : 'No additional notes.',
                            style: const TextStyle(
                              color: timelineNavy,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Event ID: ${event.id}',
                      style: const TextStyle(
                        color: timelineMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: timelineBorder),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 46,
            color: timelinePrimary,
          ),
          SizedBox(height: 16),
          Text(
            'No tracking history',
            style: TextStyle(
              color: timelineNavy,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Create a timeline event to start '
            'recording delivery activities.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: timelineMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: timelineBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 42,
            color: timelineMuted,
          ),
          const SizedBox(height: 16),
          const Text(
            'Unable to load timeline',
            style: TextStyle(
              color: timelineNavy,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Please check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: timelineMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}