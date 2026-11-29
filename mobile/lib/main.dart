import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_colors.dart';
import 'core/app_theme.dart';

import 'providers/business_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/reports_provider.dart';
import 'providers/voice_provider.dart';

import 'screens/dashboard_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/udhaar_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/voice_screen.dart';

import 'widgets/dashboard_report_card.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final business = BusinessProvider();

  final inventory = InventoryProvider();

  await Future.wait([business.loadData(), inventory.loadData()]);

  runApp(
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
}

class BoloBusinessApp extends StatelessWidget {
  const BoloBusinessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BoloBusiness',

      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  void changeTab(int index) {
    if (index == 4) {
      context.read<ReportsProvider>().refreshReport();
    }

    setState(() {
      selectedIndex = index;
    });
  }

  Future<void> openVoiceAssistant() async {
    final voice = VoiceProvider();

    await voice.loadPreferences();

    if (!mounted) {
      voice.dispose();

      return;
    }

    await Navigator.push<void>(
      context,

      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider<VoiceProvider>(
          create: (_) => voice,

          child: const VoiceScreen(),
        ),
      ),
    );
  }

  void openNotifications() {
    Navigator.push(
      context,

      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();

    final screens = <Widget>[
      Column(
        children: [
          Expanded(child: DashboardScreen(onVoiceTap: openVoiceAssistant)),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),

            child: DashboardReportCard(onTap: () => changeTab(4)),
          ),
        ],
      ),

      const TransactionsScreen(),

      const UdhaarScreen(),

      const InventoryScreen(),

      const ReportsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BoloBusiness',

          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.navy),
        ),

        actions: [
          IconButton(
            tooltip: 'Notifications',

            onPressed: openNotifications,

            icon: Badge(
              isLabelVisible: inventory.restockCount > 0,

              backgroundColor: AppColors.red,

              label: Text(
                inventory.restockCount > 99
                    ? '99+'
                    : inventory.restockCount.toString(),
              ),

              child: const Icon(Icons.notifications_none),
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: IndexedStack(
        index: selectedIndex,

        children: List.generate(
          screens.length,

          (index) =>
              HeroMode(enabled: index == selectedIndex, child: screens[index]),
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        indicatorColor: AppColors.lightGreen,

        onDestinationSelected: changeTab,

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),

            selectedIcon: Icon(Icons.home),

            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),

            selectedIcon: Icon(Icons.receipt_long),

            label: 'Ledger',
          ),

          NavigationDestination(
            icon: Icon(Icons.people_outline),

            selectedIcon: Icon(Icons.people),

            label: 'Udhaar',
          ),

          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),

            selectedIcon: Icon(Icons.inventory_2),

            label: 'Stock',
          ),

          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),

            selectedIcon: Icon(Icons.bar_chart),

            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
