import 'package:budget_buddy/db/app_database.dart';
import 'package:budget_buddy/models/category.dart';

class CategoryRepository {
  Future<List<Category>> getAll() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query(
      'categories',
      where: 'is_active = 1',
      orderBy: 'sort_order ASC',
    );
    return rows.map((e) => Category.fromMap(e)).toList();
  }
}
