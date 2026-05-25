class TenantRequest {
  final String fullName;
  final String cccd;
  final String phone;
  final String dob;
  final String gender;
  final int motorbikeCount;
  final int carCount;
  final String address;
  final String licensePlates;
  final String imageUrl;

  TenantRequest({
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
  });

  Map<String, dynamic> toJson() => {
    "full_name": fullName,
    "cccd": cccd,
    "phone": phone,
    "dob": dob,
    "gender": gender,
    "motorbike_count": motorbikeCount,
    "car_count": carCount,
    "address": address,
    "license_plates": licensePlates,
    "image_url": imageUrl,
  };
}
