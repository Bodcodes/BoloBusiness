
enum TransactionType { sale, expense }

class BusinessTransaction {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final DateTime date;

  const BusinessTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'date': date.toIso8601String(),
    };
  }

  factory BusinessTransaction.fromJson(
    Map<String, dynamic> json,
  ) {
    return BusinessTransaction(
      id: json['id'],
      title: json['title'],
      amount: (json['amount'] as num).toDouble(),
      type: TransactionType.values.byName(json['type']),
      date: DateTime.parse(json['date']),
    );
  }
}
