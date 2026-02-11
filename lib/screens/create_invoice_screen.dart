import '../services/seller_service.dart';
import 'seller_details_screen.dart';
import 'package:flutter/material.dart';
import '../models/invoice_item.dart';
import 'invoice_history_screen.dart';
import 'sku_list_screen.dart';
import '../services/sku_service.dart';
import '../models/sku.dart';
import 'package:printing/printing.dart';
import '../models/invoice.dart';
import '../services/pdf_service.dart';
import '../services/invoice_history_service.dart';
import '../services/customer_service.dart';
import '../models/customer.dart';
import '../services/invoice_number_service.dart';
import '../models/stored_invoice.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_seller_service.dart';
import '../screens/login_screen.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final List<InvoiceItem> _items = [];

  final _customerNameCtrl = TextEditingController();
  final _customerMobileCtrl = TextEditingController();

  // 👇 ADD THESE HERE
  List<Customer> _suggestedCustomers = [];
  bool _showSuggestions = false;

  double get subtotal => _items.fold(0, (sum, item) => sum + item.amount);

  double get gstTotal => _items.fold(0, (sum, item) => sum + item.gstAmount);

  double get grandTotal => subtotal + gstTotal;

  void _addItem(InvoiceItem item) {
    setState(() {
      _items.add(item);
    });
  }

  void resetInvoice() {
    setState(() {
      _items.clear();
      _customerNameCtrl.clear();
      _customerMobileCtrl.clear();
    });
  }

  Future<void> _openAddItemScreen() async {
    // Remove keyboard focus before navigation
    FocusScope.of(context).unfocus();
    final item = await Navigator.push<InvoiceItem>(
      context,
      MaterialPageRoute(builder: (context) => const AddItemScreen()),
    );

    if (item != null) {
      _addItem(item);
    }
  }

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerMobileCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCustomerPicker() async {
    final customers = await CustomerService.getCustomers();

    if (customers.isEmpty) return;

    final selected = await showModalBottomSheet<Customer>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: customers.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final customer = customers[index];

            return ListTile(
              title: Text(
                customer.name.isNotEmpty ? customer.name : 'Unnamed customer',
              ),
              subtitle: Text(customer.mobile),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(context, customer),
            );
          },
        );
      },
    );

    if (selected != null) {
      setState(() {
        _customerMobileCtrl.text = selected.mobile;
        _customerNameCtrl.text = selected.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'InvEZ',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: Color.fromARGB(
                  255,
                  49,
                  85,
                  233,
                ), // 👈 cool premium color
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Simple GST Billing',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InvoiceHistoryScreen()),
              );
            },
          ),

          TextButton(
            onPressed: () async {
              final seller = await FirestoreSellerService.getSeller();
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SellerDetailsScreen(existingSeller: seller),
                ),
              );
            },
            child: const Text('Edit seller'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _customerMobileCtrl,
                keyboardType: TextInputType.phone,
                onChanged: (value) async {
                  if (value.length < 3) {
                    setState(() {
                      _showSuggestions = false;
                      _suggestedCustomers = [];
                    });
                    return;
                  }

                  final matches = await CustomerService.searchByMobile(value);

                  setState(() {
                    _suggestedCustomers = matches;
                    _showSuggestions = true;
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Customer mobile',
                  hintText: '10-digit mobile number',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_drop_down),
                    onPressed: _openCustomerPicker,
                  ),
                ),
              ),

              if (_showSuggestions && _suggestedCustomers.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _suggestedCustomers.length,
                    itemBuilder: (context, index) {
                      final c = _suggestedCustomers[index];
                      return ListTile(
                        title: Text(c.name),
                        subtitle: Text(c.mobile),
                        onTap: () {
                          _customerMobileCtrl.text = c.mobile;
                          _customerNameCtrl.text = c.name;
                          setState(() => _showSuggestions = false);
                        },
                      );
                    },
                  ),
                ),

              const SizedBox(height: 12),
              TextField(
                controller: _customerNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Customer name (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              TextButton.icon(
                onPressed: _openAddItemScreen,
                icon: const Icon(Icons.add),
                label: const Text('Add item'),
              ),

              const SizedBox(height: 20),

              const SizedBox(height: 12),

              Expanded(
                child: _items.isEmpty
                    ? const Center(
                        child: Text(
                          'No items added yet',
                          style: TextStyle(color: Colors.black54),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return ListTile(
                            title: Text(item.name),
                            subtitle: Text(
                              'Qty ${item.qty} × ₹${item.rate} | GST ${item.gstPercent}%',
                            ),
                            trailing: Text(
                              '₹${item.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),

              SafeArea(
                top: false,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _totalRow('Subtotal', subtotal),
                      _totalRow('GST', gstTotal),
                      const Divider(),
                      _totalRow('Total', grandTotal, bold: true),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          onPressed: _items.isEmpty
                              ? null
                              : () async {
                                  // Auto-save customer (B2C)
                                  if (_customerMobileCtrl.text
                                      .trim()
                                      .isNotEmpty) {
                                    await CustomerService.upsertCustomer(
                                      name: _customerNameCtrl.text.trim(),
                                      mobile: _customerMobileCtrl.text.trim(),
                                    );
                                  }

                                  // 👇 keep your existing confirm logic EXACTLY as-is
                                  final seller =
                                      await FirestoreSellerService.getSeller();
                                  if (seller == null) return;
                                  final invoiceNumber =
                                      await InvoiceNumberService.generate(
                                        seller,
                                      );
                                  final invoice = Invoice(
                                    invoiceNumber: invoiceNumber,
                                    date: DateTime.now(),
                                    customerName: _customerNameCtrl.text.trim(),
                                    customerMobile: _customerMobileCtrl.text
                                        .trim(),
                                    items: List.from(_items),
                                  );

                                  final pdfBytes =
                                      await PdfService.generateInvoicePdf(
                                        invoice: invoice,
                                        seller: seller,
                                      );

                                  await InvoiceHistoryService.saveInvoice(
                                    StoredInvoice(
                                      invoiceNumber: invoice.invoiceNumber,
                                      customerName: invoice.customerName,
                                      customerMobile: invoice.customerMobile,
                                      grandTotal: invoice.grandTotal,
                                      createdAt: DateTime.now(),
                                      pdfBytes: pdfBytes,
                                    ),
                                  );
                                  final shouldShare = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Invoice generated'),
                                      content: const Text(
                                        'Your invoice has been saved.\nDo you want to share it now?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Later'),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Share'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (shouldShare == true) {
                                    await Printing.sharePdf(
                                      bytes: pdfBytes,
                                      filename: '${invoice.invoiceNumber}.pdf',
                                    );
                                  }

                                  resetInvoice();
                                },
                          child: const Text('Confirm Invoice'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _totalRow(String label, double value, {bool bold = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          '₹${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

/* ================= ADD ITEM SCREEN ================= */

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _rateCtrl = TextEditingController();
  final _gstCtrl = TextEditingController(text: '18');

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text) ?? 0;
    final rate = double.tryParse(_rateCtrl.text) ?? 0;
    final gst = double.tryParse(_gstCtrl.text) ?? 0;

    if (name.isEmpty || qty <= 0 || rate <= 0) return;
    // Save SKU for reuse
    await SKUService.addSKU(SKU(name: name, rate: rate, gstPercent: gst));
    Navigator.pop(
      context,
      InvoiceItem(name: name, qty: qty, rate: rate, gstPercent: gst),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Item')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextButton.icon(
              onPressed: () async {
                final sku = await Navigator.push<SKU>(
                  context,
                  MaterialPageRoute(builder: (_) => const SKUListScreen()),
                );

                if (sku != null) {
                  _nameCtrl.text = sku.name;
                  _rateCtrl.text = sku.rate.toString();
                  _gstCtrl.text = sku.gstPercent.toString();
                }
              },
              icon: const Icon(Icons.list),
              label: const Text('Pick from SKU catalog'),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Item name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Qty',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _rateCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Rate (₹)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _gstCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'GST %',
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _save,
                child: const Text('Add Item'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
