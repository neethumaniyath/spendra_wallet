import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/daos/expense_dao.dart';

/// Presentation layer talks only to this class — never to DAOs directly.
class ExpenseRepository {
  final AppDatabase _db;
  ExpenseRepository(this._db);

  ExpenseDao get _dao => _db.expenseDao;

  Stream<List<ExpenseWithCategory>> watchForMonth(DateTime month,
          {int? categoryId}) =>
      _dao.watchForMonth(month, categoryId: categoryId);

  Stream<double> watchMonthTotal(DateTime month) =>
      _dao.watchMonthTotal(month);

  Stream<List<CategoryTotal>> watchCategoryTotals(DateTime month) =>
      _dao.watchCategoryTotals(month);

  Future<List<({DateTime month, double total})>> monthlyTotals(
          {int months = 6}) =>
      _dao.monthlyTotals(months: months);

  Future<int> addExpense({
    required double amount,
    required int categoryId,
    required DateTime date,
    String? note,
  }) {
    assert(amount > 0, 'Amount must be positive');
    return _dao.insertExpense(ExpensesCompanion.insert(
      amount: amount,
      categoryId: categoryId,
      date: date,
      note: Value(note),
    ));
  }

  Future<bool> updateExpense(Expense expense) => _dao.updateExpense(expense);

  Future<Expense?> getById(int id) => _dao.getById(id);

  Future<int> deleteExpense(int id) => _dao.deleteExpense(id);
}
