import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_colors.dart';
import 'core/app_theme.dart';

// PROVIDERS

import 'providers/business_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/reports_provider.dart';

// SCREENS

import 'screens/dashboard_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/udhaar_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/reports_screen.dart';

// WIDGETS

import 'widgets/dashboard_report_card.dart';

// =====================================
// APPLICATION INITIALIZATION
// =====================================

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

// =====================================
// MAIN APPLICATION
// =====================================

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

// =====================================
// MAIN SCREEN
// =====================================

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  // =====================================
  // TAB NAVIGATION
  // =====================================

  void changeTab(int index) {
    if (index == 4) {
      context.read<ReportsProvider>().refreshReport();
    }

    setState(() {
      selectedIndex = index;
    });
  }

  // =====================================
  // OPEN VOICE ASSISTANT
  // =====================================

  void openVoiceAssistant() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VoicePage()),
    );
  }

  // =====================================
  // OPEN NOTIFICATIONS
  // =====================================

  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();

    // =====================================
    // APPLICATION SCREENS
    // =====================================

    final screens = <Widget>[
      // HOME DASHBOARD

      Column(
        children: [
          Expanded(child: DashboardScreen(onVoiceTap: openVoiceAssistant)),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),

            child: DashboardReportCard(onTap: () => changeTab(4)),
          ),
        ],
      ),

      // BUSINESS LEDGER
      const TransactionsScreen(),

      // UDHAAR MANAGER
      const UdhaarScreen(),

      // INVENTORY MANAGEMENT
      const InventoryScreen(),

      // REPORTS AND ANALYTICS
      const ReportsScreen(),
    ];

    return Scaffold(
      // =====================================
      // APPLICATION BAR
      // =====================================

      appBar: AppBar(
        title: const Text(
          'BoloBusiness',

          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.navy),
        ),

        actions: [
          // NOTIFICATION BUTTON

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

      // =====================================
      // SCREEN MANAGEMENT
      // =====================================
      body: IndexedStack(
        index: selectedIndex,

        children: List.generate(
          screens.length,

          (index) =>
              HeroMode(enabled: index == selectedIndex, child: screens[index]),
        ),
      ),

      // =====================================
      // BOTTOM NAVIGATION
      // =====================================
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

// =====================================
// VOICE ASSISTANT PLACEHOLDER
// =====================================

class VoicePage extends StatelessWidget {
  const VoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bolo Assistant')),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                width: 150,
                height: 150,

                decoration: const BoxDecoration(
                  color: AppColors.lightGreen,
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.mic_rounded,
                  size: 85,
                  color: AppColors.green,
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Bolo Assistant',

                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'How can I help your business?',

                textAlign: TextAlign.center,

                style: TextStyle(fontSize: 18, color: AppColors.textDark),
              ),

              const SizedBox(height: 20),

              const Text(
                'বাংলা • हिंदी • English',

                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.green,
                ),
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(12),
                ),

                child: const Text(
                  'Voice integration coming soon',

                  textAlign: TextAlign.center,

                  style: TextStyle(color: AppColors.textLight, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
