import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stored_invoice.dart';

class InvoiceHistoryService {
  static const _key = 'invoice_history';

  static Future<void> saveInvoice(StoredInvoice invoice) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_key) ?? [];

    existing.insert(0, jsonEncode(invoice.toJson()));
    await prefs.setStringList(_key, existing);
  }

  static Future<List<StoredInvoice>> getInvoices() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    // Be defensive: older or corrupt entries shouldn't break the whole list.
    return list
        .map((raw) {
          try {
            final json = jsonDecode(raw) as Map<String, dynamic>;
            return StoredInvoice.fromJson(json);
          } catch (_) {
            // Skip entries we can't decode/parse
            return null;
          }
        })
        .whereType<StoredInvoice>()
        .toList();
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
