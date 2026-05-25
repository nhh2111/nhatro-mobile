class InvoiceItem {
  final int id;
  final int invoiceId;
  final int? serviceId;
  final String description;
  final double quantity;
  final double unitPrice;
  final double amount;

  InvoiceItem({
    required this.id,
    required this.invoiceId,
    this.serviceId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      id: json['id'] ?? 0,
      invoiceId: json['invoice_id'] ?? 0,
      serviceId: json['service_id'],
      description: json['description'] ?? '',
      quantity: (json['quantity'] ?? 0).toDouble(),
      unitPrice: (json['unit_price'] ?? 0).toDouble(),
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}
