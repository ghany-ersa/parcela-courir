import 'package:flutter/material.dart';

import '../models/event.dart';
import '../models/package_status.dart';
import '../services/event_service.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({
    super.key,
    required this.packageId,
    required this.eventService,
  });

  final String packageId;
  final EventService eventService;

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  PackageStatus _status = PackageStatus.created;
  bool _isSaving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveEvent() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final now = DateTime.now().toUtc();
    final note = _noteController.text.trim();

    final event = Event(
      id: 'evt-${now.microsecondsSinceEpoch}',
      packageId: widget.packageId,
      status: _status,
      note: note.isEmpty ? null : note,
      timestamp: now,
    );

    try {
      final savedEvent = await widget.eventService.addEvent(event);

      if (!mounted) return;
      Navigator.of(context).pop(savedEvent);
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
            DropdownButtonFormField<PackageStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status package',
                border: OutlineInputBorder(),
              ),
              items: PackageStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status.value),
                );
              }).toList(),
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _status = value);
                      }
                    },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              enabled: !_isSaving,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Tuliskan informasi pengiriman',
                border: OutlineInputBorder(),
              ),
              minLines: 3,
              maxLines: 5,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (_status == PackageStatus.failed &&
                    (value == null || value.trim().isEmpty)) {
                  return 'Catatan wajib diisi jika pengiriman gagal.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveEvent,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_isSaving ? 'Menyimpan...' : 'Simpan timeline'),
            ),
          ],
        ),
      ),
    );
  }
}