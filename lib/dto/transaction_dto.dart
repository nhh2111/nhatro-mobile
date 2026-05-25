class TransactionRequest {
  final int? houseId;
  final int? roomId;
  final String type;
  final String category;
  final double amount;
  final String transactionDate;
  final String payerPayeeName;
  final String description;

  TransactionRequest({
    this.houseId,
    this.roomId,
    required this.type,
    required this.category,
    required this.amount,
    required this.transactionDate,
    required this.payerPayeeName,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
    "house_id": houseId,
    "room_id": roomId,
    "type": type,
    "category": category,
    "amount": amount,
    "transaction_date": transactionDate,
    "payer_payee_name": payerPayeeName,
    "description": description,
  };
}
