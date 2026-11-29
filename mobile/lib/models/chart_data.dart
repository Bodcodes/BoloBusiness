enum ChartGrouping { daily, weekly, monthly }

class ReportChartPoint {
  final DateTime date;
  final String label;

  final double sales;
  final double expenses;
  final double creditGiven;
  final double repayments;

  final int transactionCount;

  const ReportChartPoint({
    required this.date,
    required this.label,
    required this.sales,
    required this.expenses,
    required this.creditGiven,
    required this.repayments,
    required this.transactionCount,
  });

  double get ledgerSurplus => sales - expenses;
}
