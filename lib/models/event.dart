import 'package_status.dart';

/// One entry in a package's tracking history.
class Event {
  const Event({
    required this.id,
    required this.packageId,
    required this.status,
    required this.timestamp,
    this.note,
    this.lat,
    this.long,
    this.location,
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
    id: json['id'] as String,
    packageId: json['packageId'] as String,
    status: PackageStatus.fromValue(json['status'] as String),
    note: json['note'] as String?,
    timestamp: DateTime.parse(json['timestamp'] as String),
    // JSON numbers may arrive as int or double.
    lat: (json['lat'] as num?)?.toDouble(),
    long: (json['long'] as num?)?.toDouble(),
    location: json['location'] as String?,
  );

  final String id;
  final String packageId;
  final PackageStatus status;
  final String? note;
  final DateTime timestamp;
  final double? lat;
  final double? long;
  final String? location;

  Map<String, dynamic> toJson() => {
    'id': id,
    'packageId': packageId,
    'status': status.value,
    'note': note,
    'timestamp': timestamp.toIso8601String(),
    'lat': lat,
    'long': long,
    'location': location,
  };
}
