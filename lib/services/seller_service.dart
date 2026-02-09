import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/seller.dart';

class SellerService {
  static const _key = 'seller_details';

  static Future<void> saveSeller(Seller seller) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(seller.toJson()));
  }

  static Future<Seller?> getSeller() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return null;
    return Seller.fromJson(jsonDecode(data));
  }

  static Future<bool> hasSeller() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_key);
  }

  static Future<void> clearSeller() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
