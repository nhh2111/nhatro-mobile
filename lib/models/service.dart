class Service {
  final int id;
  final String name;
  final String serviceType; // FIXED, METER
  final double unitPrice;
  final String unit;
  final String description;
  final int ownerId;

  Service({
    required this.id,
    required this.name,
    required this.serviceType,
    required this.unitPrice,
    required this.unit,
    required this.description,
    required this.ownerId,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      serviceType: json['service_type'] ?? '',
      unitPrice: (json['unit_price'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
      description: json['description'] ?? '',
      ownerId: json['owner_id'] ?? 0,
    );
  }
}
