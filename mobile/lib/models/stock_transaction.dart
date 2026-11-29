enum StockTransactionType { stockIn, stockOut }

class StockTransaction {
  final String id;
  final String productId;
  final StockTransactionType type;
  final double quantity;
  final double previousQuantity;
  final double newQuantity;
  final String description;
  final DateTime date;

  const StockTransaction({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.previousQuantity,
    required this.newQuantity,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'type': type.name,
      'quantity': quantity,
      'previousQuantity': previousQuantity,
      'newQuantity': newQuantity,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory StockTransaction.fromJson(Map<String, dynamic> json) {
    return StockTransaction(
      id: json['id'],
      productId: json['productId'],
      type: StockTransactionType.values.byName(json['type']),
      quantity: (json['quantity'] as num).toDouble(),
      previousQuantity: (json['previousQuantity'] as num).toDouble(),
      newQuantity: (json['newQuantity'] as num).toDouble(),
      description: json['description'],
      date: DateTime.parse(json['date']),
    );
  }
}
