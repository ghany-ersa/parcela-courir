/// Status shared by packages and their events.
enum PackageStatus {
  created('created'),
  pickedUp('picked_up'),
  outForDelivery('out_for_delivery'),
  delivered('delivered'),
  failed('failed');

  const PackageStatus(this.value);

  /// The statuses this one may change to. A package only moves forward:
  /// created -> picked_up -> out_for_delivery -> delivered or failed.
  List<PackageStatus> get nextStatuses => switch (this) {
    PackageStatus.created => const [PackageStatus.pickedUp],
    PackageStatus.pickedUp => const [PackageStatus.outForDelivery],
    PackageStatus.outForDelivery => const [
      PackageStatus.delivered,
      PackageStatus.failed,
    ],
    PackageStatus.delivered || PackageStatus.failed => const [],
  };

  /// True for delivered and failed, which cannot change any more.
  bool get isFinal => nextStatuses.isEmpty;

  /// Timeline text for a status change made without a note.
  String get defaultEventNote => switch (this) {
    PackageStatus.created => 'Paket dipesan',
    PackageStatus.pickedUp => 'Paket diambil kurir',
    PackageStatus.outForDelivery => 'Paket sedang diantar ke alamat tujuan',
    PackageStatus.delivered => 'Paket diterima',
    PackageStatus.failed => 'Pengiriman gagal',
  };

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
