
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_colors.dart';
import 'core/app_theme.dart';
import 'providers/business_provider.dart';

import 'screens/dashboard_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/udhaar_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final business = BusinessProvider();
  await business.loadData();

  runApp(
    ChangeNotifierProvider<BusinessProvider>(
      create: (_) => business,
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

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onVoiceTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const VoicePage(),
            ),
          );
        },
      ),

      const TransactionsScreen(),
      const UdhaarScreen(),
      const PlaceholderScreen(title: 'Inventory'),
      const PlaceholderScreen(title: 'Reports'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BoloBusiness',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),

        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),

      body: screens[selectedIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        indicatorColor: AppColors.lightGreen,

        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Ledger',
          ),

          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Udhaar',
          ),

          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Stock',
          ),

          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

class VoicePage extends StatelessWidget {
  const VoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bolo Assistant'),
      ),

      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.mic_rounded,
              size: 100,
              color: AppColors.green,
            ),

            SizedBox(height: 20),

            Text(
              'How can I help your business?',
              style: TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 10),

            Text('Voice integration coming soon'),
          ],
        ),
      ),
    );
  }
}
