import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendra_wallet/data/database/app_database.dart';
import 'package:spendra_wallet/data/repositories/expense_repository.dart';

void main() {
  late AppDatabase db;
  late ExpenseRepository repository;
  late int foodCategoryId;
  late int transportCategoryId;

  setUp(() async {
    // Real SQL, in memory — no mocking needed. Seed runs via onCreate.
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = ExpenseRepository(db);

    final cats = await db.categoryDao.getAll();
    foodCategoryId = cats.firstWhere((c) => c.iconKey == 'food').id;
    transportCategoryId = cats.firstWhere((c) => c.iconKey == 'transport').id;
  });

  tearDown(() async => db.close());

  test('seeds 8 preset categories on create', () async {
    final cats = await db.categoryDao.getAll();
    expect(cats.length, 8);
    expect(cats.every((c) => c.isPreset), isTrue);
  });

  test('addExpense inserts and watchForMonth emits it with its category',
      () async {
    final now = DateTime.now();
    await repository.addExpense(
      amount: 42.5,
      categoryId: foodCategoryId,
      date: now,
      note: 'lunch',
    );

    final list = await repository.watchForMonth(now).first;
    expect(list.length, 1);
    expect(list.first.expense.amount, 42.5);
    expect(list.first.expense.note, 'lunch');
    expect(list.first.category.iconKey, 'food');
  });

  test('watchForMonth excludes other months', () async {
    final thisMonth = DateTime.now();
    final lastMonth = DateTime(thisMonth.year, thisMonth.month - 1, 15);

    await repository.addExpense(
        amount: 10, categoryId: foodCategoryId, date: thisMonth);
    await repository.addExpense(
        amount: 99, categoryId: foodCategoryId, date: lastMonth);

    final list = await repository.watchForMonth(thisMonth).first;
    expect(list.length, 1);
    expect(list.first.expense.amount, 10);
  });

  test('category filter narrows the list', () async {
    final now = DateTime.now();
    await repository.addExpense(
        amount: 10, categoryId: foodCategoryId, date: now);
    await repository.addExpense(
        amount: 20, categoryId: transportCategoryId, date: now);

    final onlyTransport = await repository
        .watchForMonth(now, categoryId: transportCategoryId)
        .first;
    expect(onlyTransport.length, 1);
    expect(onlyTransport.first.expense.amount, 20);
  });

  test('watchMonthTotal sums correctly and updates after delete', () async {
    final now = DateTime.now();
    final id1 = await repository.addExpense(
        amount: 30, categoryId: foodCategoryId, date: now);
    await repository.addExpense(
        amount: 70, categoryId: transportCategoryId, date: now);

    expect(await repository.watchMonthTotal(now).first, 100);

    await repository.deleteExpense(id1);
    expect(await repository.watchMonthTotal(now).first, 70);
  });

  test('watchCategoryTotals groups by category, largest first', () async {
    final now = DateTime.now();
    await repository.addExpense(
        amount: 10, categoryId: foodCategoryId, date: now);
    await repository.addExpense(
        amount: 15, categoryId: foodCategoryId, date: now);
    await repository.addExpense(
        amount: 100, categoryId: transportCategoryId, date: now);

    final totals = await repository.watchCategoryTotals(now).first;
    expect(totals.length, 2);
    expect(totals.first.category.iconKey, 'transport'); // 100 first
    expect(totals.first.total, 100);
    expect(totals.last.total, 25);
  });
}
