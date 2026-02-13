import 'package:budget_buddy/db/app_database.dart';
import 'package:budget_buddy/models/budget.dart';

class BudgetRepository {
  Future<List<Budget>> listActive() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('budgets', where: 'is_active = 1', orderBy: 'id DESC');
    return rows.map((e) => Budget.fromMap(e)).toList();
  }

  Future<int> upsertMonthlyBudget({
    required int categoryId,
    required double amountLimit,
    required DateTime startDate,
  }) async {
    final db = await AppDatabase.instance.db;

    final existing = await db.query(
      'budgets',
      where: 'category_id = ? AND period_type = ? AND is_active = 1',
      whereArgs: [categoryId, 'monthly'],
      limit: 1,
    );

    final data = Budget(
      categoryId: categoryId,
      amountLimit: amountLimit,
      periodType: 'monthly',
      startDate: startDate,
      endDate: null,
      currentSpent: 0,
      isActive: 1,
    ).toMap();

    // IMPORTANT: ne pas toucher à la colonne id
    data.remove('id');

    if (existing.isEmpty) {
      return db.insert('budgets', data);
    } else {
      final id = existing.first['id'] as int;
      return db.update('budgets', data, where: 'id = ?', whereArgs: [id]);
    }
  }
}
