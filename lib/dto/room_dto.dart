class RoomRequest {
  final int houseId;
  final String roomNumber;
  final int floor;
  final double width;
  final double length;
  final double basePrice;
  final int maxOccupants;
  final String genderRestriction;
  final String status;
  final String description;
  final String images;

  RoomRequest({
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
    this.images = '',
  });

  Map<String, dynamic> toJson() => {
    "house_id": houseId,
    "room_number": roomNumber,
    "floor": floor,
    "width": width,
    "length": length,
    "base_price": basePrice,
    "max_occupants": maxOccupants,
    "gender_restriction": genderRestriction,
    "status": status,
    "description": description,
    "images": images,
  };
}
