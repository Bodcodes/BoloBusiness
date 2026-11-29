import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/product.dart';
import '../models/stock_transaction.dart';
import '../providers/inventory_provider.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final product = inventory.getProductById(productId);

    final currency = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );

    final quantityFormat = NumberFormat('#,##0.###');

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

    final history = inventory.getProductTransactions(productId);

    final statusColor = product.isOutOfStock
        ? AppColors.red
        : product.isLowStock
        ? AppColors.orange
        : AppColors.green;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: inventory.isSaving
                ? null
                : () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => ProductFormDialog(product: product),
                    );
                  },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.lightGreen,
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: AppColors.green,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            product.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          Text(
            '${product.category} • ${product.unit}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textLight),
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Available Stock',
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 12),

                Text(
                  '${quantityFormat.format(product.quantity)} ${product.unit}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    product.stockStatus,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 105,
            children: [
              buildMetric(
                'Purchase Price',
                currency.format(product.purchasePrice),
                AppColors.red,
              ),

              buildMetric(
                'Selling Price',
                currency.format(product.sellingPrice),
                AppColors.green,
              ),

              buildMetric(
                'Inventory Cost',
                currency.format(product.inventoryValue),
                AppColors.navy,
              ),

              buildMetric(
                'Potential Gross Profit',
                currency.format(product.potentialProfit),
                product.potentialProfit >= 0 ? AppColors.green : AppColors.red,
              ),

              buildMetric(
                'Profit per Unit',
                currency.format(product.profitPerUnit),
                product.profitPerUnit >= 0 ? AppColors.green : AppColors.red,
              ),

              buildMetric(
                'Gross Profit Margin',
                product.sellingPrice > 0
                    ? '${product.profitMargin.toStringAsFixed(2)}%'
                    : 'N/A',
                AppColors.navy,
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.orange,
                ),

                const SizedBox(width: 12),

                const Expanded(child: Text('Low-stock threshold')),

                Text(
                  '${quantityFormat.format(product.lowStockThreshold)} ${product.unit}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: inventory.isSaving
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => StockMovementDialog(
                              productId: productId,
                              type: StockTransactionType.stockIn,
                            ),
                          );
                        },
                  icon: const Icon(Icons.add),
                  label: const Text('Stock In'),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: inventory.isSaving || product.quantity <= 0
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => StockMovementDialog(
                              productId: productId,
                              type: StockTransactionType.stockOut,
                            ),
                          );
                        },
                  icon: const Icon(Icons.remove),
                  label: const Text('Stock Out'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          const Text(
            'Stock Movement History',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 12),

          if (history.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No stock movements yet')),
            )
          else
            ...history.map((transaction) {
              final isStockIn =
                  transaction.type == StockTransactionType.stockIn;

              final color = isStockIn ? AppColors.green : AppColors.red;

              return Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withAlpha(25),
                    child: Icon(
                      isStockIn ? Icons.add : Icons.remove,
                      color: color,
                    ),
                  ),

                  title: Text(
                    transaction.description,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Text(
                    '${quantityFormat.format(transaction.previousQuantity)}'
                    ' → '
                    '${quantityFormat.format(transaction.newQuantity)}'
                    ' ${product.unit}\n'
                    '${DateFormat("dd MMM, hh:mm a").format(transaction.date.toLocal())}',
                  ),

                  isThreeLine: true,

                  trailing: Text(
                    '${isStockIn ? "+" : "-"}'
                    '${quantityFormat.format(transaction.quantity)}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget buildMetric(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textLight, fontSize: 13),
          ),

          const SizedBox(height: 8),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================
// ADD AND EDIT PRODUCT
// =====================================

class ProductFormDialog extends StatefulWidget {
  final Product? product;

  const ProductFormDialog({super.key, this.product});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController purchaseController;
  late final TextEditingController sellingController;
  late final TextEditingController quantityController;
  late final TextEditingController thresholdController;
  late final TextEditingController customUnitController;

  late String category;
  late String unit;

  bool saving = false;
  String? errorMessage;

  bool get editing => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    nameController = TextEditingController(text: product?.name ?? '');

    purchaseController = TextEditingController(
      text: product?.purchasePrice.toStringAsFixed(2) ?? '',
    );

    sellingController = TextEditingController(
      text: product?.sellingPrice.toStringAsFixed(2) ?? '',
    );

    quantityController = TextEditingController(
      text: product?.quantity.toString() ?? '0',
    );

    thresholdController = TextEditingController(
      text: product?.lowStockThreshold.toString() ?? '5',
    );

    category = product?.category ?? 'Grocery';

    final existingUnit = product?.unit ?? 'Piece';

    unit = InventoryProvider.defaultUnits.contains(existingUnit)
        ? existingUnit
        : 'Other';

    customUnitController = TextEditingController(
      text: unit == 'Other' && existingUnit != 'Other' ? existingUnit : '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    purchaseController.dispose();
    sellingController.dispose();
    quantityController.dispose();
    thresholdController.dispose();
    customUnitController.dispose();
    super.dispose();
  }

  String? validateNumber(String? value, {int decimals = 2}) {
    final number = double.tryParse(value ?? '');

    if (number == null ||
        !number.isFinite ||
        number < 0 ||
        number > 1000000000) {
      return 'Enter a valid number';
    }

    final factor = decimals == 3 ? 1000 : 100;

    if ((number * factor - (number * factor).round()).abs() > 0.0001) {
      return 'Maximum $decimals decimal places';
    }

    return null;
  }

  Future<void> saveProduct() async {
    if (saving || !formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      saving = true;
      errorMessage = null;
    });

    final inventory = context.read<InventoryProvider>();

    final selectedUnit = unit == 'Other'
        ? customUnitController.text.trim()
        : unit;

    try {
      if (editing) {
        await inventory.updateProduct(
          id: widget.product!.id,
          name: nameController.text,
          category: category,
          unit: selectedUnit,
          purchasePrice: double.parse(purchaseController.text),
          sellingPrice: double.parse(sellingController.text),
          lowStockThreshold: double.parse(thresholdController.text),
        );
      } else {
        await inventory.addProduct(
          name: nameController.text,
          category: category,
          unit: selectedUnit,
          purchasePrice: double.parse(purchaseController.text),
          sellingPrice: double.parse(sellingController.text),
          quantity: double.parse(quantityController.text),
          lowStockThreshold: double.parse(thresholdController.text),
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          saving = false;
          errorMessage = error is ArgumentError
              ? error.message.toString()
              : 'Could not save product. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();

    final categories = <String>{...inventory.categories, category}.toList();

    final unitLocked =
        editing &&
        inventory.getProductTransactions(widget.product!.id).isNotEmpty;

    return AlertDialog(
      title: Text(editing ? 'Edit Product' : 'Add Product'),

      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  enabled: !saving,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter product name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: categories.map((item) {
                    return DropdownMenuItem(value: item, child: Text(item));
                  }).toList(),
                  onChanged: saving
                      ? null
                      : (value) {
                          setState(() {
                            category = value ?? 'Grocery';
                          });
                        },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: unit,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Measurement Unit',
                    border: OutlineInputBorder(),
                  ),
                  items: InventoryProvider.defaultUnits.map((item) {
                    return DropdownMenuItem(value: item, child: Text(item));
                  }).toList(),
                  onChanged: saving || unitLocked
                      ? null
                      : (value) {
                          setState(() {
                            unit = value ?? 'Piece';
                          });
                        },
                ),

                if (unit == 'Other') ...[
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: customUnitController,
                    enabled: !saving && !unitLocked,
                    decoration: const InputDecoration(
                      labelText: 'Custom Unit',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter measurement unit';
                      }

                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 16),

                buildNumberField(
                  purchaseController,
                  'Purchase Price per Unit',
                  prefix: '₹ ',
                ),

                const SizedBox(height: 16),

                buildNumberField(
                  sellingController,
                  'Selling Price per Unit',
                  prefix: '₹ ',
                ),

                if (!editing) ...[
                  const SizedBox(height: 16),

                  buildNumberField(
                    quantityController,
                    'Opening Stock',
                    decimals: 3,
                  ),
                ],

                const SizedBox(height: 16),

                buildNumberField(
                  thresholdController,
                  'Low-stock Threshold',
                  decimals: 3,
                ),

                if (unitLocked)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      'Measurement unit cannot be changed after stock movements have been recorded.',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 12,
                      ),
                    ),
                  ),

                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(color: AppColors.red),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        FilledButton(
          onPressed: saving ? null : saveProduct,
          child: Text(saving ? 'Saving...' : 'Save Product'),
        ),
      ],
    );
  }

  Widget buildNumberField(
    TextEditingController controller,
    String label, {
    String? prefix,
    int decimals = 2,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !saving,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        return validateNumber(value, decimals: decimals);
      },
    );
  }
}

