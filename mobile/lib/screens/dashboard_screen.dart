
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../widgets/summary_card.dart';
import '../providers/business_provider.dart';
import '../models/transaction.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onVoiceTap;

  const DashboardScreen({
    super.key,
    required this.onVoiceTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(
      builder: (context, business, child) {
        final currency = NumberFormat.currency(
          locale: 'en_IN',
          symbol: '₹',
          decimalDigits: 2,
        );

        if (business.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GREETING

              const Text(
                'Namaste! 🙏',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                "Let's manage your business today.",
                style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 24),

              // TODAY'S SALES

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
                      "Today's Sales",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      currency.format(business.totalSales),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${business.todayTransactions.length} transactions today',
                      style: const TextStyle(
                        color: Color(0xFF86EFAC),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // BUSINESS SUMMARY CARDS

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 150,
                children: [
                  SummaryCard(
                    title: 'Expenses',
                    value: currency.format(
                      business.totalExpenses,
                    ),
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.red,
                  ),

                  SummaryCard(
                    title: 'Cash Surplus',
                    value: currency.format(
                      business.cashSurplus,
                    ),
                    icon: Icons.trending_up,
                    color: business.cashSurplus >= 0
                        ? AppColors.green
                        : AppColors.red,
                  ),

                  SummaryCard(
                    title: 'Outstanding Udhaar',
                    value: currency.format(
                      business.totalOutstandingUdhaar,
                    ),
                    icon: Icons.people_outline,
                    color: AppColors.orange,
                  ),

                  const SummaryCard(
                    title: 'Low Stock',
                    value: '0 items',
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.navy,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // BOLO VOICE ASSISTANT

              Center(
                child: Column(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Open Bolo Assistant',
                      child: GestureDetector(
                        onTap: onVoiceTap,
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.green.withAlpha(60),
                                blurRadius: 24,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.mic_rounded,
                            color: Colors.white,
                            size: 44,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Tap to Bolo',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'বাংলা • हिंदी • English',
                      style: TextStyle(
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // UDHAAR OVERVIEW

              const Text(
                'Udhaar Overview',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    buildOverviewRow(
                      'Total customers',
                      business.totalCustomers.toString(),
                      AppColors.navy,
                    ),

                    const Divider(height: 24),

                    buildOverviewRow(
                      'Customers with pending balance',
                      business.customersWithPendingBalance
                          .toString(),
                      AppColors.orange,
                    ),

                    const Divider(height: 24),

                    buildOverviewRow(
                      'Credit given today',
                      currency.format(
                        business.creditGivenToday,
                      ),
                      AppColors.red,
                    ),

                    const Divider(height: 24),

                    buildOverviewRow(
                      'Recovered today',
                      currency.format(
                        business.recoveredToday,
                      ),
                      AppColors.green,
                    ),

                    const Divider(height: 24),

                    buildOverviewRow(
                      'Total outstanding',
                      currency.format(
                        business.totalOutstandingUdhaar,
                      ),
                      AppColors.orange,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // BUSINESS OVERVIEW

              const Text(
                'Business Overview',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    buildOverviewRow(
                      'All-time sales',
                      currency.format(
                        business.allTimeSales,
                      ),
                      AppColors.green,
                    ),

                    const Divider(height: 24),

                    buildOverviewRow(
                      'All-time expenses',
                      currency.format(
                        business.allTimeExpenses,
                      ),
                      AppColors.red,
                    ),

                    const Divider(height: 24),

                    buildOverviewRow(
                      'Total transactions',
                      business.transactions.length.toString(),
                      AppColors.navy,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // RECENT TRANSACTIONS

              const Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 12),

              if (business.transactions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 40,
                        color: AppColors.textLight,
                      ),

                      SizedBox(height: 10),

                      Text(
                        'No transactions yet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 6),

                      Text(
                        'Record your first sale in the Ledger.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...business.transactions.take(5).map(
                  (transaction) {
                    final isSale =
                        transaction.type == TransactionType.sale;

                    final color = isSale
                        ? AppColors.green
                        : AppColors.red;

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),

                        leading: CircleAvatar(
                          backgroundColor: color.withAlpha(25),
                          child: Icon(
                            isSale
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: color,
                          ),
                        ),

                        title: Text(
                          transaction.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          '${isSale ? "Sale" : "Expense"} • '
                          '${DateFormat("dd MMM, hh:mm a").format(transaction.date.toLocal())}',
                        ),

                        trailing: Text(
                          '${isSale ? "+" : "-"}'
                          '${currency.format(transaction.amount)}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget buildOverviewRow(
    String label,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 14,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
