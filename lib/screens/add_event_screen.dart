import 'package:flutter/material.dart';

import '../models/event.dart';
import '../models/package.dart';
import '../models/package_status.dart';

// Shared timeline colors.
const timelineNavy = Color(0xFF142F3B);
const timelinePrimary = Color(0xFF087E65);
const timelineBackground = Color(0xFFF5F8F7);
const timelineMuted = Color(0xFF65777D);
const timelineBorder = Color(0xFFDFE7E3);

String timelineStatusLabel(PackageStatus status) {
  return switch (status) {
    PackageStatus.created => 'Created',
    PackageStatus.pickedUp => 'Picked up',
    PackageStatus.outForDelivery => 'Out for delivery',
    PackageStatus.delivered => 'Delivered',
    PackageStatus.failed => 'Failed',
  };
}

Color timelineStatusColor(PackageStatus status) {
  return switch (status) {
    PackageStatus.created => const Color(0xFF64748B),
    PackageStatus.pickedUp => const Color(0xFF2563EB),
    PackageStatus.outForDelivery => const Color(0xFFB45309),
    PackageStatus.delivered => timelinePrimary,
    PackageStatus.failed => const Color(0xFFDC2626),
  };
}

IconData timelineStatusIcon(PackageStatus status) {
  return switch (status) {
    PackageStatus.created => Icons.inventory_2_outlined,
    PackageStatus.pickedUp => Icons.shopping_bag_outlined,
    PackageStatus.outForDelivery => Icons.local_shipping_outlined,
    PackageStatus.delivered => Icons.check_circle_outline,
    PackageStatus.failed => Icons.error_outline,
  };
}

String timelineFormatDate(DateTime date) {
  final local = date.toLocal();

  const months = [
    'Jan', 'Feb', 'Mar', 'Apr',
    'May', 'Jun', 'Jul', 'Aug',
    'Sep', 'Oct', 'Nov', 'Dec',
  ];

  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');

  return '${local.day} ${months[local.month - 1]} '
      '${local.year} • $hour:$minute';
}

// Reusable status badge.
class TimelineStatusBadge extends StatelessWidget {
  const TimelineStatusBadge({
    super.key,
    required this.status,
  });

  final PackageStatus status;

  @override
  Widget build(BuildContext context) {
    final color = timelineStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          color.withAlpha(22),
          Colors.white,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            timelineStatusIcon(status),
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            timelineStatusLabel(status),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// Reusable package header.
class TimelinePackageHeader extends StatelessWidget {
  const TimelinePackageHeader({
    super.key,
    required this.package,
  });

  final Package package;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            timelineNavy,
            Color(0xFF24594F),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x25142F3B),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -45,
            top: -60,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x0FFFFFFF),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'TRACKING NUMBER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  package.trackingNo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  package.recipientName,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                TimelineStatusBadge(
                  status: package.status,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({
    super.key,
    required this.package,
    required this.onSave,
  });

  final Package package;

  // Inject the real API function or demo save function.
  final Future<Event> Function(Event event) onSave;

  @override
  State<AddEventScreen> createState() =>
      _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  late PackageStatus _selectedStatus;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _selectedStatus = widget.package.status;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveEvent() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    final note = _noteController.text.trim();
    final now = DateTime.now().toUtc();

    final event = Event(
      id: 'evt-${now.microsecondsSinceEpoch}',
      packageId: widget.package.id,
      status: _selectedStatus,
      note: note.isEmpty ? null : note,
      timestamp: now,
    );

    setState(() => _isSaving = true);

    try {
      final savedEvent = await widget.onSave(event);

      if (!mounted) return;

      Navigator.of(context).pop(savedEvent);
    } catch (error) {
      if (!mounted) return;

      debugPrint('Save timeline event: $error');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Unable to save event. Please try again.',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  InputDecoration _inputDecoration({
    String? hint,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon,
      hintStyle: const TextStyle(
        color: timelineMuted,
        fontSize: 13,
      ),
      filled: true,
      fillColor: timelineBackground,
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: timelineBorder,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: timelineBorder,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: timelinePrimary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: timelineNavy,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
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
          'Create Timeline',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
            ),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TimelinePackageHeader(
                  package: widget.package,
                ),

                const SizedBox(height: 28),

                const Text(
                  'Record an activity',
                  style: TextStyle(
                    color: timelineNavy,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Add a new entry to this package '
                  'tracking history.',
                  style: TextStyle(
                    color: timelineMuted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 22),

                _buildForm(),

                const SizedBox(height: 18),

                _buildTimestampInfo(),

                const SizedBox(height: 16),

                const Text(
                  'Adding a timeline event does not '
                  'automatically update the main package status.',
                  style: TextStyle(
                    color: timelineMuted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed:
                        _isSaving ? null : _saveEvent,
                    style: FilledButton.styleFrom(
                      backgroundColor: timelinePrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _isSaving
                          ? 'Saving event...'
                          : 'Save timeline event',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: timelineMuted,
                      side: const BorderSide(
                        color: timelineBorder,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),

                const SizedBox(height: 28),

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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: timelineBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Event status'),

            const SizedBox(height: 8),

            const Text(
              'Choose the status for this activity.',
              style: TextStyle(
                color: timelineMuted,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<PackageStatus>(
              initialValue: _selectedStatus,
              isExpanded: true,
              decoration: _inputDecoration(),
              items: PackageStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Row(
                    children: [
                      Icon(
                        timelineStatusIcon(status),
                        color: timelineStatusColor(status),
                        size: 19,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          timelineStatusLabel(status),
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value == null) return;

                      setState(() {
                        _selectedStatus = value;
                      });
                    },
              validator: (value) {
                if (value == null) {
                  return 'Please select a status.';
                }

                return null;
              },
            ),

            const SizedBox(height: 24),

            _sectionTitle('Status preview'),

            const SizedBox(height: 10),

            TimelineStatusBadge(
              status: _selectedStatus,
            ),

            const SizedBox(height: 24),

            const Divider(color: timelineBorder),

            const SizedBox(height: 16),

            _sectionTitle('Delivery note'),

            const SizedBox(height: 8),

            const Text(
              'Describe what happened during delivery.',
              style: TextStyle(
                color: timelineMuted,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _noteController,
              enabled: !_isSaving,
              maxLines: 5,
              maxLength: 300,
              textCapitalization:
                  TextCapitalization.sentences,
              decoration: _inputDecoration(
                hint: 'Write a delivery note...',
              ),
              validator: (value) {
                final note = value?.trim() ?? '';

                if (_selectedStatus ==
                        PackageStatus.failed &&
                    note.isEmpty) {
                  return 'Please explain why delivery failed.';
                }

                return null;
              },
            ),

            const Text(
              'A note is required for failed deliveries.',
              style: TextStyle(
                color: timelineMuted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimestampInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: timelinePrimary.withAlpha(15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: timelinePrimary.withAlpha(35),
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.schedule_outlined,
            color: timelinePrimary,
            size: 26,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Event timestamp',
                  style: TextStyle(
                    color: timelinePrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Recorded automatically when saved.',
                  style: TextStyle(
                    color: timelineMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}