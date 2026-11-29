import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';

import 'product_details_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();

    final products = [
      ...inventory.outOfStockProducts,
      ...inventory.lowStockProducts,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: inventory.isLoading
          ? const Center(child: CircularProgressIndicator())
          : products.isEmpty
          ? buildEmptyState()
          : ListView(
              padding: const EdgeInsets.all(20),

              children: [
                const Text(
                  'Business Alerts',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${products.length} active stock alerts',
                  style: const TextStyle(color: AppColors.textLight),
                ),

                const SizedBox(height: 24),

                ...products.map(
                  (product) => buildNotification(context, product),
                ),
              ],
            ),
    );
  }

  Widget buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(Icons.notifications_none, size: 80, color: AppColors.green),

            SizedBox(height: 20),

            Text(
              "You're all caught up!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),

            SizedBox(height: 8),

            Text(
              'No stock alerts at the moment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textLight),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildNotification(BuildContext context, Product product) {
    final outOfStock = product.isOutOfStock;

    final color = outOfStock ? AppColors.red : AppColors.orange;

    final quantityFormat = NumberFormat('#,##0.###');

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
              builder: (_) => ProductDetailsScreen(productId: product.id),
            ),
          );
        },

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withAlpha(25),

                child: Icon(
                  outOfStock
                      ? Icons.error_outline
                      : Icons.warning_amber_rounded,

                  color: color,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      outOfStock ? 'Out of stock' : 'Low-stock warning',

                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      product.name,

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      outOfStock
                          ? 'This product is currently unavailable.'
                          : 'Only '
                                '${quantityFormat.format(product.quantity)} '
                                '${product.unit} remaining.',

                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Restock threshold: '
                      '${quantityFormat.format(product.lowStockThreshold)} '
                      '${product.unit}',

                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right, color: AppColors.textLight),
            ],
          ),
        ),
      ),
    );
  }
}
