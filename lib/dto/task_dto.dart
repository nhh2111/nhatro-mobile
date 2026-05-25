class TaskRequest {
  final int houseId;
  final int? roomId;
  final String title;
  final String content;
  final String imageUrl;
  final String status;
  final String assignee;
  final double cost;

  TaskRequest({
    required this.houseId,
    this.roomId,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.status,
    required this.assignee,
    required this.cost,
  });

  Map<String, dynamic> toJson() => {
    "house_id": houseId,
    "room_id": roomId,
    "title": title,
    "content": content,
    "image_url": imageUrl,
    "status": status,
    "assignee": assignee,
    "cost": cost,
  };
}
