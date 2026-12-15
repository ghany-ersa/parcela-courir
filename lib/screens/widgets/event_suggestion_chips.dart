import 'package:flutter/material.dart';

import '../../models/package_status.dart';

/// Tappable event texts for [status]. A full text is handed over as is; a text
/// ending in "…" is handed over without it, for the courier to finish.
class EventSuggestionChips extends StatelessWidget {
  const EventSuggestionChips({
    super.key,
    required this.status,
    required this.onSelected,
    this.enabled = true,
  });

  final PackageStatus status;

  /// Receives the text and whether the courier still has to finish it.
  final void Function(String text, bool needsMore) onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final suggestion in status.eventSuggestions)
          ActionChip(
            label: Text(suggestion),
            onPressed: enabled
                ? () {
                    final needsMore = suggestion.endsWith('…');
                    onSelected(
                      needsMore
                          ? '${suggestion.substring(0, suggestion.length - 1).trimRight()} '
                          : suggestion,
                      needsMore,
                    );
                  }
                : null,
          ),
      ],
    );
  }
}
