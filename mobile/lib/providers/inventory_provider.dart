import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/product.dart';
import '../models/stock_transaction.dart';
import '../services/database_service.dart';

class InventoryProvider extends ChangeNotifier {
  final DatabaseService _database = DatabaseService();

  List<Product> _products = [];
  List<StockTransaction> _stockTransactions = [];

  bool _isLoading = false;
  bool _isSaving = false;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  List<Product> get products => List.unmodifiable(_products);

  List<StockTransaction> get stockTransactions =>
      List.unmodifiable(_stockTransactions);

  // =====================================
  // LOAD INVENTORY
  // =====================================

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final inventory = await _database.loadInventory();

      _products = List.of(inventory.products);

      _stockTransactions = List.of(inventory.stockTransactions);

      _sortProducts(_products);

      _stockTransactions.sort((a, b) => b.date.compareTo(a.date));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _sortProducts(List<Product> products) {
    products.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }

  // =====================================
  // INVENTORY STATISTICS
  // =====================================

  int get totalProducts => _products.length;

  List<Product> get lowStockProducts {
    return _products.where((product) => product.isLowStock).toList();
  }

  List<Product> get outOfStockProducts {
    return _products.where((product) => product.isOutOfStock).toList();
  }

  List<Product> get restockProducts {
    return _products
        .where((product) => product.isLowStock || product.isOutOfStock)
        .toList();
  }

  int get lowStockCount => lowStockProducts.length;

  int get outOfStockCount => outOfStockProducts.length;

  int get restockCount => restockProducts.length;

  double get totalInventoryValue {
    return _products.fold<double>(
      0.0,
      (sum, product) => sum + product.inventoryValue,
    );
  }

  double get totalPotentialRevenue {
    return _products.fold<double>(
      0.0,
      (sum, product) => sum + product.potentialRevenue,
    );
  }

  double get totalPotentialProfit {
    return _products.fold<double>(
      0.0,
      (sum, product) => sum + product.potentialProfit,
    );
  }

  double get averageProfitMargin {
    if (totalPotentialRevenue <= 0) {
      return 0;
    }

    return (totalPotentialProfit / totalPotentialRevenue) * 100;
  }

  // =====================================
  // PRODUCT CATEGORIES
  // =====================================

  static const List<String> defaultCategories = [
    'Grocery',
    'Snacks',
    'Beverages',
    'Dairy',
    'Fruits & Vegetables',
    'Personal Care',
    'Household',
    'Stationery',
    'Electronics',
    'Other',
  ];

  static const List<String> defaultUnits = [
    'Piece',
    'Packet',
    'Kilogram',
    'Gram',
    'Litre',
    'Millilitre',
    'Bottle',
    'Box',
    'Dozen',
    'Other',
  ];

  List<String> get categories {
    final values = <String>{
      ...defaultCategories,
      ..._products.map((p) => p.category),
    }.toList();

    values.sort();

    return values;
  }

  // =====================================
  // SEARCH AND FILTER
  // =====================================

  Product? getProductById(String id) {
    for (final product in _products) {
      if (product.id == id) {
        return product;
      }
    }

    return null;
  }

