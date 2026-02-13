class Budget {
  final int? id;
  final int categoryId;
  final double amountLimit;
  final String periodType; // daily/weekly/monthly/yearly (on va utiliser monthly)
  final DateTime startDate;
  final DateTime? endDate;
  final double currentSpent;
  final int isActive;

  Budget({
    this.id,
    required this.categoryId,
    required this.amountLimit,
    required this.periodType,
    required this.startDate,
    this.endDate,
    this.currentSpent = 0,
    this.isActive = 1,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'category_id': categoryId,
        'amount_limit': amountLimit,
        'period_type': periodType,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'current_spent': currentSpent,
        'is_active': isActive,
      };

  factory Budget.fromMap(Map<String, Object?> m) => Budget(
        id: m['id'] as int?,
        categoryId: m['category_id'] as int,
        amountLimit: (m['amount_limit'] as num).toDouble(),
        periodType: m['period_type'] as String,
        startDate: DateTime.parse(m['start_date'] as String),
        endDate: (m['end_date'] as String?) != null ? DateTime.parse(m['end_date'] as String) : null,
        currentSpent: ((m['current_spent'] as num?) ?? 0).toDouble(),
        isActive: (m['is_active'] as int?) ?? 1,
      );
}
