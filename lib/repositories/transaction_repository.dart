import 'package:budget_buddy/db/app_database.dart';
import 'package:budget_buddy/models/transaction_item.dart';

class TransactionRepository {
  Future<int> insert(TransactionItem item) async {
    final db = await AppDatabase.instance.db;
    return db.insert('transactions', item.toMap());
  }

  Future<int> update(TransactionItem item) async {
    final db = await AppDatabase.instance.db;
    if (item.id == null) throw Exception('Transaction id is null');
    return db.update('transactions', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<TransactionItem?> getById(int id) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('transactions', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return TransactionItem.fromMap(rows.first);
  }

  Future<int> delete(int id) async {
    final db = await AppDatabase.instance.db;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TransactionItem>> listAll() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('transactions', orderBy: 'date DESC, id DESC');
    return rows.map((e) => TransactionItem.fromMap(e)).toList();
  }

  Future<List<TransactionItem>> listFiltered({
    DateTime? start,
    DateTime? end,
    String? type, // 'income'|'expense'
    int? categoryId,
    String orderBy = 'date DESC, id DESC',
  }) async {
    final db = await AppDatabase.instance.db;

    final where = <String>[];
    final args = <Object?>[];

    if (start != null) {
      where.add('date >= ?');
      args.add(start.toIso8601String());
    }
    if (end != null) {
      where.add('date <= ?');
      args.add(end.toIso8601String());
    }
    if (type != null && type.isNotEmpty) {
      where.add('transaction_type = ?');
      args.add(type);
    }
    if (categoryId != null) {
      where.add('category_id = ?');
      args.add(categoryId);
    }

    final rows = await db.query(
      'transactions',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: orderBy,
    );

    return rows.map((e) => TransactionItem.fromMap(e)).toList();
  }

  Future<double> sumByTypeInRange({
    required String type,
    required DateTime start,
    required DateTime end,
  }) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.rawQuery('''
SELECT COALESCE(SUM(amount),0) AS total
FROM transactions
WHERE transaction_type = ?
AND date >= ? AND date <= ?
''', [type, start.toIso8601String(), end.toIso8601String()]);
    return (rows.first['total'] as num).toDouble();
  }

  Future<double> sumExpenseByCategoryInRange({
    required int categoryId,
    required DateTime start,
    required DateTime end,
  }) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.rawQuery('''
SELECT COALESCE(SUM(amount),0) AS total
FROM transactions
WHERE transaction_type = 'expense'
AND category_id = ?
AND date >= ? AND date <= ?
''', [categoryId, start.toIso8601String(), end.toIso8601String()]);
    return (rows.first['total'] as num).toDouble();
  }
}
