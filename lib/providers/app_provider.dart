import 'package:flutter/material.dart';
import 'package:budget_buddy/models/category.dart';
import 'package:budget_buddy/models/transaction_item.dart';
import 'package:budget_buddy/models/budget.dart';
import 'package:budget_buddy/repositories/category_repository.dart';
import 'package:budget_buddy/repositories/transaction_repository.dart';
import 'package:budget_buddy/repositories/budget_repository.dart';
import 'package:budget_buddy/utils/date_utils.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class AppProvider extends ChangeNotifier {
  final _catRepo = CategoryRepository();
  final _txRepo = TransactionRepository();
  final _budgetRepo = BudgetRepository();

  List<Category> categories = [];
  List<TransactionItem> transactions = [];
  List<Budget> budgets = [];

  double monthIncome = 0;
  double monthExpense = 0;
  double balance = 0;

  bool loading = true;

  Future<void> init() async {
    loading = true;
    notifyListeners();

    categories = await _catRepo.getAll();
    transactions = await _txRepo.listAll();
    budgets = await _budgetRepo.listActive();

    await _recalcDashboard();

    loading = false;
    notifyListeners();
  }

    Future<void> recalcForMonth(DateTime monthStart) async {
    final start = DateTime(monthStart.year, monthStart.month, 1);
    final end = DateTime(monthStart.year, monthStart.month + 1, 1).subtract(const Duration(days: 1));

    monthIncome = await _txRepo.sumByTypeInRange(type: 'income', start: start, end: end);
    monthExpense = await _txRepo.sumByTypeInRange(type: 'expense', start: start, end: end);
    balance = monthIncome - monthExpense;

    notifyListeners();
  }

    Future<void> _recalcDashboard() async {
    await recalcForMonth(DateTime.now());
  }


  Category? categoryById(int id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> addTransaction(TransactionItem item) async {
    await _txRepo.insert(item);
    transactions = await _txRepo.listAll();
    await _recalcDashboard();
    notifyListeners();
  }

  Future<void> deleteTransaction(int id) async {
    await _txRepo.delete(id);
    transactions = await _txRepo.listAll();
    await _recalcDashboard();
    notifyListeners();
  }

  Future<void> setMonthlyBudget(int categoryId, double limit) async {
    final start = DateUtilsX.startOfMonth(DateTime.now());
    await _budgetRepo.upsertMonthlyBudget(categoryId: categoryId, amountLimit: limit, startDate: start);
    budgets = await _budgetRepo.listActive();
    notifyListeners();
  }

  Future<double> budgetSpentForCategoryThisMonth(int categoryId) async {
    final now = DateTime.now();
    final start = DateUtilsX.startOfMonth(now);
    final end = DateUtilsX.endOfMonth(now);
    return _txRepo.sumExpenseByCategoryInRange(categoryId: categoryId, start: start, end: end);
  }

    Future<double> budgetSpentForCategoryInMonth(int categoryId, DateTime monthStart) async {
    final start = DateTime(monthStart.year, monthStart.month, 1);
    final end = DateTime(monthStart.year, monthStart.month + 1, 1).subtract(const Duration(days: 1));

    return _txRepo.sumExpenseByCategoryInRange(categoryId: categoryId, start: start, end: end);
  }

  Future<void> updateTransaction(TransactionItem item) async {
  await _txRepo.update(item);
  transactions = await _txRepo.listAll();

  // recalcul dashboard (selon ton système de mois)
  await _recalcDashboard();

  notifyListeners();
}


  Future<void> refreshTransactionsFiltered({
    DateTime? start,
    DateTime? end,
    String? type,
    int? categoryId,
  }) async {
    transactions = await _txRepo.listFiltered(
      start: start,
      end: end,
      type: type,
      categoryId: categoryId,
    );
    notifyListeners();
  }

    Future<String> exportCsv() async {
    // CSV simple : id,title,amount,date,category,type,description
    final buffer = StringBuffer();
    buffer.writeln('id,title,amount,date,category,type,description');

    for (final t in transactions) {
      final cat = categoryById(t.categoryId);
      final safeTitle = t.title.replaceAll('"', '""');
      final safeDesc = (t.description ?? '').replaceAll('"', '""');
      buffer.writeln(
        '${t.id},"$safeTitle",${t.amount},"${t.date.toIso8601String()}","${cat?.name ?? ''}","${t.transactionType}","$safeDesc"',
      );
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/transactions_export.csv');
    await file.writeAsString(buffer.toString(), flush: true);

    return file.path;
  }

}
