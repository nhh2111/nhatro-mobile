class RoomService {
  final int roomId;
  final int serviceId;

  RoomService({required this.roomId, required this.serviceId});

  factory RoomService.fromJson(Map<String, dynamic> json) {
    return RoomService(
      roomId: json['room_id'] ?? 0,
      serviceId: json['service_id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'room_id': roomId, 'service_id': serviceId};
}
