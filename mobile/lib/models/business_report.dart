import 'report_period.dart';

class DailyReport {
  final DateTime date;
  final double sales;
  final double expenses;
  final double creditGiven;
  final double repayments;
  final int transactionCount;

  const DailyReport({
    required this.date,
    required this.sales,
    required this.expenses,
    required this.creditGiven,
    required this.repayments,
    required this.transactionCount,
  });

  double get ledgerSurplus => sales - expenses;
}

class BusinessReport {
  final ReportDateRange dateRange;

  final double totalSales;
  final double totalExpenses;

  final int transactionCount;
  final int salesCount;
  final int expenseCount;

  final double creditGiven;
  final double repaymentsReceived;

  final double outstandingUdhaar;
  final int pendingCustomers;
  final int totalCustomers;

  final int totalProducts;
  final int lowStockCount;
  final int outOfStockCount;

  final double inventoryValue;
  final double potentialRevenue;
  final double potentialGrossProfit;

  final int stockMovementCount;

  final List<DailyReport> dailyReports;

  const BusinessReport({
    required this.dateRange,
    required this.totalSales,
    required this.totalExpenses,
    required this.transactionCount,
    required this.salesCount,
    required this.expenseCount,
    required this.creditGiven,
    required this.repaymentsReceived,
    required this.outstandingUdhaar,
    required this.pendingCustomers,
    required this.totalCustomers,
    required this.totalProducts,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.inventoryValue,
    required this.potentialRevenue,
    required this.potentialGrossProfit,
    required this.stockMovementCount,
    required this.dailyReports,
  });

  double get ledgerSurplus => totalSales - totalExpenses;

  double get averageSale {
    if (salesCount == 0) return 0;

    return totalSales / salesCount;
  }

  double get averageExpense {
    if (expenseCount == 0) return 0;

    return totalExpenses / expenseCount;
  }

  double? get expenseToSalesRatio {
    if (totalSales <= 0) return null;

    return (totalExpenses / totalSales) * 100;
  }

  double? get ledgerSurplusMargin {
    if (totalSales <= 0) return null;

    return (ledgerSurplus / totalSales) * 100;
  }

  int get restockCount => lowStockCount + outOfStockCount;

  double? get inventoryGrossMargin {
    if (potentialRevenue <= 0) return null;

    return (potentialGrossProfit / potentialRevenue) * 100;
  }

  DailyReport? get bestSalesDay {
    if (dailyReports.isEmpty) return null;

    final best = dailyReports.reduce((a, b) => a.sales >= b.sales ? a : b);

    return best.sales > 0 ? best : null;
  }

  DailyReport? get highestExpenseDay {
    if (dailyReports.isEmpty) return null;

    final highest = dailyReports.reduce(
      (a, b) => a.expenses >= b.expenses ? a : b,
    );

    return highest.expenses > 0 ? highest : null;
  }
}
