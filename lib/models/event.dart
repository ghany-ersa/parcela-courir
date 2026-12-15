import 'package_status.dart';

class Event {
  const Event({
    required this.id,
    required this.packageId,
    required this.status,
    required this.timestamp,
    this.note,
    this.location,
    this.lat,
    this.long,
  });

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        packageId: json['packageId'] as String,
        status: PackageStatus.fromValue(json['status'] as String),
        note: json['note'] as String?,
        location: json['location'] as String?,
        // JSON numbers may arrive as int or double.
        lat: (json['lat'] as num?)?.toDouble(),
        long: (json['long'] as num?)?.toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  final String id;
  final String packageId;
  final PackageStatus status;
  final String? note;
  final String? location;

  /// Map position of the event, picked on the map or from GPS. Null for
  /// events without a point.
  final double? lat;
  final double? long;
  final DateTime timestamp;

  bool get hasPosition => lat != null && long != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'packageId': packageId,
        'status': status.value,
        'note': note,
        'location': location,
        'lat': lat,
        'long': long,
        'timestamp': timestamp.toIso8601String(),
      };
}