  List<Product> searchProducts(
    String query, {
    String category = 'All',
    String stockFilter = 'All',
  }) {
    final search = query.trim().toLowerCase();

    return _products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(search) ||
          product.category.toLowerCase().contains(search);

      final matchesCategory = category == 'All' || product.category == category;

      bool matchesStock = true;

      if (stockFilter == 'Low stock') {
        matchesStock = product.isLowStock;
      } else if (stockFilter == 'Out of stock') {
        matchesStock = product.isOutOfStock;
      } else if (stockFilter == 'In stock') {
        matchesStock = !product.isLowStock && !product.isOutOfStock;
      } else if (stockFilter == 'Needs restocking') {
        matchesStock = product.isLowStock || product.isOutOfStock;
      }

      return matchesSearch && matchesCategory && matchesStock;
    }).toList();
  }

  // =====================================
  // VALIDATION
  // =====================================

  void _validateNumber(
    double value,
    String field, {
    bool allowZero = true,
    int decimalPlaces = 2,
  }) {
    if (!value.isFinite ||
        value < 0 ||
        value > 1000000000 ||
        (!allowZero && value == 0)) {
      throw ArgumentError('Invalid $field');
    }

    final factor = decimalPlaces == 3 ? 1000 : 100;

    final scaled = value * factor;

    if ((scaled - scaled.round()).abs() > 0.0001) {
      throw ArgumentError(
        '$field supports up to $decimalPlaces decimal places',
      );
    }
  }

  void _validateProduct({
    required String name,
    required String category,
    required String unit,
    required double purchasePrice,
    required double sellingPrice,
    required double lowStockThreshold,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError('Product name is required');
    }

    if (category.trim().isEmpty) {
      throw ArgumentError('Category is required');
    }

    if (unit.trim().isEmpty) {
      throw ArgumentError('Measurement unit is required');
    }

    _validateNumber(purchasePrice, 'purchase price');

    _validateNumber(sellingPrice, 'selling price');

    _validateNumber(lowStockThreshold, 'low-stock threshold', decimalPlaces: 3);
  }

  double _roundQuantity(double quantity) {
    return (quantity * 1000).round() / 1000;
  }

  double _roundPrice(double price) {
    return (price * 100).round() / 100;
  }

  void _beginSaving() {
    if (_isLoading || _isSaving) {
      throw StateError('Another inventory operation is in progress');
    }

    _isSaving = true;
    notifyListeners();
  }

  void _finishSaving() {
    _isSaving = false;
    notifyListeners();
  }

  // =====================================
  // ADD PRODUCT
  // =====================================

  Future<void> addProduct({
    required String name,
    required String category,
    required String unit,
    required double purchasePrice,
    required double sellingPrice,
    required double quantity,
    required double lowStockThreshold,
  }) async {
    _validateProduct(
      name: name,
      category: category,
      unit: unit,
      purchasePrice: purchasePrice,
      sellingPrice: sellingPrice,
      lowStockThreshold: lowStockThreshold,
    );

    _validateNumber(quantity, 'quantity', decimalPlaces: 3);

    _beginSaving();

    try {
      final now = DateTime.now();

      final product = Product(
        id: const Uuid().v4(),
        name: name.trim(),
        category: category.trim(),
        unit: unit.trim(),
        purchasePrice: _roundPrice(purchasePrice),
        sellingPrice: _roundPrice(sellingPrice),
        quantity: _roundQuantity(quantity),
        lowStockThreshold: _roundQuantity(lowStockThreshold),
        createdAt: now,
        updatedAt: now,
      );

      final updatedProducts = [..._products, product];

      _sortProducts(updatedProducts);

      final updatedTransactions = [..._stockTransactions];

      if (product.quantity > 0) {
        updatedTransactions.insert(
          0,
          StockTransaction(
            id: const Uuid().v4(),
            productId: product.id,
            type: StockTransactionType.stockIn,
            quantity: product.quantity,
            previousQuantity: 0,
            newQuantity: product.quantity,
            description: 'Opening stock',
            date: now,
          ),
        );
      }

      await _database.saveInventory(
        products: updatedProducts,
        stockTransactions: updatedTransactions,
      );

      _products = updatedProducts;
      _stockTransactions = updatedTransactions;
    } finally {
      _finishSaving();
    }
  }

  // =====================================
  // EDIT PRODUCT
  // =====================================

  Future<void> updateProduct({
    required String id,
    required String name,
    required String category,
    required String unit,
    required double purchasePrice,
    required double sellingPrice,
    required double lowStockThreshold,
  }) async {
    _validateProduct(
      name: name,
      category: category,
      unit: unit,
      purchasePrice: purchasePrice,
      sellingPrice: sellingPrice,
      lowStockThreshold: lowStockThreshold,
    );

    _beginSaving();

    try {
      final product = getProductById(id);

      if (product == null) {
        throw ArgumentError('Product not found');
      }

      if (unit.trim() != product.unit &&
          getProductTransactions(id).isNotEmpty) {
        throw ArgumentError(
          'Cannot change the unit of a product with stock history',
        );
      }

      final updatedProduct = product.copyWith(
        name: name.trim(),
        category: category.trim(),
        unit: unit.trim(),
        purchasePrice: _roundPrice(purchasePrice),
        sellingPrice: _roundPrice(sellingPrice),
        lowStockThreshold: _roundQuantity(lowStockThreshold),
        updatedAt: DateTime.now(),
      );

      final updatedProducts = _products.map((p) {
        return p.id == id ? updatedProduct : p;
      }).toList();

      _sortProducts(updatedProducts);

      await _database.saveInventory(
        products: updatedProducts,
        stockTransactions: _stockTransactions,
      );

      _products = updatedProducts;
    } finally {
      _finishSaving();
    }
  }

  // =====================================
  // STOCK MOVEMENT
  // =====================================

  Future<void> recordStockMovement({
    required String productId,
    required double quantity,
    required StockTransactionType type,
    String description = '',
  }) async {
    _validateNumber(quantity, 'quantity', allowZero: false, decimalPlaces: 3);

    final movementQuantity = _roundQuantity(quantity);

    if (movementQuantity <= 0) {
      throw ArgumentError('Quantity must be positive');
    }

    _beginSaving();

    try {
      final product = getProductById(productId);

      if (product == null) {
        throw ArgumentError('Product not found');
      }

      final previousQuantity = product.quantity;

      final previousUnits = (previousQuantity * 1000).round();

      final movementUnits = (movementQuantity * 1000).round();

      if (type == StockTransactionType.stockOut &&
          movementUnits > previousUnits) {
        throw ArgumentError('Insufficient stock available');
      }

      final newUnits = type == StockTransactionType.stockIn
          ? previousUnits + movementUnits
          : previousUnits - movementUnits;

      final newQuantity = newUnits / 1000;

      if (newQuantity > 1000000000) {
        throw ArgumentError('Maximum stock quantity exceeded');
      }

      final now = DateTime.now();

      final updatedProduct = product.copyWith(
        quantity: newQuantity,
        updatedAt: now,
      );

      final transaction = StockTransaction(
        id: const Uuid().v4(),
        productId: productId,
        type: type,
        quantity: movementQuantity,
        previousQuantity: previousQuantity,
        newQuantity: newQuantity,
        description: description.trim().isEmpty
            ? type == StockTransactionType.stockIn
                  ? 'Stock added'
                  : 'Stock removed'
            : description.trim(),
        date: now,
      );

      final updatedProducts = _products.map((p) {
        return p.id == productId ? updatedProduct : p;
      }).toList();

      final updatedTransactions = [transaction, ..._stockTransactions];

      await _database.saveInventory(
        products: updatedProducts,
        stockTransactions: updatedTransactions,
      );

      _products = updatedProducts;
      _stockTransactions = updatedTransactions;
    } finally {
      _finishSaving();
    }
  }

  // =====================================
  // STOCK IN
  // =====================================

  Future<void> addStock({
    required String productId,
    required double quantity,
    String description = '',
  }) async {
    await recordStockMovement(
      productId: productId,
      quantity: quantity,
      type: StockTransactionType.stockIn,
      description: description,
    );
  }

  // =====================================
  // STOCK OUT
  // =====================================

  Future<void> removeStock({
    required String productId,
    required double quantity,
    String description = '',
  }) async {
    await recordStockMovement(
      productId: productId,
      quantity: quantity,
      type: StockTransactionType.stockOut,
      description: description,
    );
  }

  // =====================================
  // PRODUCT STOCK HISTORY
  // =====================================

  List<StockTransaction> getProductTransactions(String productId) {
    return _stockTransactions
        .where((transaction) => transaction.productId == productId)
        .toList();
  }

  List<StockTransaction> get todayStockTransactions {
    final now = DateTime.now();

    return _stockTransactions.where((transaction) {
      final date = transaction.date.toLocal();

      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).toList();
  }

  int get todayStockMovementCount => todayStockTransactions.length;
}
