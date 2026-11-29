
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/transaction.dart';
import '../models/customer.dart';
import '../models/udhaar_transaction.dart';
import '../services/database_service.dart';

class BusinessProvider extends ChangeNotifier {
  final DatabaseService _database = DatabaseService();

  List<BusinessTransaction> _transactions = [];
  List<Customer> _customers = [];
  List<UdhaarTransaction> _udhaarTransactions = [];

  bool _isLoading = false;
  bool _udhaarSaving = false;

  bool get isLoading => _isLoading;

  List<BusinessTransaction> get transactions =>
      List.unmodifiable(_transactions);

  List<Customer> get customers =>
      List.unmodifiable(_customers);

  List<UdhaarTransaction> get udhaarTransactions =>
      List.unmodifiable(_udhaarTransactions);

  // =====================================
  // LOAD ALL BUSINESS DATA
  // =====================================

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions =
          await _database.loadTransactions();

      _customers =
          await _database.loadCustomers();

      _udhaarTransactions =
          await _database.loadUdhaarTransactions();

      _transactions.sort(
        (a, b) => b.date.compareTo(a.date),
      );

      _udhaarTransactions.sort(
        (a, b) => b.date.compareTo(a.date),
      );

      _customers.sort(
        (a, b) => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // =====================================
  // SALES AND EXPENSES
  // =====================================

  bool isToday(DateTime date) {
    final now = DateTime.now();
    final localDate = date.toLocal();

    return localDate.year == now.year &&
        localDate.month == now.month &&
        localDate.day == now.day;
  }

  List<BusinessTransaction> get todayTransactions {
    return _transactions.where((transaction) {
      return isToday(transaction.date);
    }).toList();
  }

  double get totalSales {
    return todayTransactions
        .where((t) => t.type == TransactionType.sale)
        .fold<double>(
          0.0,
          (sum, t) => sum + t.amount,
        );
  }

  double get totalExpenses {
    return todayTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(
          0.0,
          (sum, t) => sum + t.amount,
        );
  }

  double get cashSurplus =>
      totalSales - totalExpenses;

  double get allTimeSales {
    return _transactions
        .where((t) => t.type == TransactionType.sale)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  double get allTimeExpenses {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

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

  Future<void> deleteTransaction(String id) async {
    final updated = _transactions
        .where((t) => t.id != id)
        .toList();

    await _database.saveTransactions(updated);

    _transactions = updated;
    notifyListeners();
  }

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

    final updated = _transactions.map((t) {
      if (t.id == id) {
        return BusinessTransaction(
          id: id,
          title: title.trim(),
          amount: amount,
          type: type,
          date: t.date,
        );
      }

      return t;
    }).toList();

    await _database.saveTransactions(updated);

    _transactions = updated;
    notifyListeners();
  }

  // =====================================
  // CUSTOMER MANAGEMENT
  // =====================================

  int get totalCustomers => _customers.length;

  Customer? getCustomerById(String id) {
    for (final customer in _customers) {
      if (customer.id == id) {
        return customer;
      }
    }

    return null;
  }

  List<Customer> searchCustomers(String query) {
    final search = query.trim().toLowerCase();

    if (search.isEmpty) {
      return customers;
    }

    return _customers.where((customer) {
      return customer.name
              .toLowerCase()
              .contains(search) ||
          customer.phone.contains(search);
    }).toList();
  }

  Future<void> addCustomer({
    required String name,
    String phone = '',
  }) async {
    if (name.trim().isEmpty) {
      throw ArgumentError('Customer name is required');
    }

    if (_udhaarSaving) {
      throw StateError('Another operation is in progress');
    }

    _udhaarSaving = true;

    try {
      final customer = Customer(
        id: const Uuid().v4(),
        name: name.trim(),
        phone: phone.trim(),
        createdAt: DateTime.now(),
      );

      final updated = [
        ..._customers,
        customer,
      ];

      updated.sort(
        (a, b) => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
      );

      await _database.saveCustomers(updated);

      _customers = updated;
      notifyListeners();
    } finally {
      _udhaarSaving = false;
    }
  }

  Future<void> updateCustomer({
    required String id,
    required String name,
    String phone = '',
  }) async {
    if (name.trim().isEmpty) {
      throw ArgumentError('Customer name is required');
    }

    if (getCustomerById(id) == null) {
      throw ArgumentError('Customer not found');
    }

    if (_udhaarSaving) {
      throw StateError('Another operation is in progress');
    }

    _udhaarSaving = true;

    try {
      final updated = _customers.map((customer) {
        if (customer.id == id) {
          return Customer(
            id: id,
            name: name.trim(),
            phone: phone.trim(),
            createdAt: customer.createdAt,
          );
        }

        return customer;
      }).toList();

      updated.sort(
        (a, b) => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
      );

      await _database.saveCustomers(updated);

      _customers = updated;
      notifyListeners();
    } finally {
      _udhaarSaving = false;
    }
  }

  // =====================================
  // UDHAAR CALCULATIONS
  // =====================================

  int _toPaise(double amount) {
    return (amount * 100).round();
  }

  List<UdhaarTransaction> getCustomerTransactions(
    String customerId,
  ) {
    return _udhaarTransactions
        .where((t) => t.customerId == customerId)
        .toList();
  }

  double getCustomerTotalCredit(String customerId) {
    final paise = getCustomerTransactions(customerId)
        .where(
          (t) => t.type == UdhaarTransactionType.credit,
        )
        .fold<int>(
          0,
          (sum, t) => sum + _toPaise(t.amount),
        );

    return paise / 100;
  }

  double getCustomerTotalRepayments(String customerId) {
    final paise = getCustomerTransactions(customerId)
        .where(
          (t) => t.type == UdhaarTransactionType.repayment,
        )
        .fold<int>(
          0,
          (sum, t) => sum + _toPaise(t.amount),
        );

    return paise / 100;
  }

  double getCustomerBalance(String customerId) {
    final paise = getCustomerTransactions(customerId)
        .fold<int>(0, (sum, t) {
      final amount = _toPaise(t.amount);

      return t.type == UdhaarTransactionType.credit
          ? sum + amount
          : sum - amount;
    });

    return paise / 100;
  }

  double get totalOutstandingUdhaar {
    final paise = _customers.fold<int>(
      0,
      (sum, customer) =>
          sum + _toPaise(getCustomerBalance(customer.id)),
    );

    return paise / 100;
  }

  int get customersWithPendingBalance {
    return _customers.where((customer) {
      return getCustomerBalance(customer.id) > 0;
    }).length;
  }

  double get recoveredToday {
    final paise = _udhaarTransactions
        .where((t) {
          return t.type ==
                  UdhaarTransactionType.repayment &&
              isToday(t.date);
        })
        .fold<int>(
          0,
          (sum, t) => sum + _toPaise(t.amount),
        );

    return paise / 100;
  }

  double get creditGivenToday {
    final paise = _udhaarTransactions
        .where((t) {
          return t.type ==
                  UdhaarTransactionType.credit &&
              isToday(t.date);
        })
        .fold<int>(
          0,
          (sum, t) => sum + _toPaise(t.amount),
        );

    return paise / 100;
  }

  DateTime? getCustomerLastActivity(String customerId) {
    final history = getCustomerTransactions(customerId);

    if (history.isEmpty) {
      return null;
    }

    return history.first.date;
  }

  // =====================================
  // RECORD CREDIT AND REPAYMENTS
  // =====================================

  Future<void> addUdhaarTransaction({
    required String customerId,
    required double amount,
    required UdhaarTransactionType type,
    String description = '',
  }) async {
    if (getCustomerById(customerId) == null) {
      throw ArgumentError('Customer not found');
    }

    if (!amount.isFinite ||
        amount <= 0 ||
        amount > 1000000000) {
      throw ArgumentError('Enter a valid amount');
    }

    final paise = _toPaise(amount);

    if (paise <= 0 ||
        (amount * 100 - paise).abs() > 0.00001) {
      throw ArgumentError(
        'Amount must have at most two decimal places',
      );
    }

    if (_udhaarSaving) {
      throw StateError('Another operation is in progress');
    }

    _udhaarSaving = true;

    try {
      if (type == UdhaarTransactionType.repayment) {
        final balance = _toPaise(
          getCustomerBalance(customerId),
        );

        if (paise > balance) {
          throw ArgumentError(
            'Repayment cannot exceed outstanding balance',
          );
        }
      }

      final transaction = UdhaarTransaction(
        id: const Uuid().v4(),
        customerId: customerId,
        amount: paise / 100,
        description: description.trim().isEmpty
            ? type == UdhaarTransactionType.credit
                ? 'Credit purchase'
                : 'Repayment received'
            : description.trim(),
        type: type,
        date: DateTime.now(),
      );

      final updated = [
        transaction,
        ..._udhaarTransactions,
      ];

      await _database.saveUdhaarTransactions(updated);

      _udhaarTransactions = updated;
      notifyListeners();
    } finally {
      _udhaarSaving = false;
    }
  }

  Future<void> addCredit({
    required String customerId,
    required double amount,
    String description = '',
  }) async {
    await addUdhaarTransaction(
      customerId: customerId,
      amount: amount,
      description: description,
      type: UdhaarTransactionType.credit,
    );
  }

  Future<void> recordRepayment({
    required String customerId,
    required double amount,
    String description = '',
  }) async {
    await addUdhaarTransaction(
      customerId: customerId,
      amount: amount,
      description: description,
      type: UdhaarTransactionType.repayment,
    );
  }
}
