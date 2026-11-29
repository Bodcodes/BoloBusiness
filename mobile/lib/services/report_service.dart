import '../models/business_report.dart';
import '../models/report_period.dart';
import '../models/transaction.dart';
import '../models/udhaar_transaction.dart';

import '../providers/business_provider.dart';
import '../providers/inventory_provider.dart';

class ReportService {
  int _toPaise(double amount) {
    return (amount * 100).round();
  }

  String _dateKey(DateTime date) {
    final local = date.toLocal();

    return '${local.year}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  BusinessReport generateReport({
    required BusinessProvider business,
    required InventoryProvider inventory,
    required ReportDateRange dateRange,
  }) {
    final transactions = business.transactions
        .where((transaction) => dateRange.contains(transaction.date))
        .toList();

    final udhaarTransactions = business.udhaarTransactions
        .where((transaction) => dateRange.contains(transaction.date))
        .toList();

    final stockTransactions = inventory.stockTransactions
        .where((transaction) => dateRange.contains(transaction.date))
        .toList();

    int salesPaise = 0;
    int expensesPaise = 0;
    int creditPaise = 0;
    int repaymentPaise = 0;

    int salesCount = 0;
    int expenseCount = 0;

    final Map<String, _DailyAccumulator> dailyData = {};

    _DailyAccumulator getDay(DateTime date) {
      final local = date.toLocal();

      return dailyData.putIfAbsent(
        _dateKey(local),
        () => _DailyAccumulator(
          date: DateTime(local.year, local.month, local.day),
        ),
      );
    }

    // PROCESS LEDGER TRANSACTIONS

    for (final transaction in transactions) {
      final amount = _toPaise(transaction.amount);
      final day = getDay(transaction.date);

      day.transactionCount++;

      if (transaction.type == TransactionType.sale) {
        salesPaise += amount;
        salesCount++;
        day.salesPaise += amount;
      } else {
        expensesPaise += amount;
        expenseCount++;
        day.expensesPaise += amount;
      }
    }

    // PROCESS UDHAAR TRANSACTIONS

    for (final transaction in udhaarTransactions) {
      final amount = _toPaise(transaction.amount);
      final day = getDay(transaction.date);

      if (transaction.type == UdhaarTransactionType.credit) {
        creditPaise += amount;
        day.creditPaise += amount;
      } else {
        repaymentPaise += amount;
        day.repaymentPaise += amount;
      }
    }

    // GENERATE DAILY REPORTS

    final dailyReports = dailyData.values
        .map(
          (day) => DailyReport(
            date: day.date,
            sales: day.salesPaise / 100,
            expenses: day.expensesPaise / 100,
            creditGiven: day.creditPaise / 100,
            repayments: day.repaymentPaise / 100,
            transactionCount: day.transactionCount,
          ),
        )
        .toList();

    dailyReports.sort((a, b) => a.date.compareTo(b.date));

    // RETURN COMPLETE REPORT

    return BusinessReport(
      dateRange: dateRange,

      totalSales: salesPaise / 100,
      totalExpenses: expensesPaise / 100,

      transactionCount: transactions.length,
      salesCount: salesCount,
      expenseCount: expenseCount,

      creditGiven: creditPaise / 100,
      repaymentsReceived: repaymentPaise / 100,

      outstandingUdhaar: business.totalOutstandingUdhaar,

      pendingCustomers: business.customersWithPendingBalance,

      totalCustomers: business.totalCustomers,

      totalProducts: inventory.totalProducts,
      lowStockCount: inventory.lowStockCount,
      outOfStockCount: inventory.outOfStockCount,

      inventoryValue: inventory.totalInventoryValue,

      potentialRevenue: inventory.totalPotentialRevenue,

      potentialGrossProfit: inventory.totalPotentialProfit,

      stockMovementCount: stockTransactions.length,

      dailyReports: List.unmodifiable(dailyReports),
    );
  }
}

class _DailyAccumulator {
  final DateTime date;

  int salesPaise = 0;
  int expensesPaise = 0;
  int creditPaise = 0;
  int repaymentPaise = 0;
  int transactionCount = 0;

  _DailyAccumulator({required this.date});
}
