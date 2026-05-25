class House {
  final int id;
  final int ownerId;
  final String name;
  final String city;
  final String district;
  final String ward;
  final String address;
  final String images;
  final int totalRooms;
  final int emptyRooms;

  House({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.city,
    required this.district,
    required this.ward,
    required this.address,
    required this.images,
    required this.totalRooms,
    required this.emptyRooms,
  });

  factory House.fromJson(Map<String, dynamic> json) {
    return House(
      id: json['id'] ?? 0,
      ownerId: json['owner_id'] ?? 0,
      name: json['name'] ?? '',
      city: json['city'] ?? '',
      district: json['district'] ?? '',
      ward: json['ward'] ?? '',
      address: json['address'] ?? '',
      images: json['images'] ?? '',
      totalRooms: json['total_rooms'] ?? 0,
      emptyRooms: json['empty_rooms'] ?? 0,
    );
  }
}
