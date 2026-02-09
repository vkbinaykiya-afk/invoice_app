import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/invoice.dart';
import '../models/seller.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class PdfService {
  static Future<Uint8List> generateInvoicePdf({
    required Invoice invoice,
    required Seller seller,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _sellerHeader(seller),
              pw.SizedBox(height: 12),
              _invoiceMeta(invoice),
              pw.Divider(),

              if (invoice.customerName.isNotEmpty ||
                  invoice.customerMobile.isNotEmpty)
                _customerSection(invoice),

              pw.SizedBox(height: 16),
              _itemsTable(invoice),
              pw.SizedBox(height: 20),
              _totals(invoice),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  // ---------- SECTIONS ----------

  static pw.Widget _sellerHeader(Seller seller) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          seller.businessName,
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        if (seller.gstin != null && seller.gstin!.isNotEmpty)
          pw.Text('GSTIN: ${seller.gstin}'),
        pw.Text(seller.address),
        pw.Text(seller.state),
      ],
    );
  }

  static pw.Widget _invoiceMeta(Invoice invoice) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('Invoice No: ${invoice.invoiceNumber}'),
        pw.Text(
          'Date: ${invoice.date.day}/${invoice.date.month}/${invoice.date.year}',
        ),
      ],
    );
  }

  static Future<File> savePdfToTemp({
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(pdfBytes);
    return file;
  }

  static pw.Widget _customerSection(Invoice invoice) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 12),
        pw.Text('Bill To', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        if (invoice.customerName.isNotEmpty) pw.Text(invoice.customerName),
        if (invoice.customerMobile.isNotEmpty)
          pw.Text('Mobile: ${invoice.customerMobile}'),
      ],
    );
  }

  static pw.Widget _itemsTable(Invoice invoice) {
    return pw.Table.fromTextArray(
      border: pw.TableBorder.all(width: 0.5),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headers: ['Item', 'Qty', 'Rate', 'GST %', 'Amount'],
      data: invoice.items.map((item) {
        return [
          item.name,
          item.qty.toString(),
          item.rate.toStringAsFixed(2),
          item.gstPercent.toString(),
          item.total.toStringAsFixed(2),
        ];
      }).toList(),
    );
  }

  static pw.Widget _totals(Invoice invoice) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text('Subtotal: ₹${invoice.subtotal.toStringAsFixed(2)}'),
          pw.Text('GST: ₹${invoice.gstTotal.toStringAsFixed(2)}'),
          pw.Divider(),
          pw.Text(
            'Total: ₹${invoice.grandTotal.toStringAsFixed(2)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
