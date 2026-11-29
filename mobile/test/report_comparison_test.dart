import 'package:flutter_test/flutter_test.dart';

import 'package:bolobusiness/models/business_report.dart';
import 'package:bolobusiness/models/report_period.dart';
import 'package:bolobusiness/models/report_comparison.dart';

BusinessReport createReport({double sales = 0, double expenses = 0}) {
  return BusinessReport(
    dateRange: ReportDateRange.fromPeriod(ReportPeriod.today),
    totalSales: sales,
    totalExpenses: expenses,
    transactionCount: 0,
    salesCount: 0,
    expenseCount: 0,
    creditGiven: 0,
    repaymentsReceived: 0,
    outstandingUdhaar: 0,
    pendingCustomers: 0,
    totalCustomers: 0,
    totalProducts: 0,
    lowStockCount: 0,
    outOfStockCount: 0,
    inventoryValue: 0,
    potentialRevenue: 0,
    potentialGrossProfit: 0,
    stockMovementCount: 0,
    dailyReports: const [],
  );
}

void main() {
  group('Report comparison tests', () {
    test('Positive sales growth', () {
      final comparison = ReportComparison(
        current: createReport(sales: 12000),
        previous: createReport(sales: 10000),
      );

      expect(comparison.salesGrowth, 20);
    });

    test('Negative sales growth', () {
      final comparison = ReportComparison(
        current: createReport(sales: 8000),
        previous: createReport(sales: 10000),
      );

      expect(comparison.salesGrowth, -20);
    });

    test('Zero baseline returns null', () {
      final comparison = ReportComparison(
        current: createReport(sales: 5000),
        previous: createReport(sales: 0),
      );

      expect(comparison.salesGrowth, isNull);
    });

    test('Both periods zero returns zero growth', () {
      final comparison = ReportComparison(
        current: createReport(),
        previous: createReport(),
      );

      expect(comparison.salesGrowth, 0);
    });

    test('Expense growth is calculated correctly', () {
      final comparison = ReportComparison(
        current: createReport(expenses: 1500),
        previous: createReport(expenses: 1000),
      );

      expect(comparison.expenseGrowth, 50);
    });

    test('Negative surplus improvement is supported', () {
      final comparison = ReportComparison(
        current: createReport(sales: 1000, expenses: 1500),
        previous: createReport(sales: 1000, expenses: 2000),
      );

      expect(comparison.surplusGrowth, 50);
      expect(comparison.surplusDifference, 500);
    });
  });
}
