import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/customer.dart';
import '../providers/business_provider.dart';
import 'customer_details_screen.dart';

class UdhaarScreen extends StatefulWidget {
  const UdhaarScreen({super.key});

  @override
  State<UdhaarScreen> createState() => _UdhaarScreenState();
}

class _UdhaarScreenState extends State<UdhaarScreen> {
  final searchController = TextEditingController();

  String searchQuery = '';

  final currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final business = context.watch<BusinessProvider>();

    final customers = business.searchCustomers(searchQuery);

    if (business.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          const Text(
            'Udhaar Manager',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Manage customer credit and repayments.',
            style: TextStyle(color: AppColors.textLight),
          ),

          const SizedBox(height: 24),

          // OUTSTANDING BALANCE
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Outstanding Udhaar',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),

                const SizedBox(height: 12),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    currency.format(business.totalOutstandingUdhaar),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${business.customersWithPendingBalance} customers with pending balance',
                  style: const TextStyle(color: Color(0xFFFCD34D)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // UDHAAR STATISTICS
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 140,
            children: [
              buildStatCard(
                'Total Customers',
                business.totalCustomers.toString(),
                Icons.people_outline,
                AppColors.navy,
              ),

              buildStatCard(
                'Recovered Today',
                currency.format(business.recoveredToday),
                Icons.payments_outlined,
                AppColors.green,
              ),

              buildStatCard(
                'Credit Given Today',
                currency.format(business.creditGivenToday),
                Icons.receipt_long_outlined,
                AppColors.orange,
              ),

              buildStatCard(
                'Pending Customers',
                business.customersWithPendingBalance.toString(),
                Icons.pending_actions,
                AppColors.red,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // CUSTOMER SEARCH
          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search name or phone number...',
              prefixIcon: const Icon(Icons.search),

              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();

                        setState(() {
                          searchQuery = '';
                        });
                      },
                    )
                  : null,

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Customers (${customers.length})',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 12),

          // EMPTY STATE
          if (customers.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 60,
                    color: AppColors.textLight,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    business.customers.isEmpty
                        ? 'No customers yet'
                        : 'No matching customers',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    business.customers.isEmpty
                        ? 'Add your first customer to start tracking Udhaar.'
                        : 'Try searching with another name or phone number.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textLight),
                  ),
                ],
              ),
            )
          else
            ...customers.map(
              (customer) => buildCustomerCard(customer, business),
            ),
        ],
      ),

      // UNIQUE HERO TAG
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'udhaar_fab',

        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,

        onPressed: () {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const CustomerFormDialog(),
          );
        },

        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Customer'),
      ),
    );
  }

  // =====================================
  // STATISTICS CARD
  // =====================================

  Widget buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),

          const SizedBox(height: 8),

          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.textLight),
          ),

          const SizedBox(height: 6),

          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // CUSTOMER CARD
  // =====================================

  Widget buildCustomerCard(Customer customer, BusinessProvider business) {
    final balance = business.getCustomerBalance(customer.id);

    final lastActivity = business.getCustomerLastActivity(customer.id);

    final hasPendingBalance = balance > 0;

    final color = hasPendingBalance ? AppColors.red : AppColors.green;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: InkWell(
        borderRadius: BorderRadius.circular(18),

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CustomerDetailsScreen(customerId: customer.id),
            ),
          );
        },

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withAlpha(25),

                child: const Icon(Icons.person_outline, color: AppColors.navy),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      customer.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.navy,
                      ),
                    ),

                    if (customer.phone.isNotEmpty) ...[
                      const SizedBox(height: 4),

                      Text(
                        customer.phone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 13,
                        ),
                      ),
                    ],

                    const SizedBox(height: 4),

                    Text(
                      lastActivity == null
                          ? 'No activity yet'
                          : 'Last activity: ${DateFormat("dd MMM yyyy").format(lastActivity.toLocal())}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        currency.format(balance),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: color,
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      hasPendingBalance ? 'Pending' : 'Settled',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              const Icon(Icons.chevron_right, color: AppColors.textLight),
            ],
          ),
        ),
      ),
    );
  }
}
