class Tenant {
  final int id;
  final String fullName;
  final String cccd;
  final String phone;
  final String dob;
  final String gender; // MALE, FEMALE
  final int motorbikeCount;
  final int carCount;
  final String address;
  final String licensePlates;
  final String imageUrl;
  final DateTime createdAt;
  final int ownerId;

  Tenant({
    required this.id,
    required this.fullName,
    required this.cccd,
    required this.phone,
    required this.dob,
    required this.gender,
    required this.motorbikeCount,
    required this.carCount,
    required this.address,
    required this.licensePlates,
    required this.imageUrl,
    required this.createdAt,
    required this.ownerId,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      cccd: json['cccd'] ?? '',
      phone: json['phone'] ?? '',
      dob: json['dob'] ?? '',
      gender: json['gender'] ?? '',
      motorbikeCount: json['motorbike_count'] ?? 0,
      carCount: json['car_count'] ?? 0,
      address: json['address'] ?? '',
      licensePlates: json['license_plates'] ?? '',
      imageUrl: json['image_url'] ?? '',
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      ownerId: json['owner_id'] ?? 0,
    );
  }
}
