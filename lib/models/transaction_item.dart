class TransactionItem {
  final int? id;
  final String title;
  final double amount; // >= 0
  final DateTime date;
  final int categoryId;
  final String transactionType; // 'income' | 'expense'
  final String? paymentMethod;
  final String? description;

  TransactionItem({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.transactionType,
    this.paymentMethod,
    this.description,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'category_id': categoryId,
        'transaction_type': transactionType,
        'payment_method': paymentMethod,
        'description': description,
      };

  factory TransactionItem.fromMap(Map<String, Object?> m) => TransactionItem(
        id: m['id'] as int?,
        title: m['title'] as String,
        amount: (m['amount'] as num).toDouble(),
        date: DateTime.parse(m['date'] as String),
        categoryId: m['category_id'] as int,
        transactionType: m['transaction_type'] as String,
        paymentMethod: m['payment_method'] as String?,
        description: m['description'] as String?,
      );
}
