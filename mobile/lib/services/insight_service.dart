import 'package:intl/intl.dart';

import '../models/business_insight.dart';
import '../models/business_report.dart';
import '../models/report_comparison.dart';

class InsightService {
  final currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  List<BusinessInsight> generateInsights({
    required BusinessReport report,
    ReportComparison? comparison,
  }) {
    final insights = <BusinessInsight>[];

    // FINANCIAL PERFORMANCE

    if (report.transactionCount == 0) {
      insights.add(
        const BusinessInsight(
          title: 'No ledger activity',
          description:
              'No sales or expenses have been recorded '
              'during this period.',
          type: InsightType.information,
          category: InsightCategory.general,
        ),
      );
    } else if (report.ledgerSurplus > 0) {
      insights.add(
        BusinessInsight(
          title: 'Positive ledger surplus',
          description:
              'Your recorded sales exceed expenses by '
              '${currency.format(report.ledgerSurplus)} '
              'during this period.',
          type: InsightType.positive,
          category: InsightCategory.performance,
        ),
      );
    } else if (report.ledgerSurplus < 0) {
      insights.add(
        BusinessInsight(
          title: 'Expenses exceed sales',
          description:
              'Your recorded expenses exceed sales by '
              '${currency.format(report.ledgerSurplus.abs())}. '
              'Review your expenses and sales records.',
          type: InsightType.warning,
          category: InsightCategory.performance,
        ),
      );
    } else {
      insights.add(
        const BusinessInsight(
          title: 'Sales and expenses are equal',
          description:
              'Your recorded sales and expenses '
              'are balanced during this period.',
          type: InsightType.information,
          category: InsightCategory.performance,
        ),
      );
    }

    // SALES GROWTH

    if (comparison != null) {
      final growth = comparison.salesGrowth;

      if (growth != null && growth > 0) {
        insights.add(
          BusinessInsight(
            title: 'Sales are growing',
            description:
                'Recorded sales increased by '
                '${growth.toStringAsFixed(1)}% '
                'compared with the previous period.',
            type: InsightType.positive,
            category: InsightCategory.sales,
          ),
        );
      } else if (growth != null && growth < 0) {
        insights.add(
          BusinessInsight(
            title: 'Sales have decreased',
            description:
                'Recorded sales decreased by '
                '${growth.abs().toStringAsFixed(1)}% '
                'compared with the previous period.',
            type: InsightType.warning,
            category: InsightCategory.sales,
          ),
        );
      } else if (growth == null && report.totalSales > 0) {
        insights.add(
          const BusinessInsight(
            title: 'New sales activity',
            description:
                'Sales were recorded during this period, '
                'while the previous period had no sales.',
            type: InsightType.positive,
            category: InsightCategory.sales,
          ),
        );
      }

      // EXPENSE COMPARISON

      final expenseGrowth = comparison.expenseGrowth;

      if (expenseGrowth != null && expenseGrowth > 20) {
        insights.add(
          BusinessInsight(
            title: 'Expenses have increased',
            description:
                'Recorded expenses increased by '
                '${expenseGrowth.toStringAsFixed(1)}% '
                'compared with the previous period. '
                'Check whether this reflects planned purchases '
                'or additional operating costs.',
            type: InsightType.warning,
            category: InsightCategory.expenses,
          ),
        );
      }

      if (expenseGrowth != null && expenseGrowth < 0) {
        insights.add(
          BusinessInsight(
            title: 'Lower recorded expenses',
            description:
                'Recorded expenses decreased by '
                '${expenseGrowth.abs().toStringAsFixed(1)}% '
                'compared with the previous period.',
            type: InsightType.information,
            category: InsightCategory.expenses,
          ),
        );
      }
    }

    // EXPENSE-TO-SALES RATIO

    final expenseRatio = report.expenseToSalesRatio;

    if (expenseRatio != null) {
      insights.add(
        BusinessInsight(
          title: 'Expense-to-sales ratio',
          description:
              'Recorded expenses represent '
              '${expenseRatio.toStringAsFixed(1)}% '
              'of recorded sales during this period.',
          type: expenseRatio > 100
              ? InsightType.warning
              : InsightType.information,
          category: InsightCategory.expenses,
        ),
      );
    }

    // BEST SALES DAY

    final bestDay = report.bestSalesDay;

    if (bestDay != null) {
      insights.add(
        BusinessInsight(
          title: 'Best sales day',
          description:
              '${DateFormat("EEEE, dd MMM").format(bestDay.date)} '
              'recorded the highest sales of '
              '${currency.format(bestDay.sales)}.',
          type: InsightType.information,
          category: InsightCategory.sales,
        ),
      );
    }

    // UDHAAR ANALYSIS

    if (report.outstandingUdhaar > 0) {
      insights.add(
        BusinessInsight(
          title: 'Outstanding customer credit',
          description:
              '${currency.format(report.outstandingUdhaar)} '
              'is currently outstanding across '
              '${report.pendingCustomers} customers.',
          type: InsightType.warning,
          category: InsightCategory.udhaar,
        ),
      );
    }

    if (report.repaymentsReceived > 0) {
      insights.add(
        BusinessInsight(
          title: 'Udhaar recovered',
          description:
              '${currency.format(report.repaymentsReceived)} '
              'in customer repayments was recorded '
              'during this period.',
          type: InsightType.positive,
          category: InsightCategory.udhaar,
        ),
      );
    }

    if (report.creditGiven > report.repaymentsReceived) {
      final difference = report.creditGiven - report.repaymentsReceived;

      insights.add(
        BusinessInsight(
          title: 'Customer credit increased',
          description:
              'New credit exceeded repayments by '
              '${currency.format(difference)} '
              'during this period.',
          type: InsightType.information,
          category: InsightCategory.udhaar,
        ),
      );
    }

    // INVENTORY ANALYSIS

    if (report.outOfStockCount > 0) {
      insights.add(
        BusinessInsight(
          title: 'Out-of-stock products',
          description:
              '${report.outOfStockCount} products '
              'are currently out of stock. '
              'Review their restocking requirements.',
          type: InsightType.critical,
          category: InsightCategory.inventory,
        ),
      );
    }

    if (report.lowStockCount > 0) {
      insights.add(
        BusinessInsight(
          title: 'Low-stock warning',
          description:
              '${report.lowStockCount} products '
              'have reached their low-stock thresholds.',
          type: InsightType.warning,
          category: InsightCategory.inventory,
        ),
      );
    }

    if (report.totalProducts > 0 && report.restockCount == 0) {
      insights.add(
        const BusinessInsight(
          title: 'Stock levels are healthy',
          description:
              'All products are currently above '
              'their configured low-stock thresholds.',
          type: InsightType.positive,
          category: InsightCategory.inventory,
        ),
      );
    }

    if (report.inventoryValue > 0) {
      insights.add(
        BusinessInsight(
          title: 'Current inventory valuation',
          description:
              'Your available inventory has an estimated '
              'purchase cost of '
              '${currency.format(report.inventoryValue)}.',
          type: InsightType.information,
          category: InsightCategory.inventory,
        ),
      );
    }

    if (report.potentialGrossProfit != 0) {
      insights.add(
        BusinessInsight(
          title: 'Estimated inventory gross profit',
          description:
              'Selling all current stock at its configured '
              'selling prices would produce an estimated '
              'gross profit of '
              '${currency.format(report.potentialGrossProfit)} '
              'before other business expenses.',
          type: report.potentialGrossProfit > 0
              ? InsightType.information
              : InsightType.warning,
          category: InsightCategory.inventory,
        ),
      );
    }

    // PRIORITIZE IMPORTANT INSIGHTS

    int priority(InsightType type) {
      switch (type) {
        case InsightType.critical:
          return 0;

        case InsightType.warning:
          return 1;

        case InsightType.positive:
          return 2;

        case InsightType.information:
          return 3;
      }
    }

    insights.sort((a, b) => priority(a.type).compareTo(priority(b.type)));

    return List.unmodifiable(insights);
  }
}
