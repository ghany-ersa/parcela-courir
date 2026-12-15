import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../models/package.dart';
import '../providers/event_provider.dart';
import 'widgets/event_suggestion_chips.dart';
import 'widgets/maps/location_picker.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({
    super.key,
    required this.package,
    required this.provider,
  });

  final Package package;
  final EventProvider provider;

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _eventTextController = TextEditingController();
  final _locationController = TextEditingController();
  final _eventTextFocus = FocusNode();
  LatLng? _point;
  bool _pointIsCurrentLocation = false;

  @override
  void initState() {
    super.initState();
    // After the first frame: the provider must not notify during build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _locateOnOpen());
  }

  /// Starts the map at the courier's current position. Fails quietly: the
  /// courier can still tap the map or press "Gunakan lokasi saya".
  Future<void> _locateOnOpen() async {
    try {
      final point = await widget.provider.locate();
      if (!mounted || _point != null) return; // Keep a point already marked.
      setState(() {
        _point = point;
        _pointIsCurrentLocation = true;
      });
    } catch (error) {
      debugPrint('Current location not available: $error');
    }
  }

  @override
  void dispose() {
    _eventTextController.dispose();
    _eventTextFocus.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (widget.provider.isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    try {
      await widget.provider.addEvent(
        widget.package,
        note: _eventTextController.text,
        location: _locationController.text,
        position: _point,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan timeline: $error')),
      );
    }
  }

  /// Fills the event text from a suggestion. A started text keeps the cursor
  /// at its end so the courier can finish it.
  void _useSuggestion(String text, bool needsMore) {
    _eventTextController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    if (needsMore) _eventTextFocus.requestFocus();
  }

  Future<void> _useMyLocation() async {
    try {
      final point = await widget.provider.locate();
      if (!mounted) return;
      setState(() {
        _point = point;
        _pointIsCurrentLocation = true;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) => _buildForm(widget.provider.isSaving),
    );
  }

  Widget _buildForm(bool isSaving) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Timeline')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Status package',
                border: OutlineInputBorder(),
              ),
              child: Text(widget.package.status.label),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _eventTextController,
              focusNode: _eventTextFocus,
              enabled: !isSaving,
              decoration: InputDecoration(
                labelText: 'Teks event',
                hintText:
                    'Contoh: ${widget.package.status.eventSuggestions.first}',
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              minLines: 3,
              maxLines: 5,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Teks event wajib diisi.';
                }
                return null;
              },
            ),
            EventSuggestionChips(
              status: widget.package.status,
              enabled: !isSaving,
              onSelected: _useSuggestion,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Lokasi (opsional)',
                hintText: 'Contoh: Gudang Jakarta Selatan',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            LocationPicker(
              value: _point,
              enabled: !isSaving,
              isLocating: widget.provider.isLocating,
              isCurrentLocation: _pointIsCurrentLocation,
              onChanged: (point) => setState(() {
                _point = point;
                _pointIsCurrentLocation = false;
              }),
              onUseMyLocation: _useMyLocation,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: isSaving ? null : _save,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                isSaving ? 'Menyimpan...' : 'Simpan timeline',
              ),
            ),
          ],
        ),
      ),
    );
  }
}