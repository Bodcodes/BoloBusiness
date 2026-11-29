import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bolobusiness/main.dart';

import 'package:bolobusiness/providers/business_provider.dart';
import 'package:bolobusiness/providers/inventory_provider.dart';
import 'package:bolobusiness/providers/reports_provider.dart';

void main() {
  testWidgets('BoloBusiness dashboard loads successfully', (
    WidgetTester tester,
  ) async {
    final business = BusinessProvider();

    final inventory = InventoryProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<BusinessProvider>(create: (_) => business),
          ChangeNotifierProvider<InventoryProvider>(create: (_) => inventory),
          ChangeNotifierProvider<ReportsProvider>(
            create: (_) =>
                ReportsProvider()
                  ..connectProviders(business: business, inventory: inventory),
          ),
        ],
        child: const BoloBusinessApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('BoloBusiness'), findsOneWidget);

    expect(find.text('Namaste! 🙏'), findsOneWidget);

    expect(find.text("Today's Sales"), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Reports screen opens successfully', (WidgetTester tester) async {
    final business = BusinessProvider();

    final inventory = InventoryProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<BusinessProvider>(create: (_) => business),
          ChangeNotifierProvider<InventoryProvider>(create: (_) => inventory),
          ChangeNotifierProvider<ReportsProvider>(
            create: (_) =>
                ReportsProvider()
                  ..connectProviders(business: business, inventory: inventory),
          ),
        ],
        child: const BoloBusinessApp(),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Reports'));

    await tester.pumpAndSettle();

    expect(find.text('Business Reports'), findsOneWidget);

    expect(find.text('Reporting Period'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
