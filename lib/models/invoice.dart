import 'contract.dart';
import 'invoice_item.dart';

class Invoice {
  final int id;
  final int contractId;
  final String monthYear;
  final DateTime? dueDate;
  final double totalAmount;
  final double paidAmount;
  final String status; // PAID, UNPAID
  final DateTime? createdAt;
  final Contract? contract;
  final List<InvoiceItem> items;

  Invoice({
    required this.id,
    required this.contractId,
    required this.monthYear,
    this.dueDate,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    this.createdAt,
    this.contract,
    required this.items,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'] ?? 0,
      contractId: json['contract_id'] ?? 0,
      monthYear: json['month_year'] ?? '',
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : null,
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      paidAmount: (json['paid_amount'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      contract: json['Contract'] != null
          ? Contract.fromJson(json['Contract'])
          : null,
      items: (json['Items'] as List? ?? [])
          .map((i) => InvoiceItem.fromJson(i))
          .toList(),
    );
  }
}
