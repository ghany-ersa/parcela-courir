import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../models/event.dart';
import 'map_tiles.dart';

/// The route of a package: a pin for every event that has a map position,
/// joined in time order. The selected event is highlighted and centred.
class TimelineMap extends StatefulWidget {
  const TimelineMap({
    super.key,
    required this.events,
    this.selectedId,
    this.onSelect,
    this.height = 220,
  });

  /// Events in time order. Those without a position are skipped.
  final List<Event> events;
  final String? selectedId;
  final ValueChanged<Event>? onSelect;
  final double height;

  @override
  State<TimelineMap> createState() => _TimelineMapState();
}

class _TimelineMapState extends State<TimelineMap> {
  final _controller = MapController();

  List<Event> get _located => [
    for (final event in widget.events)
      if (event.hasPosition) event,
  ];

  static LatLng _point(Event event) => LatLng(event.lat!, event.long!);

  @override
  void didUpdateWidget(TimelineMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedId != oldWidget.selectedId) {
      for (final event in _located) {
        if (event.id == widget.selectedId) {
          _controller.move(_point(event), 16);
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final located = _located;
    if (located.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final points = [for (final event in located) _point(event)];

    // Events at the same spot share one pin, labelled with all their numbers.
    final groups = <LatLng, List<(int, Event)>>{};
    for (final (index, event) in located.indexed) {
      groups.putIfAbsent(_point(event), () => []).add((index + 1, event));
    }
    final lastId = located.last.id;

    return SizedBox(
      height: widget.height,
      child: Semantics(
        label: 'Peta rute paket dengan ${points.length} titik lokasi.',
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: points.last,
            initialZoom: 15,
            initialCameraFit: points.length > 1
                ? CameraFit.coordinates(
                    coordinates: points,
                    padding: const EdgeInsets.all(40),
                    maxZoom: 16,
                  )
                : null,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            MapTiles.layer(),
            if (points.length > 1)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: points,
                    strokeWidth: 4,
                    color: scheme.primary.withAlpha(180),
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                for (final MapEntry(key: point, value: group) in groups.entries)
                  Marker(
                    point: point,
                    width: group.length == 1 ? 32 : 48,
                    height: 32,
                    child: GestureDetector(
                      onTap: widget.onSelect == null
                          ? null
                          : () => widget.onSelect!(group.last.$2),
                      child: _Pin(
                        label: group.length == 1
                            ? '${group.single.$1}'
                            : '${group.first.$1}–${group.last.$1}',
                        highlighted: group.any(
                          (entry) =>
                              entry.$2.id == (widget.selectedId ?? lastId),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            MapTiles.attribution(),
          ],
        ),
      ),
    );
  }
}

/// A numbered badge: the order of the event (or events) on the route.
class _Pin extends StatelessWidget {
  const _Pin({required this.label, required this.highlighted});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = highlighted ? scheme.error : scheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: highlighted ? scheme.onError : scheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
