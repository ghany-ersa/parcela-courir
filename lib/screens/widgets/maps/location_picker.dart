import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'map_tiles.dart';

/// A map to mark where an event happened: tap to place the pin, or use the
/// device's location. Shows the coordinates below the map.
///
/// Set [isCurrentLocation] when [value] came from the device, so the caption
/// says so.
class LocationPicker extends StatefulWidget {
  const LocationPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.onUseMyLocation,
    this.isLocating = false,
    this.isCurrentLocation = false,
    this.enabled = true,
  });

  final LatLng? value;
  final ValueChanged<LatLng?> onChanged;
  final VoidCallback? onUseMyLocation;
  final bool isLocating;
  final bool isCurrentLocation;
  final bool enabled;

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final _controller = MapController();

  @override
  void didUpdateWidget(LocationPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value;
    if (value != null && value != oldWidget.value) {
      _controller.move(
        value,
        _controller.camera.zoom < 15 ? 16 : _controller.camera.zoom,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = widget.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Titik di peta (opsional)', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 240,
            child: Semantics(
              label: 'Peta. Ketuk untuk menandai lokasi kejadian.',
              child: FlutterMap(
                mapController: _controller,
                options: MapOptions(
                  initialCenter: value ?? MapTiles.defaultCenter,
                  initialZoom: value == null ? 12 : 16,
                  onTap: widget.enabled
                      ? (_, point) => widget.onChanged(point)
                      : null,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                ),
                children: [
                  MapTiles.layer(),
                  if (value != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: value,
                          width: 40,
                          height: 40,
                          alignment: Alignment.topCenter,
                          child: Icon(
                            Icons.location_on,
                            size: 40,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  MapTiles.attribution(),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(switch ((value, widget.isLocating, widget.isCurrentLocation)) {
          (null, true, _) => 'Mencari lokasi Anda saat ini…',
          (null, false, _) => 'Ketuk peta untuk menandai lokasi kejadian.',
          (final point?, _, true) =>
            'Lokasi Anda saat ini: ${_coordinates(point)}. '
                'Ketuk peta untuk mengubah.',
          (final point?, _, false) => _coordinates(point),
        }, style: theme.textTheme.bodySmall),
        Wrap(
          spacing: 8,
          children: [
            if (widget.onUseMyLocation != null)
              TextButton.icon(
                onPressed: widget.enabled && !widget.isLocating
                    ? widget.onUseMyLocation
                    : null,
                icon: widget.isLocating
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: const Text('Gunakan lokasi saya'),
              ),
            if (value != null)
              TextButton.icon(
                onPressed: widget.enabled ? () => widget.onChanged(null) : null,
                icon: const Icon(Icons.close),
                label: const Text('Hapus titik'),
              ),
          ],
        ),
      ],
    );
  }
}

String _coordinates(LatLng point) =>
    'Lat ${point.latitude.toStringAsFixed(5)}, '
    'Long ${point.longitude.toStringAsFixed(5)}';
