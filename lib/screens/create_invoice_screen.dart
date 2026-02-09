import 'package:flutter/material.dart';
import '../models/invoice_item.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final List<InvoiceItem> _items = [];

  final _customerNameCtrl = TextEditingController();
  final _customerMobileCtrl = TextEditingController();

  double get subtotal => _items.fold(0, (sum, item) => sum + item.amount);

  double get gstTotal => _items.fold(0, (sum, item) => sum + item.gstAmount);

  double get grandTotal => subtotal + gstTotal;

  void _addItem(InvoiceItem item) {
    setState(() {
      _items.add(item);
    });
  }

  Future<void> _openAddItemScreen() async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Invoice')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _customerNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Customer name (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _customerMobileCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Customer mobile (optional)',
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
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      },
                    ),
            ),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _totalRow('Subtotal', subtotal),
                  _totalRow('GST', gstTotal),
                  const Divider(),
                  _totalRow('Total', grandTotal, bold: true),
                ],
              ),
            ),
          ],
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

  void _save() {
    final name = _nameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text) ?? 0;
    final rate = double.tryParse(_rateCtrl.text) ?? 0;
    final gst = double.tryParse(_gstCtrl.text) ?? 0;

    if (name.isEmpty || qty <= 0 || rate <= 0) return;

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
