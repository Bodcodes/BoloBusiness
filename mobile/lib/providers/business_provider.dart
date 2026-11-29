
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/transaction.dart';
import '../services/database_service.dart';

class BusinessProvider extends ChangeNotifier {
  final DatabaseService _database = DatabaseService();

  List<BusinessTransaction> _transactions = [];

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<BusinessTransaction> get transactions =>
      List.unmodifiable(_transactions);

  // Today's transactions
  List<BusinessTransaction> get todayTransactions {
    final now = DateTime.now();

    return _transactions.where((transaction) {
      final date = transaction.date.toLocal();

      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).toList();
  }

  // Today's total sales
  double get totalSales {
    return todayTransactions
        .where((t) => t.type == TransactionType.sale)
        .fold<double>(
          0.0,
          (sum, transaction) => sum + transaction.amount,
        );
  }

  // Today's total expenses
  double get totalExpenses {
    return todayTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(
          0.0,
          (sum, transaction) => sum + transaction.amount,
        );
  }

  // Today's recorded cash surplus
  double get cashSurplus => totalSales - totalExpenses;

  // All-time sales
  double get allTimeSales {
    return _transactions
        .where((t) => t.type == TransactionType.sale)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  // All-time expenses
  double get allTimeExpenses {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  // Load saved transactions
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await _database.loadTransactions();

      _transactions.sort(
        (a, b) => b.date.compareTo(a.date),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a transaction
  Future<void> addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
  }) async {
    if (title.trim().isEmpty ||
        !amount.isFinite ||
        amount <= 0) {
      throw ArgumentError('Invalid transaction');
    }

    final transaction = BusinessTransaction(
      id: const Uuid().v4(),
      title: title.trim(),
      amount: amount,
      type: type,
      date: DateTime.now(),
    );

    final updated = [
      transaction,
      ..._transactions,
    ];

    await _database.saveTransactions(updated);

    _transactions = updated;

    notifyListeners();
  }

  // Delete a transaction
  Future<void> deleteTransaction(String id) async {
    final updated = _transactions
        .where((transaction) => transaction.id != id)
        .toList();

    await _database.saveTransactions(updated);

    _transactions = updated;

    notifyListeners();
  }

  // Edit an existing transaction
  Future<void> updateTransaction({
    required String id,
    required String title,
    required double amount,
    required TransactionType type,
  }) async {
    if (title.trim().isEmpty ||
        !amount.isFinite ||
        amount <= 0) {
      throw ArgumentError('Invalid transaction');
    }

    if (!_transactions.any((t) => t.id == id)) {
      throw ArgumentError('Transaction not found');
    }

    final updated = _transactions.map((transaction) {
      if (transaction.id == id) {
        return BusinessTransaction(
          id: id,
          title: title.trim(),
          amount: amount,
          type: type,
          date: transaction.date,
        );
      }

      return transaction;
    }).toList();

    await _database.saveTransactions(updated);

    _transactions = updated;

    notifyListeners();
  }
}
