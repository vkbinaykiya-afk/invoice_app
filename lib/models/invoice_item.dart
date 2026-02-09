class InvoiceItem {
  final String name;
  final double qty;
  final double rate;
  final double gstPercent;

  const InvoiceItem({
    required this.name,
    required this.qty,
    required this.rate,
    required this.gstPercent,
  });

  double get amount => qty * rate;

  double get gstAmount => amount * (gstPercent / 100);

  double get total => amount + gstAmount;

  InvoiceItem copyWith({
    String? name,
    double? qty,
    double? rate,
    double? gstPercent,
  }) {
    return InvoiceItem(
      name: name ?? this.name,
      qty: qty ?? this.qty,
      rate: rate ?? this.rate,
      gstPercent: gstPercent ?? this.gstPercent,
    );
  }
}
