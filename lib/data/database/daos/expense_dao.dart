import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'expense_dao.g.dart';

/// Expense joined with its category, ready for the UI.
class ExpenseWithCategory {
  final Expense expense;
  final Category category;
  const ExpenseWithCategory(this.expense, this.category);
}

/// One slice of the "spending by category" breakdown.
class CategoryTotal {
  final Category category;
  final double total;
  const CategoryTotal(this.category, this.total);
}

@DriftAccessor(tables: [Expenses, Categories])
class ExpenseDao extends DatabaseAccessor<AppDatabase> with _$ExpenseDaoMixin {
  ExpenseDao(super.db);

  ({DateTime start, DateTime end}) _monthRange(DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    return (start: start, end: end);
  }

  /// Live list of expenses for a month (newest first), optionally
  /// filtered by category, each joined with its category row.
  Stream<List<ExpenseWithCategory>> watchForMonth(
    DateTime month, {
    int? categoryId,
  }) {
    final range = _monthRange(month);
    final query = select(expenses).join([
      innerJoin(categories, categories.id.equalsExp(expenses.categoryId)),
    ])
      ..where(expenses.date.isBiggerOrEqualValue(range.start) &
          expenses.date.isSmallerThanValue(range.end))
      ..orderBy([OrderingTerm.desc(expenses.date)]);

    if (categoryId != null) {
      query.where(expenses.categoryId.equals(categoryId));
    }

    return query.watch().map((rows) => rows
        .map((row) => ExpenseWithCategory(
              row.readTable(expenses),
              row.readTable(categories),
            ))
        .toList());
  }

  /// Live total spent in a month.
  Stream<double> watchMonthTotal(DateTime month) {
    final range = _monthRange(month);
    final sum = expenses.amount.sum();
    final query = selectOnly(expenses)
      ..addColumns([sum])
      ..where(expenses.date.isBiggerOrEqualValue(range.start) &
          expenses.date.isSmallerThanValue(range.end));
    return query.watchSingle().map((row) => row.read(sum) ?? 0);
  }

  /// Live per-category totals for a month (for the pie chart / breakdown).
  /// Live per-category totals for a month (for the pie chart / breakdown).
  Stream<List<CategoryTotal>> watchCategoryTotals(DateTime month) {
    final range = _monthRange(month);
    final sum = expenses.amount.sum();
    final query = selectOnly(expenses).join([
      innerJoin(
        categories,
        categories.id.equalsExp(expenses.categoryId),
        useColumns: false,
      ),
    ])
      ..addColumns([sum, ...categories.$columns])
      ..where(expenses.date.isBiggerOrEqualValue(range.start) &
      expenses.date.isSmallerThanValue(range.end))
      ..groupBy([expenses.categoryId])
      ..orderBy([OrderingTerm.desc(sum)]);

    return query.watch().map((rows) => rows.map((row) {
      final category = Category(
        id: row.read(categories.id)!,
        name: row.read(categories.name)!,
        colorValue: row.read(categories.colorValue)!,
        iconKey: row.read(categories.iconKey)!,
        isPreset: row.read(categories.isPreset)!,
      );
      return CategoryTotal(category, row.read(sum) ?? 0);
    }).toList());
  }

  /// Totals for the last [months] months (for the trend line).
  Future<List<({DateTime month, double total})>> monthlyTotals(
      {int months = 6}) async {
    final now = DateTime.now();
    final result = <({DateTime month, double total})>[];
    for (var i = months - 1; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i);
      final range = _monthRange(m);
      final sum = expenses.amount.sum();
      final query = selectOnly(expenses)
        ..addColumns([sum])
        ..where(expenses.date.isBiggerOrEqualValue(range.start) &
            expenses.date.isSmallerThanValue(range.end));
      final row = await query.getSingle();
      result.add((month: m, total: row.read(sum) ?? 0));
    }
    return result;
  }

  Future<int> insertExpense(ExpensesCompanion entry) =>
      into(expenses).insert(entry);

  Future<bool> updateExpense(Expense expense) =>
      update(expenses).replace(expense);

  Future<Expense?> getById(int id) =>
      (select(expenses)..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<int> deleteExpense(int id) =>
      (delete(expenses)..where((e) => e.id.equals(id))).go();
}
