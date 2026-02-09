import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stored_invoice.dart';

class InvoiceHistoryService {
  static const String _key = 'invoice_history';

  /// Save a new invoice to history
  static Future<void> saveInvoice(StoredInvoice invoice) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_key) ?? [];

    // Newest first
    existing.insert(0, jsonEncode(invoice.toJson()));

    await prefs.setStringList(_key, existing);
  }

  /// Fetch all stored invoices
  static Future<List<StoredInvoice>> getInvoices() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    return list
        .map((jsonStr) => StoredInvoice.fromJson(jsonDecode(jsonStr)))
        .toList();
  }

  /// (Optional, later) Clear history
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
