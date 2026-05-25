class ContractRequest {
  final int roomId;
  final int tenantId;
  final String startDate;
  final String endDate;
  final double depositAmount;
  final String terms;

  ContractRequest({
    required this.roomId,
    required this.tenantId,
    required this.startDate,
    required this.endDate,
    required this.depositAmount,
    required this.terms,
  });

  Map<String, dynamic> toJson() => {
    "room_id": roomId,
    "tenant_id": tenantId,
    "start_date": startDate,
    "end_date": endDate,
    "deposit_amount": depositAmount,
    "terms": terms,
  };
}
