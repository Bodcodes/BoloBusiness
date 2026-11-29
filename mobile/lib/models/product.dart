class Product {
  final String id;
  final String name;
  final String category;
  final String unit;
  final double purchasePrice;
  final double sellingPrice;
  final double quantity;
  final double lowStockThreshold;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.quantity,
    required this.lowStockThreshold,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOutOfStock => quantity <= 0;

  bool get isLowStock => quantity > 0 && quantity <= lowStockThreshold;

  double get inventoryValue => quantity * purchasePrice;

  double get potentialRevenue => quantity * sellingPrice;

  double get potentialProfit => quantity * (sellingPrice - purchasePrice);

  double get profitPerUnit => sellingPrice - purchasePrice;

  double get profitMargin {
    if (sellingPrice <= 0) {
      return 0;
    }

    return (profitPerUnit / sellingPrice) * 100;
  }

  String get stockStatus {
    if (isOutOfStock) {
      return 'Out of stock';
    }

    if (isLowStock) {
      return 'Low stock';
    }

    return 'In stock';
  }

  Product copyWith({
    String? name,
    String? category,
    String? unit,
    double? purchasePrice,
    double? sellingPrice,
    double? quantity,
    double? lowStockThreshold,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantity: quantity ?? this.quantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'quantity': quantity,
      'lowStockThreshold': lowStockThreshold,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      unit: json['unit'],
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      sellingPrice: (json['sellingPrice'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      lowStockThreshold: (json['lowStockThreshold'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
