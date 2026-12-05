/// Status shared by packages and their events.
enum PackageStatus {
  created('created'),
  pickedUp('picked_up'),
  outForDelivery('out_for_delivery'),
  delivered('delivered'),
  failed('failed');

  const PackageStatus(this.value);

  /// The string used in JSON.
  final String value;

  static PackageStatus fromValue(String value) => values.firstWhere(
    (status) => status.value == value,
    orElse: () => throw FormatException('Unknown package status: $value'),
  );
}
