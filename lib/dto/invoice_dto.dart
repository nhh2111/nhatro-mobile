class GenerateInvoiceRequest {
  final String monthYear;

  GenerateInvoiceRequest({required this.monthYear});

  Map<String, dynamic> toJson() => {"month_year": monthYear};
}

class PayInvoiceRequest {
  final int invoiceId;
  final double amount;

  PayInvoiceRequest({required this.invoiceId, required this.amount});

  Map<String, dynamic> toJson() => {"invoice_id": invoiceId, "amount": amount};
}
