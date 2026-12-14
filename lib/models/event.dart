import 'package_status.dart';

class Event {
  const Event({
    required this.id,
    required this.packageId,
    required this.status,
    required this.timestamp,
    this.note,
    this.location,
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        packageId: json['packageId'] as String,
        status: PackageStatus.fromValue(json['status'] as String),
        note: json['note'] as String?,
        location: json['location'] as String?,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  final String id;
  final String packageId;
  final PackageStatus status;

  /// Teks event disimpan pada field API `note`.
  final String? note;
  final String? location;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'packageId': packageId,
        'status': status.value,
        'note': note,
        'location': location,
        'timestamp': timestamp.toIso8601String(),
      };
}