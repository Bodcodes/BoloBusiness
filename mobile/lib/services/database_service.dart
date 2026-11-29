import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction.dart';
import '../models/customer.dart';
import '../models/udhaar_transaction.dart';
import '../models/product.dart';
import '../models/stock_transaction.dart';

class DatabaseService {
  static const String transactionKey = 'business_transactions';

  static const String customerKey = 'business_customers';

  static const String udhaarKey = 'udhaar_transactions';

  static const String inventoryKey = 'business_inventory';

  // =====================================
  // SALES AND EXPENSES
  // =====================================

  Future<void> saveTransactions(List<BusinessTransaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();

    final data = transactions
        .map((transaction) => transaction.toJson())
        .toList();

    final saved = await prefs.setString(transactionKey, jsonEncode(data));

    if (!saved) {
      throw StateError('Could not save transactions');
    }
  }

  Future<List<BusinessTransaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(transactionKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) {
      return BusinessTransaction.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // =====================================
  // CUSTOMERS
  // =====================================

  Future<void> saveCustomers(List<Customer> customers) async {
    final prefs = await SharedPreferences.getInstance();

    final data = customers.map((customer) => customer.toJson()).toList();

    final saved = await prefs.setString(customerKey, jsonEncode(data));

    if (!saved) {
      throw StateError('Could not save customers');
    }
  }

  Future<List<Customer>> loadCustomers() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(customerKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) {
      return Customer.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // =====================================
  // UDHAAR TRANSACTIONS
  // =====================================

  Future<void> saveUdhaarTransactions(
    List<UdhaarTransaction> transactions,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = transactions
        .map((transaction) => transaction.toJson())
        .toList();

    final saved = await prefs.setString(udhaarKey, jsonEncode(data));

    if (!saved) {
      throw StateError('Could not save Udhaar transactions');
    }
  }

  Future<List<UdhaarTransaction>> loadUdhaarTransactions() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(udhaarKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) {
      return UdhaarTransaction.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // =====================================
  // INVENTORY STORAGE
  // =====================================

  Future<void> saveInventory({
    required List<Product> products,
    required List<StockTransaction> stockTransactions,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final data = {
      'products': products.map((product) => product.toJson()).toList(),

      'stockTransactions': stockTransactions
          .map((transaction) => transaction.toJson())
          .toList(),
    };

    final saved = await prefs.setString(inventoryKey, jsonEncode(data));

    if (!saved) {
      throw StateError('Could not save inventory');
    }
  }

  Future<InventoryData> loadInventory() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(inventoryKey);

    if (data == null) {
      return const InventoryData(products: [], stockTransactions: []);
    }

    final decoded = Map<String, dynamic>.from(jsonDecode(data));

    final List<dynamic> productData = decoded['products'] ?? [];

    final List<dynamic> transactionData = decoded['stockTransactions'] ?? [];

    final products = productData.map((item) {
      return Product.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    final stockTransactions = transactionData.map((item) {
      return StockTransaction.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    return InventoryData(
      products: products,
      stockTransactions: stockTransactions,
    );
  }
}

// =====================================
// INVENTORY DATA CONTAINER
// =====================================

class InventoryData {
  final List<Product> products;
  final List<StockTransaction> stockTransactions;

  const InventoryData({
    required this.products,
    required this.stockTransactions,
  });
}
