import 'package:flutter/material.dart';

import '../models/package.dart';
import '../providers/event_provider.dart';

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

  @override
  void dispose() {
    _eventTextController.dispose();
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
              enabled: !isSaving,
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
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Lokasi (opsional)',
                hintText: 'Contoh: Gudang Jakarta Selatan',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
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