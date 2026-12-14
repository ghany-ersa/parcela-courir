import 'package:flutter/material.dart';

import '../models/event.dart';
import '../models/package.dart';
import '../services/event_service.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({
    super.key,
    required this.package,
    required this.eventService,
  });

  final Package package;
  final EventService eventService;

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _eventTextController = TextEditingController();
  final _locationController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _eventTextController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final now = DateTime.now().toUtc();
    final eventText = _eventTextController.text.trim();
    final location = _locationController.text.trim();

    final event = Event(
      id: 'event-${now.microsecondsSinceEpoch}',
      packageId: widget.package.id,
      status: widget.package.status,
      note: eventText,
      location: location.isEmpty ? null : location,
      timestamp: now,
    );

    try {
      await widget.eventService.addEvent(event);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan timeline: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              child: Text(widget.package.status.value),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _eventTextController,
              enabled: !_isSaving,
              decoration: const InputDecoration(
                labelText: 'Teks event',
                hintText: 'Contoh: Paket diterima di gudang',
                border: OutlineInputBorder(),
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
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              enabled: !_isSaving,
              decoration: const InputDecoration(
                labelText: 'Lokasi (opsional)',
                hintText: 'Contoh: Gudang Jakarta Selatan',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan timeline',
              ),
            ),
          ],
        ),
      ),
    );
  }
}