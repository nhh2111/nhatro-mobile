import 'house.dart';
import 'room.dart';

class Transaction {
  final int id;
  final int? houseId;
  final int? roomId;
  final String type; // EXPENSE, INCOME
  final String category;
  final double amount;
  final DateTime transactionDate;
  final String payerPayeeName;
  final String description;
  final House? house;
  final Room? room;

  Transaction({
    required this.id,
    this.houseId,
    this.roomId,
    required this.type,
    required this.category,
    required this.amount,
    required this.transactionDate,
    required this.payerPayeeName,
    required this.description,
    this.house,
    this.room,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? 0,
      houseId: json['house_id'],
      roomId: json['room_id'],
      type: json['type'] ?? '',
      category: json['category'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      transactionDate: DateTime.parse(
        json['transaction_date'] ?? DateTime.now().toIso8601String(),
      ),
      payerPayeeName: json['payer_payee_name'] ?? '',
      description: json['description'] ?? '',
      house: json['House'] != null ? House.fromJson(json['House']) : null,
      room: json['Room'] != null ? Room.fromJson(json['Room']) : null,
    );
  }
}
