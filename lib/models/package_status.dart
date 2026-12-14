/// Status shared by packages and their events.
enum PackageStatus {
  created('created'),
  pickedUp('picked_up'),
  outForDelivery('out_for_delivery'),
  delivered('delivered'),
  failed('failed');

  const PackageStatus(this.value);

  // TODO(status-rules): add `List<PackageStatus> get nextStatuses` and use it
  // in the status form, PackageProvider.updateStatus and the placeholder API.
  // Agreed transitions (see "To do" in README.md):
  //   created          -> picked_up
  //   picked_up        -> out_for_delivery
  //   out_for_delivery -> delivered or failed
  //   delivered, failed: final, no further change

  /// The string used in JSON.
  final String value;
  String get label => switch (this) {
  PackageStatus.created => 'Terdaftar',
  PackageStatus.pickedUp => 'Dijemput',
  PackageStatus.outForDelivery => 'Dalam pengantaran',
  PackageStatus.delivered => 'Terkirim',
  PackageStatus.failed => 'Gagal dikirim',
};

  static PackageStatus fromValue(String value) => values.firstWhere(
    (status) => status.value == value,
    orElse: () => throw FormatException('Unknown package status: $value'),
  );
}
