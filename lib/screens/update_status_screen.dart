import 'package:material_ui/material_ui.dart';

import '../models/package_status.dart';
import '../providers/package_provider.dart';

class UpdateStatusScreen extends StatefulWidget {
  const UpdateStatusScreen({
    super.key,
    required this.packageId,
    required this.provider,
  });

  final String packageId;
  final PackageProvider provider;

  @override
  State<UpdateStatusScreen> createState() => _UpdateStatusScreenState();
}

class _UpdateStatusScreenState extends State<UpdateStatusScreen> {
  PackageStatus? _selected;
  String? _error;

  Future<void> _save() async {
    final status = _selected;
    final provider = widget.provider;

    if (status == null || provider.isSaving || provider.isLoading) return;

    setState(() => _error = null);

    try {
      final saved = await provider.updateStatus(widget.packageId, status);
      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Status ${saved.trackingNo}: ${saved.status.label}.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Perubahan belum terkonfirmasi. Coba simpan lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final theme = Theme.of(context);
    const green = Color(0xFF133E35);

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final package = provider.packageById(widget.packageId);
        final busy = provider.isLoading || provider.isSaving;

        return PopScope(
          canPop: !provider.isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Ubah status paket'),
              backgroundColor: green,
              foregroundColor: Colors.white,
            ),
            body: SafeArea(
              child: package == null
                  ? Center(
                      child: provider.isLoading
                          ? const CircularProgressIndicator()
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  provider.error == null
                                      ? 'Paket tidak ditemukan.'
                                      : 'Daftar paket belum bisa dimuat.',
                                ),
                                TextButton(
                                  onPressed: provider.load,
                                  child: const Text('Muat ulang'),
                                ),
                              ],
                            ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text('Nomor resi', style: theme.textTheme.labelLarge),
                        Text(
                          package.trackingNo,
                          style: theme.textTheme.headlineSmall,
                        ),
                        Text(package.recipientName),
                        const Divider(height: 32),
                        Text(
                          'Status saat ini',
                          style: theme.textTheme.labelLarge,
                        ),
                        Text(
                          package.status.label,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 24),
                        DropdownButtonFormField<PackageStatus>(
                          key: ValueKey(package.status),
                          initialValue: _selected == package.status
                              ? null
                              : _selected,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Status baru',
                            border: OutlineInputBorder(),
                          ),
                          hint: const Text('Pilih status'),
                          items: [
                            for (final status in PackageStatus.values)
                              if (status != package.status)
                                DropdownMenuItem(
                                  value: status,
                                  child: Text(status.label),
                                ),
                          ],
                          onChanged: busy
                              ? null
                              : (value) {
                                  setState(() {
                                    _selected = value;
                                    _error = null;
                                  });
                                },
                        ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                _error!,
                                style: TextStyle(color: theme.colorScheme.error),
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: green),
                          onPressed: busy ||
                                  _selected == null ||
                                  _selected == package.status
                              ? null
                              : _save,
                          child: Text(
                            provider.isSaving ? 'Menyimpan…' : 'Simpan status',
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}