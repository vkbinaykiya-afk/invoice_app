import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sku.dart';

class SKUService {
  static const _key = 'skus';

  /// Load all SKUs
  static Future<List<SKU>> getSKUs() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    return list.map((e) => SKU.fromJson(jsonDecode(e))).toList();
  }

  /// Add SKU if not duplicate
  static Future<void> addSKU(SKU sku) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    final exists = list.any((e) {
      final existing = SKU.fromJson(jsonDecode(e));
      return existing.name.toLowerCase() == sku.name.toLowerCase();
    });

    if (exists) return;

    list.add(jsonEncode(sku.toJson()));
    await prefs.setStringList(_key, list);
  }

  /// Clear all SKUs (debug / future use)
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
