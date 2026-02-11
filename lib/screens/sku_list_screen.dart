import 'package:flutter/material.dart';
import '../models/sku.dart';
import '../services/sku_service.dart';

class SKUListScreen extends StatelessWidget {
  const SKUListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select SKU')),
      body: FutureBuilder<List<SKU>>(
        future: SKUService.getSKUs(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final skus = snapshot.data!;
          if (skus.isEmpty) {
            return const Center(child: Text('No SKUs added yet'));
          }

          return ListView.builder(
            itemCount: skus.length,
            itemBuilder: (context, index) {
              final sku = skus[index];
              return ListTile(
                title: Text(sku.name),
                subtitle: Text('₹${sku.rate} • GST ${sku.gstPercent}%'),
                onTap: () {
                  Navigator.pop(context, sku);
                },
              );
            },
          );
        },
      ),
    );
  }
}
