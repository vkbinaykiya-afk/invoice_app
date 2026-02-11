import 'package:flutter/material.dart';
import '../models/seller.dart';
import '../services/seller_service.dart';
import 'create_invoice_screen.dart';
import '../services/firestore_seller_service.dart';

class SellerDetailsScreen extends StatefulWidget {
  final Seller? existingSeller;

  const SellerDetailsScreen({super.key, this.existingSeller});

  @override
  State<SellerDetailsScreen> createState() => _SellerDetailsScreenState();
}

class _SellerDetailsScreenState extends State<SellerDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _gstCtrl;
  late TextEditingController _addressCtrl;

  String _state = 'Maharashtra';

  final List<String> _states = const [
    'Andhra Pradesh',
    'Delhi',
    'Gujarat',
    'Karnataka',
    'Maharashtra',
    'Rajasthan',
    'Tamil Nadu',
    'Telangana',
    'Uttar Pradesh',
    'West Bengal',
  ];

  @override
  void initState() {
    super.initState();
    final s = widget.existingSeller;

    _nameCtrl = TextEditingController(text: s?.businessName ?? '');
    _gstCtrl = TextEditingController(text: s?.gstin ?? '');
    _addressCtrl = TextEditingController(text: s?.address ?? '');
    _state = s?.state ?? _state;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final seller = Seller(
      businessName: _nameCtrl.text.trim(),
      gstin: _gstCtrl.text.trim().isEmpty ? null : _gstCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      state: _state,
    );

    await FirestoreSellerService.saveSeller(seller);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => CreateInvoiceScreen()),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _gstCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seller Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Business name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _gstCtrl,
                decoration: const InputDecoration(
                  labelText: 'GSTIN (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _addressCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _state,
                items: _states
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _state = v!),
                decoration: const InputDecoration(
                  labelText: 'State',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Save Seller'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
