
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bolobusiness/main.dart';
import 'package:bolobusiness/providers/business_provider.dart';

void main() {
  testWidgets(
    'BoloBusiness dashboard loads successfully',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<BusinessProvider>(
          create: (_) => BusinessProvider(),
          child: const BoloBusinessApp(),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('BoloBusiness'),
        findsOneWidget,
      );

      expect(
        find.text('Namaste! 🙏'),
        findsOneWidget,
      );

      expect(
        find.text("Today's Sales"),
        findsOneWidget,
      );
    },
  );
}