// =====================================
// STOCK MOVEMENT DIALOG
// =====================================

class StockMovementDialog extends StatefulWidget {
  final String productId;
  final StockTransactionType type;

  const StockMovementDialog({
    super.key,
    required this.productId,
    required this.type,
  });

  @override
  State<StockMovementDialog> createState() => _StockMovementDialogState();
}

class _StockMovementDialogState extends State<StockMovementDialog> {
  final formKey = GlobalKey<FormState>();

  final quantityController = TextEditingController();
  final descriptionController = TextEditingController();

  bool saving = false;
  String? errorMessage;

  bool get isStockIn => widget.type == StockTransactionType.stockIn;

  @override
  void dispose() {
    quantityController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> saveMovement() async {
    if (saving || !formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      saving = true;
      errorMessage = null;
    });

    try {
      await context.read<InventoryProvider>().recordStockMovement(
        productId: widget.productId,
        quantity: double.parse(quantityController.text),
        type: widget.type,
        description: descriptionController.text,
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          saving = false;
          errorMessage = error is ArgumentError
              ? error.message.toString()
              : 'Could not save stock movement.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();

    final product = inventory.getProductById(widget.productId);

    final quantityFormat = NumberFormat('#,##0.###');

    if (product == null) {
      return AlertDialog(
        title: const Text('Product not found'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: Text(isStockIn ? 'Add Stock' : 'Remove Stock'),

      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                product.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Available: ${quantityFormat.format(product.quantity)} ${product.unit}',
                style: const TextStyle(color: AppColors.textLight),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: quantityController,
                enabled: !saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  suffixText: product.unit,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final quantity = double.tryParse(value ?? '');

                  if (quantity == null ||
                      !quantity.isFinite ||
                      quantity <= 0 ||
                      quantity > 1000000000) {
                    return 'Enter a valid quantity';
                  }

                  if ((quantity * 1000 - (quantity * 1000).round()).abs() >
                      0.0001) {
                    return 'Maximum 3 decimal places';
                  }

                  if (!isStockIn && quantity > product.quantity) {
                    return 'Insufficient stock';
                  }

                  return null;
                },
              ),

              if (!isStockIn)
                TextButton(
                  onPressed: saving
                      ? null
                      : () {
                          quantityController.text = product.quantity.toString();
                        },
                  child: const Text('Remove All Stock'),
                ),

              const SizedBox(height: 16),

              TextFormField(
                controller: descriptionController,
                enabled: !saving,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Reason (Optional)',
                  hintText: isStockIn
                      ? 'Example: New supplier delivery'
                      : 'Example: Sold or damaged goods',
                  border: const OutlineInputBorder(),
                ),
              ),

              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(color: AppColors.red),
                  ),
                ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: isStockIn ? AppColors.green : AppColors.red,
          ),
          onPressed: saving ? null : saveMovement,
          child: Text(
            saving
                ? 'Saving...'
                : isStockIn
                ? 'Add Stock'
                : 'Remove Stock',
          ),
        ),
      ],
    );
  }
}
