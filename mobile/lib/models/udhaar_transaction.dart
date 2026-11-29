
enum UdhaarTransactionType {
  credit,
  repayment,
}

class UdhaarTransaction {
  final String id;
  final String customerId;
  final double amount;
  final String description;
  final UdhaarTransactionType type;
  final DateTime date;

  const UdhaarTransaction({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.description,
    required this.type,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'amount': amount,
      'description': description,
      'type': type.name,
      'date': date.toIso8601String(),
    };
  }

  factory UdhaarTransaction.fromJson(
    Map<String, dynamic> json,
  ) {
    return UdhaarTransaction(
      id: json['id'],
      customerId: json['customerId'],
      amount: (json['amount'] as num).toDouble(),
      description: json['description'],
      type: UdhaarTransactionType.values.byName(
        json['type'],
      ),
      date: DateTime.parse(json['date']),
    );
  }
}
