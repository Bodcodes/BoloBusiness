
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../providers/business_provider.dart';
import '../models/customer.dart';
import 'customer_details_screen.dart';

class UdhaarScreen extends StatefulWidget {
  const UdhaarScreen({super.key});

  @override
  State<UdhaarScreen> createState() => _UdhaarScreenState();
}

class _UdhaarScreenState extends State<UdhaarScreen> {
  String searchQuery = '';

  final currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  @override
  Widget build(BuildContext context) {
    final business = context.watch<BusinessProvider>();
    final customers = business.searchCustomers(searchQuery);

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

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Outstanding Credit',
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 12),

                Text(
                  currency.format(
                    business.totalOutstandingUdhaar,
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${business.customersWithPendingBalance} customers with pending balances',
                  style: const TextStyle(
                    color: Color(0xFF86EFAC),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: buildStatCard(
                  'Recovered today',
                  currency.format(business.recoveredToday),
                  Icons.payments_outlined,
                  AppColors.green,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: buildStatCard(
                  'Total customers',
                  business.totalCustomers.toString(),
                  Icons.people_outline,
                  AppColors.navy,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          TextField(
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search customers...',
              prefixIcon: const Icon(Icons.search),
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

          if (customers.isEmpty)
            Container(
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
                    searchQuery.isEmpty
                        ? 'No customers yet'
                        : 'No matching customers',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    searchQuery.isEmpty
                        ? 'Add your first customer to start managing Udhaar.'
                        : 'Try a different name or phone number.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...customers.map(
              (customer) => buildCustomerCard(
                customer,
                business,
              ),
            ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const CustomerFormDialog(),
          );
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Customer'),
      ),
    );
  }

  Widget buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 6),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCustomerCard(
    Customer customer,
    BusinessProvider business,
  ) {
    final balance = business.getCustomerBalance(customer.id);

    final lastActivity =
        business.getCustomerLastActivity(customer.id);

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),

        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.lightGreen,
          child: Text(
            customer.name.characters.first.toUpperCase(),
            style: const TextStyle(
              color: AppColors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        title: Text(
          customer.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (customer.phone.isNotEmpty)
              Text(customer.phone),

            Text(
              lastActivity == null
                  ? 'No transactions'
                  : 'Last activity: ${DateFormat("dd MMM").format(lastActivity.toLocal())}',
            ),
          ],
        ),

        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currency.format(balance),
              style: TextStyle(
                color: balance > 0
                    ? AppColors.red
                    : AppColors.green,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              balance > 0 ? 'Outstanding' : 'Settled',
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CustomerDetailsScreen(
                customerId: customer.id,
              ),
            ),
          );
        },
      ),
    );
  }
}
