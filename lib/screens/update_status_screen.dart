import 'package:flutter/material.dart';

import '../models/package_status.dart';
import '../providers/package_provider.dart';

const _green = Color(0xFF133E35);

class UpdateStatusScreen extends StatelessWidget {
  const UpdateStatusScreen({
    super.key,
    required this.packageId,
    required this.provider,
  });

  final String packageId;
  final PackageProvider provider;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final package = provider.packageById(packageId);
        final options = package?.status.nextStatuses ?? const <PackageStatus>[];

        return PopScope(
          canPop: !provider.isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Ubah status paket'),
              backgroundColor: _green,
              foregroundColor: Colors.white,
            ),
            body: SafeArea(
              child: Align(
                alignment: package == null
                    ? Alignment.center
                    : Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: package == null
                        ? _missingPackage()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Nomor resi', style: text.labelLarge),
                              Text(
                                package.trackingNo,
                                style: text.headlineSmall,
                              ),
                              Text(package.recipientName),
                              const Divider(height: 32),
                              Text('Status saat ini', style: text.labelLarge),
                              Text(
                                package.status.label,
                                style: text.titleLarge,
                              ),
                              const SizedBox(height: 24),
                              if (options.isEmpty)
                                const Text(
                                  'Status paket ini sudah final dan tidak bisa diubah.',
                                )
                              else
                                _StatusForm(
                                  key: ValueKey((package.id, package.status)),
                                  packageId: package.id,
                                  provider: provider,
                                  options: options,
                                ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _missingPackage() {
    if (provider.isLoading) return const CircularProgressIndicator();
    return Column(
      children: [
        Text(
          provider.error == null
              ? 'Paket tidak ditemukan.'
              : 'Daftar paket belum bisa dimuat.',
        ),
        TextButton(onPressed: provider.load, child: const Text('Muat ulang')),
      ],
    );
  }
}

class _StatusForm extends StatefulWidget {
  const _StatusForm({
    super.key,
    required this.packageId,
    required this.provider,
    required this.options,
  });

  final String packageId;
  final PackageProvider provider;
  final List<PackageStatus> options;

  @override
  State<_StatusForm> createState() => _StatusFormState();
}

class _StatusFormState extends State<_StatusForm> {
  PackageStatus? _selected;
  String _note = '';
  String? _error;

  Future<void> _save() async {
    final status = _selected;
    final provider = widget.provider;
    if (status == null || provider.isSaving || provider.isLoading) return;
    final current = provider.packageById(widget.packageId);
    if (current == null || !current.status.nextStatuses.contains(status)) {
      return;
    }

    final note = _note.trim();
    setState(() => _error = null);
    String message;
    try {
      final saved = await provider.updateStatus(
        widget.packageId,
        status,
        note: note.isEmpty ? null : note,
      );
      message = 'Status ${saved.trackingNo}: ${saved.status.label}.';
    } catch (_) {
      if (!mounted) return;
      if (provider.packageById(widget.packageId)?.status != status) {
        setState(
          () => _error = 'Perubahan belum terkonfirmasi. Coba simpan lagi.',
        );
        return;
      }
      // The status can be saved before the timeline request fails.
      message = 'Status tersimpan. Periksa apakah catatan muncul di Timeline.';
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final busy = provider.isLoading || provider.isSaving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<PackageStatus>(
          initialValue: _selected,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Status baru',
            border: OutlineInputBorder(),
          ),
          hint: const Text('Pilih status'),
          items: [
            for (final status in widget.options)
              DropdownMenuItem(value: status, child: Text(status.label)),
          ],
          onChanged: busy
              ? null
              : (value) => setState(() {
                  _selected = value;
                  _error = null;
                }),
        ),
        const SizedBox(height: 16),
        TextField(
          enabled: !busy,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Catatan (opsional)',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => _note = value,
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _green,
            minimumSize: const Size(0, 48),
          ),
          onPressed: busy || _selected == null ? null : _save,
          child: Text(provider.isSaving ? 'Menyimpan…' : 'Simpan status'),
        ),
      ],
    );
  }
}
