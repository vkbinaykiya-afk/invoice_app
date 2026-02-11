import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';

class CustomerService {
  static const _key = 'customers';

  /// Get all customers (sorted by last used)
  static Future<List<Customer>> getCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    final customers = list.map((e) => _fromJson(jsonDecode(e))).toList();

    customers.sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));

    return customers;
  }

  /// Save or update customer (mobile = unique)
  static Future<void> saveCustomer(Customer customer) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    final customers = list.map((e) => _fromJson(jsonDecode(e))).toList();

    final index = customers.indexWhere((c) => c.mobile == customer.mobile);

    if (index >= 0) {
      customers[index] = customer;
    } else {
      customers.add(customer);
    }

    await prefs.setStringList(
      _key,
      customers.map((c) => jsonEncode(_toJson(c))).toList(),
    );
  }

  /// Create or update customer by mobile (used when confirming invoice)
  static Future<void> upsertCustomer({
    required String name,
    required String mobile,
  }) async {
    final customers = await getCustomers();
    final existingIndex = customers.indexWhere((c) => c.mobile == mobile);
    final now = DateTime.now();

    final customer = existingIndex >= 0
        ? customers[existingIndex].copyWith(name: name, lastUsedAt: now)
        : Customer(
            id: 'cust_${now.millisecondsSinceEpoch}',
            name: name,
            mobile: mobile,
            createdAt: now,
            lastUsedAt: now,
          );

    await saveCustomer(customer);
  }

  /// Find matching customers by mobile prefix (3+ digits)
  static Future<List<Customer>> searchByMobile(String query) async {
    if (query.length < 3) return [];

    final customers = await getCustomers();

    return customers.where((c) => c.mobile.startsWith(query)).toList();
  }

  /* ---------------- helpers ---------------- */

  static Customer _fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      name: json['name'],
      mobile: json['mobile'],
      createdAt: DateTime.parse(json['createdAt']),
      lastUsedAt: DateTime.parse(json['lastUsedAt']),
    );
  }

  static Map<String, dynamic> _toJson(Customer c) {
    return {
      'id': c.id,
      'name': c.name,
      'mobile': c.mobile,
      'createdAt': c.createdAt.toIso8601String(),
      'lastUsedAt': c.lastUsedAt.toIso8601String(),
    };
  }
}
