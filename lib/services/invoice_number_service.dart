import 'package:shared_preferences/shared_preferences.dart';
import '../models/seller.dart';

class InvoiceNumberService {
  static const _lastDateKey = 'last_invoice_date';
  static const _counterKey = 'daily_invoice_counter';

  static Future<String> generate(Seller seller) async {
    final prefs = await SharedPreferences.getInstance();

    final today = _todayString(); // YYYYMMDD
    final lastDate = prefs.getString(_lastDateKey);

    int counter;

    if (lastDate == today) {
      counter = (prefs.getInt(_counterKey) ?? 0) + 1;
    } else {
      counter = 1;
      await prefs.setString(_lastDateKey, today);
    }

    await prefs.setInt(_counterKey, counter);

    final sellerCode = _sellerCode(seller.businessName);

    return 'INV-$sellerCode-$today-${counter.toString().padLeft(3, '0')}';
  }

  static String _todayString() {
    final now = DateTime.now();
    return '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
  }

  static String _sellerCode(String name) {
    final cleaned = name.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    if (cleaned.length >= 3) {
      return cleaned.substring(0, 3);
    }
    return cleaned.padRight(3, 'X');
  }
}
