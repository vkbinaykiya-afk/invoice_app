class StoredInvoice {
  final String invoiceNumber;
  final DateTime date;
  final double total;
  final String pdfPath;

  StoredInvoice({
    required this.invoiceNumber,
    required this.date,
    required this.total,
    required this.pdfPath,
  });

  Map<String, dynamic> toJson() {
    return {
      'invoiceNumber': invoiceNumber,
      'date': date.toIso8601String(),
      'total': total,
      'pdfPath': pdfPath,
    };
  }

  factory StoredInvoice.fromJson(Map<String, dynamic> json) {
    return StoredInvoice(
      invoiceNumber: json['invoiceNumber'],
      date: DateTime.parse(json['date']),
      total: json['total'],
      pdfPath: json['pdfPath'],
    );
  }
}
