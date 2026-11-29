import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';
import 'product_details_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final searchController = TextEditingController();

  String searchQuery = '';
  String selectedCategory = 'All';
  String stockFilter = 'All';

  final currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  final quantityFormat = NumberFormat('#,##0.###');

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void resetFilters() {
    searchController.clear();

    setState(() {
      searchQuery = '';
      selectedCategory = 'All';
      stockFilter = 'All';
    });
  }

  void showRestockProducts() {
    searchController.clear();

    setState(() {
      searchQuery = '';
      selectedCategory = 'All';
      stockFilter = 'Needs restocking';
    });
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();

    final products = inventory.searchProducts(
      searchQuery,
      category: selectedCategory,
      stockFilter: stockFilter,
    );

    if (inventory.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          const Text(
            'Inventory Manager',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Manage and monitor your business stock.',
            style: TextStyle(color: AppColors.textLight),
          ),

          const SizedBox(height: 24),

          // INVENTORY VALUE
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
                  'Estimated Inventory Cost',
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 12),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    currency.format(inventory.totalInventoryValue),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${inventory.totalProducts} products in inventory',
                  style: const TextStyle(color: Color(0xFF86EFAC)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // INVENTORY STATISTICS
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 140,
            children: [
              buildStatCard(
                'Total Products',
                inventory.totalProducts.toString(),
                Icons.inventory_2_outlined,
                AppColors.navy,
              ),

              buildStatCard(
                'Low Stock',
                inventory.lowStockCount.toString(),
                Icons.warning_amber_rounded,
                AppColors.orange,
              ),

              buildStatCard(
                'Out of Stock',
                inventory.outOfStockCount.toString(),
                Icons.remove_shopping_cart_outlined,
                AppColors.red,
              ),

              buildStatCard(
                'Potential Gross Profit',
                currency.format(inventory.totalPotentialProfit),
                Icons.trending_up,
                inventory.totalPotentialProfit >= 0
                    ? AppColors.green
                    : AppColors.red,
              ),
            ],
          ),

          // RESTOCK ALERT
          if (inventory.restockCount > 0) ...[
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.orange,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      '${inventory.restockCount} products need restocking.',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: showRestockProducts,
                    child: const Text('View'),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          // SEARCH PRODUCTS
          TextField(
            controller: searchController,

            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },

            decoration: InputDecoration(
              hintText: 'Search products...',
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

          const SizedBox(height: 16),

          // CATEGORY FILTER
          DropdownButtonFormField<String>(
            key: ValueKey(selectedCategory),
            initialValue: selectedCategory,
            isExpanded: true,

            decoration: const InputDecoration(
              labelText: 'Category',
              prefixIcon: Icon(Icons.category_outlined),
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),

            items:
                [
                  'All',
                  ...inventory.categories.where(
                    (category) => category != 'All',
                  ),
                ].map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),

            onChanged: (value) {
              setState(() {
                selectedCategory = value ?? 'All';
              });
            },
          ),

          const SizedBox(height: 16),

          // STOCK STATUS FILTERS
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                [
                  'All',
                  'In stock',
                  'Low stock',
                  'Out of stock',
                  'Needs restocking',
                ].map((filter) {
                  return ChoiceChip(
                    label: Text(filter),
                    selected: stockFilter == filter,
                    selectedColor: AppColors.lightGreen,

                    onSelected: (_) {
                      setState(() {
                        stockFilter = filter;
                      });
                    },
                  );
                }).toList(),
          ),

          const SizedBox(height: 16),

          // PRODUCT LIST HEADER
          Row(
            children: [
              Expanded(
                child: Text(
                  'Products (${products.length})',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),

              if (searchQuery.isNotEmpty ||
                  selectedCategory != 'All' ||
                  stockFilter != 'All')
                TextButton.icon(
                  onPressed: resetFilters,
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Reset'),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // EMPTY STATE
          if (products.isEmpty)
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 60,
                    color: AppColors.textLight,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    inventory.products.isEmpty
                        ? 'No products yet'
                        : 'No matching products',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    inventory.products.isEmpty
                        ? 'Add your first product to start managing inventory.'
                        : 'Try changing your search or filters.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...products.map(buildProductCard),
        ],
      ),

      // ADD PRODUCT BUTTON
      // Unique Hero tag prevents navigation conflicts.
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'inventory_fab',

        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,

        onPressed: inventory.isSaving
            ? null
            : () {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => const ProductFormDialog(),
                );
              },

        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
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
  // PRODUCT CARD
  // =====================================

  Widget buildProductCard(Product product) {
    final statusColor = product.isOutOfStock
        ? AppColors.red
        : product.isLowStock
        ? AppColors.orange
        : AppColors.green;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: ListTile(
        contentPadding: const EdgeInsets.all(16),

        leading: CircleAvatar(
          radius: 24,
          backgroundColor: statusColor.withAlpha(25),
          child: Icon(Icons.inventory_2_outlined, color: statusColor),
        ),

        title: Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        subtitle: Text(
          '${product.category}\n'
          '${currency.format(product.sellingPrice)} / ${product.unit}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        isThreeLine: true,

        // Fixed compact layout to prevent RenderFlex overflow.
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 110),

          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,

            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${quantityFormat.format(product.quantity)} ${product.unit}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  product.stockStatus,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailsScreen(productId: product.id),
            ),
          );
        },
      ),
    );
  }
}
