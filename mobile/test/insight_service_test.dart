import 'package:flutter_test/flutter_test.dart';

import 'package:bolobusiness/models/business_report.dart';
import 'package:bolobusiness/models/business_insight.dart';
import 'package:bolobusiness/models/report_period.dart';

import 'package:bolobusiness/services/insight_service.dart';

BusinessReport createReport({
  double sales = 0,
  double expenses = 0,
  double outstanding = 0,
  int lowStock = 0,
  int outOfStock = 0,
  int transactionCount = 0,
}) {
  return BusinessReport(
    dateRange: ReportDateRange.fromPeriod(ReportPeriod.today),
    totalSales: sales,
    totalExpenses: expenses,
    transactionCount: transactionCount,
    salesCount: sales > 0 ? 1 : 0,
    expenseCount: expenses > 0 ? 1 : 0,
    creditGiven: 0,
    repaymentsReceived: 0,
    outstandingUdhaar: outstanding,
    pendingCustomers: outstanding > 0 ? 1 : 0,
    totalCustomers: outstanding > 0 ? 1 : 0,
    totalProducts: lowStock + outOfStock,
    lowStockCount: lowStock,
    outOfStockCount: outOfStock,
    inventoryValue: 0,
    potentialRevenue: 0,
    potentialGrossProfit: 0,
    stockMovementCount: 0,
    dailyReports: const [],
  );
}

void main() {
  final service = InsightService();

  group('Business insight tests', () {
    test('Empty ledger generates information', () {
      final insights = service.generateInsights(report: createReport());

      expect(
        insights.any((item) => item.title == 'No ledger activity'),
        isTrue,
      );
    });

    test('Positive surplus generates positive insight', () {
      final insights = service.generateInsights(
        report: createReport(sales: 5000, expenses: 1000, transactionCount: 2),
      );

      expect(
        insights.any(
          (item) =>
              item.type == InsightType.positive &&
              item.title == 'Positive ledger surplus',
        ),
        isTrue,
      );
    });

    test('Excess expenses generate warning', () {
      final insights = service.generateInsights(
        report: createReport(sales: 1000, expenses: 2000, transactionCount: 2),
      );

      expect(
        insights.any((item) => item.title == 'Expenses exceed sales'),
        isTrue,
      );
    });

    test('Outstanding credit generates insight', () {
      final insights = service.generateInsights(
        report: createReport(outstanding: 5000),
      );

      expect(
        insights.any((item) => item.category == InsightCategory.udhaar),
        isTrue,
      );
    });

    test('Out-of-stock warning has highest priority', () {
      final insights = service.generateInsights(
        report: createReport(outOfStock: 2, lowStock: 3, outstanding: 5000),
      );

      expect(insights.first.type, InsightType.critical);

      expect(insights.first.title, 'Out-of-stock products');
    });

    test('Low-stock warning is generated', () {
      final insights = service.generateInsights(
        report: createReport(lowStock: 3),
      );

      expect(insights.any((item) => item.title == 'Low-stock warning'), isTrue);
    });
  });
}
