import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:intl/intl.dart';

import '../models/business_report.dart';
import '../models/report_export_type.dart';
import '../providers/inventory_provider.dart';

class ReportExportService {
  final dateFormat = DateFormat('yyyy-MM-dd');

  String money(double amount) {
    return amount.toStringAsFixed(2);
  }

  String percentage(double? value) {
    return value == null ? 'N/A' : value.toStringAsFixed(2);
  }

  // SAFE CSV ENCODING

  String encodeCell(Object? value) {
    if (value == null) return '';

    if (value is num) {
      return value.toString();
    }

    String text = value.toString();

    final trimmed = text.trimLeft();

    if (RegExp(r'^[=+\-@]').hasMatch(trimmed) ||
        text.startsWith('\t') ||
        text.startsWith('\r') ||
        text.startsWith('\n')) {
      text = "'$text";
    }

    return '"${text.replaceAll('"', '""')}"';
  }

  String encodeRows(List<List<Object?>> rows) {
    return rows.map((row) => row.map(encodeCell).join(',')).join('\r\n');
  }

  // GENERATE REPORT

  String generateCsv({
    required BusinessReport report,
    required InventoryProvider inventory,
    required ReportExportType type,
  }) {
    final rows = <List<Object?>>[
      ['BoloBusiness', type.label],
      ['Generated', DateTime.now().toIso8601String()],
      ['Period start', dateFormat.format(report.dateRange.start)],
      ['Period end', dateFormat.format(report.dateRange.endDate)],
      ['Currency', 'INR'],
      [],
    ];

    if (type == ReportExportType.complete ||
        type == ReportExportType.financial) {
      rows.addAll(financialRows(report));
      rows.add([]);
    }

    if (type == ReportExportType.complete || type == ReportExportType.udhaar) {
      rows.addAll(udhaarRows(report));
      rows.add([]);
    }

    if (type == ReportExportType.complete ||
        type == ReportExportType.inventory) {
      rows.addAll(inventoryRows(report, inventory));
      rows.add([]);
    }

    if (type == ReportExportType.complete ||
        type == ReportExportType.financial ||
        type == ReportExportType.udhaar) {
      rows.addAll(dailyRows(report, type));
      rows.add([]);
    }

    rows.addAll([
      ['REPORT NOTES'],
      ['Ledger surplus is not necessarily net profit.'],
      ['Inventory and outstanding Udhaar are current balances.'],
      ['Reports reflect recorded business data only.'],
      ['Inventory values are estimates using configured prices.'],
    ]);

    return encodeRows(rows);
  }

  // FINANCIAL REPORT

  List<List<Object?>> financialRows(BusinessReport report) {
    return [
      ['FINANCIAL SUMMARY'],
      ['Metric', 'Value'],

      ['Total sales', report.totalSales],
      ['Total expenses', report.totalExpenses],
      ['Ledger surplus', report.ledgerSurplus],

      ['Total transactions', report.transactionCount],
      ['Sales count', report.salesCount],
      ['Expense count', report.expenseCount],

      ['Average sale', report.averageSale],
      ['Average expense', report.averageExpense],

      ['Expense-to-sales ratio (%)', report.expenseToSalesRatio ?? 'N/A'],

      ['Ledger surplus margin (%)', report.ledgerSurplusMargin ?? 'N/A'],

      [
        'Best sales day',
        report.bestSalesDay == null
            ? 'N/A'
            : dateFormat.format(report.bestSalesDay!.date),
      ],

      ['Highest daily sales', report.bestSalesDay?.sales ?? 0],
    ];
  }

  // UDHAAR REPORT

  List<List<Object?>> udhaarRows(BusinessReport report) {
    return [
      ['UDHAAR SUMMARY'],
      ['Metric', 'Value'],

      ['Credit given in period', report.creditGiven],

      ['Repayments in period', report.repaymentsReceived],

      ['Net credit movement', report.creditGiven - report.repaymentsReceived],

      ['Current total customers', report.totalCustomers],

      ['Current pending customers', report.pendingCustomers],

      ['Current outstanding Udhaar', report.outstandingUdhaar],
    ];
  }

  // INVENTORY REPORT

  List<List<Object?>> inventoryRows(
    BusinessReport report,
    InventoryProvider inventory,
  ) {
    final rows = <List<Object?>>[
      ['CURRENT INVENTORY SUMMARY'],
      ['Metric', 'Value'],

      ['Total products', report.totalProducts],
      ['Low-stock products', report.lowStockCount],
      ['Out-of-stock products', report.outOfStockCount],
      ['Products needing restock', report.restockCount],

      ['Estimated inventory cost', report.inventoryValue],
      ['Potential revenue', report.potentialRevenue],

      ['Potential gross profit', report.potentialGrossProfit],

      ['Estimated gross margin (%)', report.inventoryGrossMargin ?? 'N/A'],

      ['Stock movements in period', report.stockMovementCount],

      [],

      ['PRODUCT DETAILS'],

      [
        'Product',
        'Category',
        'Unit',
        'Quantity',
        'Purchase price',
        'Selling price',
        'Low-stock threshold',
        'Stock status',
        'Inventory value',
        'Potential revenue',
        'Potential gross profit',
      ],
    ];

    for (final product in inventory.products) {
      rows.add([
        product.name,
        product.category,
        product.unit,
        product.quantity,
        product.purchasePrice,
        product.sellingPrice,
        product.lowStockThreshold,
        product.stockStatus,
        product.inventoryValue,
        product.potentialRevenue,
        product.potentialProfit,
      ]);
    }

    return rows;
  }

  // DAILY ACTIVITY

  List<List<Object?>> dailyRows(BusinessReport report, ReportExportType type) {
    final rows = <List<Object?>>[
      ['DAILY RECORDED ACTIVITY'],
    ];

    final includeFinancial = type != ReportExportType.udhaar;

    final includeUdhaar = type != ReportExportType.financial;

    rows.add([
      'Date',

      if (includeFinancial) ...[
        'Sales',
        'Expenses',
        'Ledger surplus',
        'Transaction count',
      ],

      if (includeUdhaar) ...['Credit given', 'Repayments'],
    ]);

    for (final day in report.dailyReports) {
      rows.add([
        dateFormat.format(day.date),

        if (includeFinancial) ...[
          day.sales,
          day.expenses,
          day.ledgerSurplus,
          day.transactionCount,
        ],

        if (includeUdhaar) ...[day.creditGiven, day.repayments],
      ]);
    }

    return rows;
  }

  // SAVE CSV FILE

  Future<String> exportReport({
    required BusinessReport report,
    required InventoryProvider inventory,
    required ReportExportType type,
  }) async {
    final csv = generateCsv(report: report, inventory: inventory, type: type);

    // UTF-8 BOM improves compatibility with Excel
    // and Bengali/Hindi product names.

    final bytes = Uint8List.fromList(utf8.encode('\uFEFF$csv'));

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());

    final name = 'BoloBusiness_${type.fileName}_$timestamp';

    await FileSaver.instance.saveFile(
      name: name,
      bytes: bytes,
      fileExtension: 'csv',
      mimeType: MimeType.csv,
    );

    return '$name.csv';
  }
}
