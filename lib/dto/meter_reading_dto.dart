class MeterReadingRequest {
  final int roomId;
  final int serviceId;
  final String billingMonth;
  final String readingDate;
  final double oldIndex;
  final double newIndex;
  final String imageUrl;

  MeterReadingRequest({
    required this.roomId,
    required this.serviceId,
    required this.billingMonth,
    required this.readingDate,
    required this.oldIndex,
    required this.newIndex,
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    String formattedDate = readingDate;
    if (!formattedDate.contains('T')) {
      formattedDate = '${formattedDate}T00:00:00Z';
    }

    return {
      "room_id": roomId,
      "service_id": serviceId,
      "reading_date": formattedDate,
      "billing_month": billingMonth,
      "old_index": oldIndex,
      "new_index": newIndex,
      "image_url": imageUrl,
    };
  }
}
