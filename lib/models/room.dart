import 'house.dart';

class Room {
  final int id;
  final int houseId;
  final String roomNumber;
  final int floor;
  final double width;
  final double length;
  final double basePrice;
  final int maxOccupants;
  final String genderRestriction;
  final String status; // AVAILABLE, OCCUPIED, MAINTENANCE
  final String description;
  final String images;
  final int currentOccupants;
  final House? house;

  Room({
    required this.id,
    required this.houseId,
    required this.roomNumber,
    required this.floor,
    required this.width,
    required this.length,
    required this.basePrice,
    required this.maxOccupants,
    required this.genderRestriction,
    required this.status,
    required this.description,
    required this.images,
    required this.currentOccupants,
    this.house,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] ?? 0,
      houseId: json['house_id'] ?? 0,
      roomNumber: json['room_number'] ?? '',
      floor: json['floor'] ?? 0,
      width: (json['width'] ?? 0).toDouble(),
      length: (json['length'] ?? 0).toDouble(),
      basePrice: (json['base_price'] ?? 0).toDouble(),
      maxOccupants: json['max_occupants'] ?? 0,
      genderRestriction: json['gender_restriction'] ?? '',
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      images: json['images'] ?? '',
      currentOccupants: json['current_occupants'] ?? 0,
      house: json['House'] != null ? House.fromJson(json['House']) : null,
    );
  }
}
