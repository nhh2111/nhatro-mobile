import 'room.dart';
import 'tenant.dart';

class Contract {
  final int id;
  final int roomId;
  final int tenantId;
  final String startDate;
  final String endDate;
  final double depositAmount;
  final String status; //ACTIVE, TERMINATED
  final String terms;
  final Room? room;
  final Tenant? tenant;

  Contract({
    required this.id,
    required this.roomId,
    required this.tenantId,
    required this.startDate,
    required this.endDate,
    required this.depositAmount,
    required this.status,
    required this.terms,
    this.room,
    this.tenant,
  });

  factory Contract.fromJson(Map<String, dynamic> json) {
    return Contract(
      id: json['id'] ?? 0,
      roomId: json['room_id'] ?? 0,
      tenantId: json['tenant_id'] ?? 0,
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      depositAmount: (json['deposit_amount'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      terms: json['terms'] ?? '',
      room: json['Room'] != null ? Room.fromJson(json['Room']) : null,
      tenant: json['Tenant'] != null ? Tenant.fromJson(json['Tenant']) : null,
    );
  }
}
