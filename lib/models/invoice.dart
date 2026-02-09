import 'invoice_item.dart';

class Invoice {
  final String invoiceNumber;
  final DateTime date;

  final String customerName; // optional for B2C
  final String customerMobile; // optional for B2C

  final List<InvoiceItem> items;

  const Invoice({
    required this.invoiceNumber,
    required this.date,
    required this.customerName,
    required this.customerMobile,
    required this.items,
  });

  double get subtotal {
    return items.fold(0, (sum, item) => sum + item.amount);
  }

  double get gstTotal {
    return items.fold(0, (sum, item) => sum + item.gstAmount);
  }

  double get grandTotal {
    return subtotal + gstTotal;
  }

  Invoice copyWith({
    String? invoiceNumber,
    DateTime? date,
    String? customerName,
    String? customerMobile,
    List<InvoiceItem>? items,
  }) {
    return Invoice(
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      date: date ?? this.date,
      customerName: customerName ?? this.customerName,
      customerMobile: customerMobile ?? this.customerMobile,
      items: items ?? this.items,
    );
  }
}
