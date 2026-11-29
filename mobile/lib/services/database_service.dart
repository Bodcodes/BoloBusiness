
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class DatabaseService {
  static const String transactionKey =
      'business_transactions';

  Future<void> saveTransactions(
    List<BusinessTransaction> transactions,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = transactions
        .map((transaction) => transaction.toJson())
        .toList();

    await prefs.setString(
      transactionKey,
      jsonEncode(data),
    );
  }

  Future<List<BusinessTransaction>>
      loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(transactionKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map(
          (item) => BusinessTransaction.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}
