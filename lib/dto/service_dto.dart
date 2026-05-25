class ServiceRequest {
  final String name;
  final String serviceType;
  final double unitPrice;
  final String unit;
  final String description;

  ServiceRequest({
    required this.name,
    required this.serviceType,
    required this.unitPrice,
    required this.unit,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "service_type": serviceType,
    "unit_price": unitPrice,
    "unit": unit,
    "description": description,
  };
}
