import 'business_report.dart';

class ReportComparison {
  final BusinessReport current;
  final BusinessReport previous;

  const ReportComparison({required this.current, required this.previous});

  double? calculateChange(double currentValue, double previousValue) {
    if (previousValue == 0) {
      return currentValue == 0 ? 0 : null;
    }

    return ((currentValue - previousValue) / previousValue.abs()) * 100;
  }

  double? get salesGrowth =>
      calculateChange(current.totalSales, previous.totalSales);

  double? get expenseGrowth =>
      calculateChange(current.totalExpenses, previous.totalExpenses);

  double? get surplusGrowth =>
      calculateChange(current.ledgerSurplus, previous.ledgerSurplus);

  double? get creditGrowth =>
      calculateChange(current.creditGiven, previous.creditGiven);

  double? get repaymentGrowth =>
      calculateChange(current.repaymentsReceived, previous.repaymentsReceived);

  double? get transactionGrowth => calculateChange(
    current.transactionCount.toDouble(),
    previous.transactionCount.toDouble(),
  );

  double get salesDifference => current.totalSales - previous.totalSales;

  double get expenseDifference =>
      current.totalExpenses - previous.totalExpenses;

  double get surplusDifference =>
      current.ledgerSurplus - previous.ledgerSurplus;

  double get repaymentDifference =>
      current.repaymentsReceived - previous.repaymentsReceived;
}
