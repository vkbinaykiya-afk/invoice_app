import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/invoice.dart';
import '../models/invoice_item.dart';
import '../models/seller.dart';

import '../services/pdf_service.dart';
import 'seller_details_screen.dart';

class ConfirmInvoiceScreen extends StatelessWidget {
  final Seller seller;
  final List<InvoiceItem> items;
  final double subtotal;
  final double gstTotal;
  final double grandTotal;

  const ConfirmInvoiceScreen({
    super.key,
    required this.seller,
    required this.items,
    required this.subtotal,
    required this.gstTotal,
    required this.grandTotal,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Invoice')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Seller card
            _sectionCard(
              title: 'Seller Details',
              trailing: TextButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SellerDetailsScreen(existingSeller: seller),
                    ),
                  );
                  Navigator.pop(context, true);
                },
                child: const Text('Edit'),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    seller.businessName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  if (seller.gstin != null) Text('GSTIN: ${seller.gstin}'),
                  const SizedBox(height: 4),
                  Text(seller.address),
                  Text(seller.state),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Totals
            _sectionCard(
              title: 'Invoice Summary',
              child: Column(
                children: [
                  _row('Items', items.length.toString()),
                  _row('Subtotal', '₹${subtotal.toStringAsFixed(2)}'),
                  _row('GST', '₹${gstTotal.toStringAsFixed(2)}'),
                  const Divider(),
                  _row(
                    'Total',
                    '₹${grandTotal.toStringAsFixed(2)}',
                    bold: true,
                  ),
                ],
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () async {
                  final invoice = Invoice(
                    invoiceNumber:
                        'INV-${DateTime.now().millisecondsSinceEpoch}',
                    date: DateTime.now(),
                    customerName: '',
                    customerMobile: '',
                    items: items,
                  );

                  final pdfData = await PdfService.generateInvoicePdf(
                    invoice: invoice,
                    seller: seller,
                  );

                  await Printing.layoutPdf(onLayout: (_) => pdfData);
                },
                child: const Text('Confirm & Generate'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
