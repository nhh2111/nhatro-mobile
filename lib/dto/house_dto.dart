class HouseRequest {
  final String name;
  final String city;
  final String district;
  final String ward;
  final String address;
  final String images;

  HouseRequest({
    required this.name,
    required this.city,
    required this.district,
    required this.ward,
    required this.address,
    this.images = '',
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "city": city,
    "district": district,
    "ward": ward,
    "address": address,
    "images": images,
  };
}
