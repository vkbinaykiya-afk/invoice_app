import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../models/stored_invoice.dart';
import '../services/invoice_history_service.dart';

class InvoiceHistoryScreen extends StatelessWidget {
  const InvoiceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice History')),
      body: FutureBuilder<List<StoredInvoice>>(
        future: InvoiceHistoryService.getInvoices(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No invoices yet'));
          }

          final invoices = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: invoices.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final inv = invoices[index];

              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                tileColor: Colors.black.withOpacity(0.05),
                title: Text(inv.invoiceNumber),
                subtitle: Text(
                  '${inv.date.day}/${inv.date.month}/${inv.date.year}',
                ),
                trailing: Text(
                  '₹${inv.total.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () async {
                  final file = File(inv.pdfPath);

                  if (await file.exists()) {
                    await Printing.layoutPdf(
                      onLayout: (_) => file.readAsBytes(),
                    );
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invoice file not found')),
                      );
                    }
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
