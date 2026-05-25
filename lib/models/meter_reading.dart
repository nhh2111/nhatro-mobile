import 'room.dart';
import 'service.dart';

class MeterReading {
  final int id;
  final int roomId;
  final int serviceId;
  final String billingMonth;
  final String readingDate;
  final double oldIndex;
  final double newIndex;
  final double usageValue;
  final String imageUrl;
  final Room? room;
  final Service? service;

  MeterReading({
    required this.id,
    required this.roomId,
    required this.serviceId,
    required this.billingMonth,
    required this.readingDate,
    required this.oldIndex,
    required this.newIndex,
    required this.usageValue,
    required this.imageUrl,
    this.room,
    this.service,
  });

  factory MeterReading.fromJson(Map<String, dynamic> json) {
    return MeterReading(
      id: json['id'] ?? 0,
      roomId: json['room_id'] ?? 0,
      serviceId: json['service_id'] ?? 0,
      billingMonth: json['billing_month'] ?? '',
      readingDate: json['reading_date'] ?? '',
      oldIndex: (json['old_index'] ?? 0).toDouble(),
      newIndex: (json['new_index'] ?? 0).toDouble(),
      usageValue: (json['usage_value'] ?? 0).toDouble(),
      imageUrl: json['image_url'] ?? '',
      room: json['Room'] != null ? Room.fromJson(json['Room']) : null,
      service: json['Service'] != null
          ? Service.fromJson(json['Service'])
          : null,
    );
  }
}
