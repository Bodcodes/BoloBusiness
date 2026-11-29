import '../widgets/report_export_button.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';

import '../models/business_report.dart';
import '../models/business_insight.dart';
import '../models/report_period.dart';
import '../models/report_comparison.dart';

import '../providers/reports_provider.dart';

import '../widgets/report_chart.dart';
import '../widgets/report_summary_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static final currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final dateFormat = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final reports = context.watch<ReportsProvider>();

    final report = reports.report;

    if (reports.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (reports.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.red),
              const SizedBox(height: 16),
              Text(reports.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: reports.refreshReport,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (report == null) {
      return const Center(child: Text('No report available'));
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          reports.refreshReport();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          children: [
            const Text(
              'Business Reports',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Understand your business performance.',
              style: TextStyle(color: AppColors.textLight),
            ),
            const SizedBox(height: 24),

            buildPeriodSelector(context, reports, report),
            const SizedBox(height: 16),

            ReportExportButton(report: report),

            const SizedBox(height: 20),

            buildSurplusCard(report),

            const SizedBox(height: 16),

            buildFinancialSummary(report),

            const SizedBox(height: 24),

            ReportChart(
              points: reports.chartPoints,
              grouping: reports.chartGrouping,
            ),

            const SizedBox(height: 24),

            if (reports.comparison != null) ...[
              buildComparison(reports.comparison!),
              const SizedBox(height: 24),
            ],

            buildTransactionAnalysis(report),

            const SizedBox(height: 24),

            buildUdhaarAnalysis(report),

            const SizedBox(height: 24),

            buildInventoryAnalysis(report),

            const SizedBox(height: 24),

            buildInsights(reports.insights),

            const SizedBox(height: 20),

            const Text(
              'Reports are based on recorded business data. '
              'Ledger surplus is not necessarily net profit. '
              'Inventory and outstanding Udhaar values '
              'represent current balances.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // REPORT PERIOD SELECTOR
  // =====================================

  Widget buildPeriodSelector(
    BuildContext context,
    ReportsProvider reports,
    BusinessReport report,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reporting Period',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ReportPeriod>(
            key: ValueKey(reports.selectedPeriod),
            initialValue: reports.selectedPeriod,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.calendar_today_outlined),
              border: OutlineInputBorder(),
            ),
            items: ReportPeriod.values.map((period) {
              return DropdownMenuItem(value: period, child: Text(period.label));
            }).toList(),
            onChanged: (period) async {
              if (period == null) return;

              if (period == ReportPeriod.custom) {
                await selectCustomRange(context, reports);
              } else {
                reports.setPeriod(period);
              }
            },
          ),
          const SizedBox(height: 12),
          Text(
            reports.selectedPeriod == ReportPeriod.allTime
                ? 'All recorded activity through '
                      '${dateFormat.format(report.dateRange.endDate)}'
                : '${dateFormat.format(report.dateRange.start)}'
                      ' – '
                      '${dateFormat.format(report.dateRange.endDate)}',
            style: const TextStyle(color: AppColors.textLight, fontSize: 12),
          ),
          if (reports.selectedPeriod == ReportPeriod.custom)
            TextButton.icon(
              onPressed: () {
                selectCustomRange(context, reports);
              },
              icon: const Icon(Icons.edit_calendar),
              label: const Text('Change Dates'),
            ),
        ],
      ),
    );
  }

  Future<void> selectCustomRange(
    BuildContext context,
    ReportsProvider reports,
  ) async {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: DateTimeRange(
        start: reports.customStart ?? DateTime(today.year, today.month, 1),
        end: reports.customEnd ?? today,
      ),
      helpText: 'Select Reporting Period',
    );

    if (!context.mounted) return;

    if (range != null) {
      reports.setCustomRange(start: range.start, end: range.end);
    } else {
      reports.refreshReport();
    }
  }

  // =====================================
  // LEDGER SURPLUS
  // =====================================

  Widget buildSurplusCard(BusinessReport report) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
              ),
              SizedBox(width: 8),
              Text(
                'Ledger Surplus',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              currency.format(report.ledgerSurplus),
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: report.ledgerSurplus >= 0
                    ? const Color(0xFF86EFAC)
                    : const Color(0xFFFCA5A5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Recorded sales minus expenses',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Text(
            '${report.transactionCount} ledger transactions',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // FINANCIAL SUMMARY
  // =====================================

  Widget buildFinancialSummary(BusinessReport report) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      mainAxisExtent: 155,
      children: [
        ReportSummaryCard(
          title: 'Total Sales',
          value: currency.format(report.totalSales),
          icon: Icons.trending_up,
          color: AppColors.green,
          subtitle: '${report.salesCount} sales',
        ),
        ReportSummaryCard(
          title: 'Total Expenses',
          value: currency.format(report.totalExpenses),
          icon: Icons.payments_outlined,
          color: AppColors.red,
          subtitle: '${report.expenseCount} expenses',
        ),
        ReportSummaryCard(
          title: 'Credit Given',
          value: currency.format(report.creditGiven),
          icon: Icons.people_outline,
          color: AppColors.orange,
        ),
        ReportSummaryCard(
          title: 'Udhaar Recovered',
          value: currency.format(report.repaymentsReceived),
          icon: Icons.account_balance_wallet_outlined,
          color: AppColors.green,
        ),
      ],
    );
  }

  // =====================================
  // PERFORMANCE COMPARISON
  // =====================================

  Widget buildComparison(ReportComparison comparison) {
    return buildSection(
      title: 'Performance Comparison',
      icon: Icons.compare_arrows,
      children: [
        Text(
          'Compared with '
          '${dateFormat.format(comparison.previous.dateRange.start)}'
          ' – '
          '${dateFormat.format(comparison.previous.dateRange.endDate)}',
          style: const TextStyle(color: AppColors.textLight, fontSize: 12),
        ),
        const SizedBox(height: 16),
        buildGrowthRow('Sales', comparison.salesGrowth),
        const Divider(),
        buildGrowthRow(
          'Expenses',
          comparison.expenseGrowth,
          reverseColors: true,
        ),
        const Divider(),
        buildGrowthRow('Ledger surplus', comparison.surplusGrowth),
        const Divider(),
        buildGrowthRow('Udhaar repayments', comparison.repaymentGrowth),
        const Divider(),
        buildGrowthRow(
          'Transaction count',
          comparison.transactionGrowth,
          neutral: true,
        ),
        const SizedBox(height: 12),
        const Text(
          'N/A means a percentage comparison '
          'cannot be calculated from a zero baseline.',
          style: TextStyle(fontSize: 11, color: AppColors.textLight),
        ),
      ],
    );
  }

  Widget buildGrowthRow(
    String label,
    double? growth, {
    bool reverseColors = false,
    bool neutral = false,
  }) {
    Color color = AppColors.textLight;

    if (growth != null && growth != 0 && !neutral) {
      final favorable = reverseColors ? growth < 0 : growth > 0;

      color = favorable ? AppColors.green : AppColors.red;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Icon(
            growth == null || growth == 0
                ? Icons.remove
                : growth > 0
                ? Icons.trending_up
                : Icons.trending_down,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            growth == null
                ? 'N/A'
                : '${growth > 0 ? "+" : ""}'
                      '${growth.toStringAsFixed(1)}%',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // =====================================
  // TRANSACTION ANALYSIS
  // =====================================

  Widget buildTransactionAnalysis(BusinessReport report) {
    final bestDay = report.bestSalesDay;

    final highestExpenseDay = report.highestExpenseDay;

    return buildSection(
      title: 'Transaction Analysis',
      icon: Icons.receipt_long_outlined,
      children: [
        buildMetricRow(
          'Total transactions',
          report.transactionCount.toString(),
        ),
        buildMetricRow('Number of sales', report.salesCount.toString()),
        buildMetricRow('Number of expenses', report.expenseCount.toString()),
        buildMetricRow('Average sale', currency.format(report.averageSale)),
        buildMetricRow(
          'Average expense',
          currency.format(report.averageExpense),
        ),
        buildMetricRow(
          'Expense-to-sales ratio',
          report.expenseToSalesRatio == null
              ? 'N/A'
              : '${report.expenseToSalesRatio!.toStringAsFixed(1)}%',
        ),
        buildMetricRow(
          'Ledger surplus margin',
          report.ledgerSurplusMargin == null
              ? 'N/A'
              : '${report.ledgerSurplusMargin!.toStringAsFixed(1)}%',
        ),
        const Divider(),
        buildMetricRow(
          'Best sales day',
          bestDay == null ? 'N/A' : dateFormat.format(bestDay.date),
        ),
        if (bestDay != null)
          buildMetricRow(
            'Highest daily sales',
            currency.format(bestDay.sales),
            color: AppColors.green,
          ),
        buildMetricRow(
          'Highest expense day',
          highestExpenseDay == null
              ? 'N/A'
              : dateFormat.format(highestExpenseDay.date),
        ),
        if (highestExpenseDay != null)
          buildMetricRow(
            'Highest daily expenses',
            currency.format(highestExpenseDay.expenses),
            color: AppColors.red,
          ),
      ],
    );
  }

  // =====================================
  // UDHAAR ANALYSIS
  // =====================================

  Widget buildUdhaarAnalysis(BusinessReport report) {
    return buildSection(
      title: 'Udhaar Analysis',
      icon: Icons.people_outline,
      children: [
        const Text(
          'Selected period',
          style: TextStyle(color: AppColors.textLight, fontSize: 12),
        ),
        buildMetricRow(
          'Credit given',
          currency.format(report.creditGiven),
          color: AppColors.orange,
        ),
        buildMetricRow(
          'Repayments received',
          currency.format(report.repaymentsReceived),
          color: AppColors.green,
        ),
        buildMetricRow(
          'Net credit movement',
          currency.format(report.creditGiven - report.repaymentsReceived),
        ),
        const Divider(),
        const Text(
          'Current customer balances',
          style: TextStyle(color: AppColors.textLight, fontSize: 12),
        ),
        buildMetricRow('Total customers', report.totalCustomers.toString()),
        buildMetricRow(
          'Customers with pending credit',
          report.pendingCustomers.toString(),
        ),
        buildMetricRow(
          'Outstanding Udhaar',
          currency.format(report.outstandingUdhaar),
          color: AppColors.red,
        ),
      ],
    );
  }

  // =====================================
  // INVENTORY ANALYSIS
  // =====================================

  Widget buildInventoryAnalysis(BusinessReport report) {
    return buildSection(
      title: 'Inventory Analysis',
      icon: Icons.inventory_2_outlined,
      children: [
        const Text(
          'Current inventory snapshot',
          style: TextStyle(color: AppColors.textLight, fontSize: 12),
        ),
        buildMetricRow('Total products', report.totalProducts.toString()),
        buildMetricRow(
          'Low-stock products',
          report.lowStockCount.toString(),
          color: AppColors.orange,
        ),
        buildMetricRow(
          'Out-of-stock products',
          report.outOfStockCount.toString(),
          color: AppColors.red,
        ),
        buildMetricRow(
          'Products needing restock',
          report.restockCount.toString(),
        ),
        const Divider(),
        buildMetricRow(
          'Estimated inventory cost',
          currency.format(report.inventoryValue),
        ),
        buildMetricRow(
          'Potential revenue',
          currency.format(report.potentialRevenue),
          color: AppColors.green,
        ),
        buildMetricRow(
          'Potential gross profit',
          currency.format(report.potentialGrossProfit),
          color: report.potentialGrossProfit >= 0
              ? AppColors.green
              : AppColors.red,
        ),
        buildMetricRow(
          'Estimated gross margin',
          report.inventoryGrossMargin == null
              ? 'N/A'
              : '${report.inventoryGrossMargin!.toStringAsFixed(1)}%',
        ),
        const Divider(),
        buildMetricRow(
          'Stock movements in selected period',
          report.stockMovementCount.toString(),
        ),
      ],
    );
  }

  // =====================================
  // AUTOMATED BUSINESS INSIGHTS
  // =====================================

  Widget buildInsights(List<BusinessInsight> insights) {
    return buildSection(
      title: 'Business Insights',
      icon: Icons.lightbulb_outline,
      children: [
        const Text(
          'Automatically generated from your records.',
          style: TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
        const SizedBox(height: 16),
        if (insights.isEmpty)
          const Text('No insights available yet.')
        else
          ...insights.map(buildInsightCard),
      ],
    );
  }

  Widget buildInsightCard(BusinessInsight insight) {
    Color color;
    IconData icon;

    switch (insight.type) {
      case InsightType.critical:
        color = AppColors.red;
        icon = Icons.error_outline;
        break;

      case InsightType.warning:
        color = AppColors.orange;
        icon = Icons.warning_amber_rounded;
        break;

      case InsightType.positive:
        color = AppColors.green;
        icon = Icons.check_circle_outline;
        break;

      case InsightType.information:
        color = AppColors.navy;
        icon = Icons.info_outline;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  insight.description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // REUSABLE SECTION CONTAINER
  // =====================================

  Widget buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.green),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget buildMetricRow(
    String label,
    String value, {
    Color color = AppColors.navy,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textLight, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
