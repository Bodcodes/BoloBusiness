import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../providers/business_provider.dart';

class DashboardReportCard extends StatelessWidget {
  final VoidCallback onTap;

  const DashboardReportCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final business = context.watch<BusinessProvider>();

    final currency = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );

    final surplus = business.cashSurplus;

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Icon(Icons.analytics_outlined, color: AppColors.green, size: 26),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Business Performance',

                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Text(
            "Today's Ledger Surplus",

            style: TextStyle(color: AppColors.textLight, fontSize: 13),
          ),

          const SizedBox(height: 8),

          FittedBox(
            fit: BoxFit.scaleDown,

            child: Text(
              currency.format(surplus),

              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,

                color: surplus >= 0 ? AppColors.green : AppColors.red,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            '${business.todayTransactions.length} '
            'transactions recorded today.',

            style: const TextStyle(color: AppColors.textLight, fontSize: 12),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,

            child: OutlinedButton.icon(
              onPressed: onTap,

              icon: const Icon(Icons.bar_chart_rounded),

              label: const Text('View Detailed Reports'),
            ),
          ),
        ],
      ),
    );
  }
}
