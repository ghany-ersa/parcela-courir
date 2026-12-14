class Courier {
  const Courier({required this.id, required this.name});

  factory Courier.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    return Courier(id: id, name: json['name'] as String? ?? id);
  }

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
