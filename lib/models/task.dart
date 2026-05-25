import 'house.dart';
import 'room.dart';

class Task {
  final int id;
  final int houseId;
  final int? roomId;
  final String title;
  final String content;
  final String imageUrl;
  final String status; // CANCELLED, DONE, IN_PROGRESS, OPEN
  final DateTime createdAt;
  final DateTime? finishedAt;
  final int ownerId;
  final String assignee;
  final double cost;
  final House? house;
  final Room? room;

  Task({
    required this.id,
    required this.houseId,
    this.roomId,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.status,
    required this.createdAt,
    this.finishedAt,
    required this.ownerId,
    required this.assignee,
    required this.cost,
    this.house,
    this.room,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? 0,
      houseId: json['house_id'] ?? 0,
      roomId: json['room_id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      imageUrl: json['image_url'] ?? '',
      status: json['status'] ?? '',
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      finishedAt: json['finished_at'] != null
          ? DateTime.parse(json['finished_at'])
          : null,
      ownerId: json['owner_id'] ?? 0,
      assignee: json['assignee'] ?? '',
      cost: (json['cost'] ?? 0).toDouble(),
      house: json['House'] != null ? House.fromJson(json['House']) : null,
      room: json['Room'] != null ? Room.fromJson(json['Room']) : null,
    );
  }
}
