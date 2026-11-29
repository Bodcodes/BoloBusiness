
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction.dart';
import '../models/customer.dart';
import '../models/udhaar_transaction.dart';

class DatabaseService {
  static const String transactionKey =
      'business_transactions';

  static const String customerKey =
      'business_customers';

  static const String udhaarKey =
      'udhaar_transactions';

  // =========================
  // SALES AND EXPENSES
  // =========================

  Future<void> saveTransactions(
    List<BusinessTransaction> transactions,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = transactions
        .map((transaction) => transaction.toJson())
        .toList();

    final saved = await prefs.setString(
      transactionKey,
      jsonEncode(data),
    );

    if (!saved) {
      throw StateError('Could not save transactions');
    }
  }

  Future<List<BusinessTransaction>>
      loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(transactionKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) {
      return BusinessTransaction.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // =========================
  // CUSTOMERS
  // =========================

  Future<void> saveCustomers(
    List<Customer> customers,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = customers
        .map((customer) => customer.toJson())
        .toList();

    final saved = await prefs.setString(
      customerKey,
      jsonEncode(data),
    );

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
      return Customer.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // =========================
  // UDHAAR TRANSACTIONS
  // =========================

  Future<void> saveUdhaarTransactions(
    List<UdhaarTransaction> transactions,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = transactions
        .map((transaction) => transaction.toJson())
        .toList();

    final saved = await prefs.setString(
      udhaarKey,
      jsonEncode(data),
    );

    if (!saved) {
      throw StateError(
        'Could not save Udhaar transactions',
      );
    }
  }

  Future<List<UdhaarTransaction>>
      loadUdhaarTransactions() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(udhaarKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) {
      return UdhaarTransaction.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }
}

