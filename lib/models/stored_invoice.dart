class StoredInvoice {
  final String invoiceNumber;
  final String customerName;
  final String customerMobile;
  final double grandTotal;
  final DateTime createdAt;
  final List<int> pdfBytes;

  StoredInvoice({
    required this.invoiceNumber,
    required this.customerName,
    required this.customerMobile,
    required this.grandTotal,
    required this.createdAt,
    required this.pdfBytes,
  });

  Map<String, dynamic> toJson() {
    return {
      'invoiceNumber': invoiceNumber,
      'customerName': customerName,
      'customerMobile': customerMobile,
      'grandTotal': grandTotal,
      'createdAt': createdAt.toIso8601String(),
      'pdfBytes': pdfBytes,
    };
  }

  factory StoredInvoice.fromJson(Map<String, dynamic> json) {
    return StoredInvoice(
      invoiceNumber: json['invoiceNumber'],
      customerName: json['customerName'],
      customerMobile: json['customerMobile'],
      grandTotal: json['grandTotal'],
      createdAt: DateTime.parse(json['createdAt']),
      pdfBytes: List<int>.from(json['pdfBytes'] ?? []),
    );
  }
}
