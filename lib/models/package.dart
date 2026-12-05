import 'package_status.dart';

class Package {
  const Package({
    required this.id,
    required this.trackingNo,
    required this.recipientName,
    required this.address,
    required this.status,
    this.courierId,
    this.estimatedDelivery,
  });

  factory Package.fromJson(Map<String, dynamic> json) {
    final estimatedDelivery = json['estimatedDelivery'] as String?;
    return Package(
      id: json['id'] as String,
      trackingNo: json['trackingNo'] as String,
      recipientName: json['recipientName'] as String,
      address: json['address'] as String,
      courierId: json['courierId'] as String?,
      status: PackageStatus.fromValue(json['status'] as String),
      estimatedDelivery: estimatedDelivery == null
          ? null
          : DateTime.parse(estimatedDelivery),
    );
  }

  final String id;
  final String trackingNo;
  final String recipientName;
  final String address;

  /// Null until a courier is assigned.
  final String? courierId;
  final PackageStatus status;
  final DateTime? estimatedDelivery;

  Map<String, dynamic> toJson() => {
    'id': id,
    'trackingNo': trackingNo,
    'recipientName': recipientName,
    'address': address,
    'courierId': courierId,
    'status': status.value,
    'estimatedDelivery': estimatedDelivery?.toIso8601String(),
  };
}
