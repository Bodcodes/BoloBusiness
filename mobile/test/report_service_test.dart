import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bolobusiness/models/transaction.dart';
import 'package:bolobusiness/models/report_period.dart';

import 'package:bolobusiness/providers/business_provider.dart';
import 'package:bolobusiness/providers/inventory_provider.dart';

import 'package:bolobusiness/services/report_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BusinessProvider business;
  late InventoryProvider inventory;
  late ReportService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    business = BusinessProvider();
    inventory = InventoryProvider();
    service = ReportService();

    await business.loadData();
    await inventory.loadData();
  });

  tearDown(() {
    business.dispose();
    inventory.dispose();
  });

  group('Financial report tests', () {
    test('Empty business produces zero totals', () {
      final report = service.generateReport(
        business: business,
        inventory: inventory,
        dateRange: ReportDateRange.fromPeriod(ReportPeriod.today),
      );

      expect(report.totalSales, 0);
      expect(report.totalExpenses, 0);
      expect(report.ledgerSurplus, 0);
      expect(report.transactionCount, 0);
      expect(report.averageSale, 0);
      expect(report.expenseToSalesRatio, isNull);
    });

    test('Sales and expenses calculate correctly', () async {
      await business.addTransaction(
        title: 'Grocery sales',
        amount: 5000,
        type: TransactionType.sale,
      );

      await business.addTransaction(
        title: 'Beverage sales',
        amount: 2500,
        type: TransactionType.sale,
      );

      await business.addTransaction(
        title: 'Rice sales',
        amount: 3000,
        type: TransactionType.sale,
      );

      await business.addTransaction(
        title: 'Electricity',
        amount: 800,
        type: TransactionType.expense,
      );

      await business.addTransaction(
        title: 'Transport',
        amount: 400,
        type: TransactionType.expense,
      );

      await business.addTransaction(
        title: 'Supplies',
        amount: 600,
        type: TransactionType.expense,
      );

      final report = service.generateReport(
        business: business,
        inventory: inventory,
        dateRange: ReportDateRange.fromPeriod(ReportPeriod.today),
      );

      expect(report.totalSales, 10500);
      expect(report.totalExpenses, 1800);
      expect(report.ledgerSurplus, 8700);

      expect(report.transactionCount, 6);
      expect(report.salesCount, 3);
      expect(report.expenseCount, 3);

      expect(report.averageSale, 3500);
      expect(report.averageExpense, 600);

      expect(report.expenseToSalesRatio, closeTo(17.142857, 0.001));

      expect(report.ledgerSurplusMargin, closeTo(82.857143, 0.001));
    });

    test('Decimal amounts are calculated accurately', () async {
      await business.addTransaction(
        title: 'Sale A',
        amount: 10.10,
        type: TransactionType.sale,
      );

      await business.addTransaction(
        title: 'Sale B',
        amount: 20.20,
        type: TransactionType.sale,
      );

      final report = service.generateReport(
        business: business,
        inventory: inventory,
        dateRange: ReportDateRange.fromPeriod(ReportPeriod.today),
      );

      expect(report.totalSales, closeTo(30.30, 0.000001));
    });

    test('Negative ledger surplus is supported', () async {
      await business.addTransaction(
        title: 'Sales',
        amount: 1000,
        type: TransactionType.sale,
      );

      await business.addTransaction(
        title: 'Expenses',
        amount: 1500,
        type: TransactionType.expense,
      );

      final report = service.generateReport(
        business: business,
        inventory: inventory,
        dateRange: ReportDateRange.fromPeriod(ReportPeriod.today),
      );

      expect(report.ledgerSurplus, -500);
    });

    test('Yesterday excludes transactions added today', () async {
      await business.addTransaction(
        title: 'Today sale',
        amount: 500,
        type: TransactionType.sale,
      );

      final report = service.generateReport(
        business: business,
        inventory: inventory,
        dateRange: ReportDateRange.fromPeriod(ReportPeriod.yesterday),
      );

      expect(report.totalSales, 0);
      expect(report.transactionCount, 0);
    });
  });

  group('Udhaar report tests', () {
    test('Credit and repayments calculate correctly', () async {
      await business.addCustomer(name: 'Test Customer');

      final customer = business.customers.first;

      await business.addCredit(customerId: customer.id, amount: 3000);

      await business.recordRepayment(customerId: customer.id, amount: 500);

      final report = service.generateReport(
        business: business,
        inventory: inventory,
        dateRange: ReportDateRange.fromPeriod(ReportPeriod.today),
      );

      expect(report.creditGiven, 3000);
      expect(report.repaymentsReceived, 500);
      expect(report.outstandingUdhaar, 2500);
      expect(report.pendingCustomers, 1);

      // Udhaar must remain separate from ledger sales.
      expect(report.totalSales, 0);
    });

    test('Excess repayment is rejected', () async {
      await business.addCustomer(name: 'Test Customer');

      final customer = business.customers.first;

      await business.addCredit(customerId: customer.id, amount: 500);

      await expectLater(
        business.recordRepayment(customerId: customer.id, amount: 1000),
        throwsArgumentError,
      );

      expect(business.getCustomerBalance(customer.id), 500);
    });
  });

  group('Inventory report tests', () {
    test('Inventory valuation is accurate', () async {
      await inventory.addProduct(
        name: 'Rice',
        category: 'Grocery',
        unit: 'Kilogram',
        purchasePrice: 45,
        sellingPrice: 60,
        quantity: 50,
        lowStockThreshold: 10,
      );

      await inventory.addProduct(
        name: 'Biscuits',
        category: 'Snacks',
        unit: 'Packet',
        purchasePrice: 8,
        sellingPrice: 10,
        quantity: 5,
        lowStockThreshold: 10,
      );

      await inventory.addProduct(
        name: 'Milk',
        category: 'Dairy',
        unit: 'Packet',
        purchasePrice: 25,
        sellingPrice: 30,
        quantity: 0,
        lowStockThreshold: 5,
      );

      final report = service.generateReport(
        business: business,
        inventory: inventory,
        dateRange: ReportDateRange.fromPeriod(ReportPeriod.today),
      );

      expect(report.totalProducts, 3);
      expect(report.lowStockCount, 1);
      expect(report.outOfStockCount, 1);
      expect(report.restockCount, 2);

      expect(report.inventoryValue, 2290);
      expect(report.potentialRevenue, 3050);
      expect(report.potentialGrossProfit, 760);
    });

    test('Removing excess stock is rejected', () async {
      await inventory.addProduct(
        name: 'Rice',
        category: 'Grocery',
        unit: 'Kilogram',
        purchasePrice: 45,
        sellingPrice: 60,
        quantity: 10,
        lowStockThreshold: 2,
      );

      final product = inventory.products.first;

      await expectLater(
        inventory.removeStock(productId: product.id, quantity: 20),
        throwsA(anything),
      );

      expect(inventory.getProductById(product.id)!.quantity, 10);
    });
  });
}
