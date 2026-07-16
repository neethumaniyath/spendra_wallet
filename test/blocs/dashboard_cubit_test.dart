import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendra_wallet/data/database/app_database.dart';
import 'package:spendra_wallet/data/repositories/expense_repository.dart';
import 'package:spendra_wallet/presentation/dashboard/cubit/dashboard_cubit.dart';

void main() {
  late AppDatabase db;
  late ExpenseRepository repository;
  late int foodId;
  late int transportId;
  final now = DateTime.now();

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = ExpenseRepository(db);
    final cats = await db.categoryDao.getAll();
    foodId = cats.firstWhere((c) => c.iconKey == 'food').id;
    transportId = cats.firstWhere((c) => c.iconKey == 'transport').id;
  });

  tearDown(() async => db.close());

  group('DashboardCubit', () {
    test('combines total, category breakdown, and recent expenses',
            () async {
          await repository.addExpense(amount: 30, categoryId: foodId, date: now);
          await repository.addExpense(
              amount: 70, categoryId: transportId, date: now);

          final cubit = DashboardCubit(repository: repository);
          // Give the three streams a moment to emit.
          await Future<void>.delayed(const Duration(milliseconds: 150));

          expect(cubit.state.isLoading, isFalse);
          expect(cubit.state.monthTotal, 100);
          expect(cubit.state.categoryTotals.length, 2);
          expect(cubit.state.categoryTotals.first.total, 70); // largest first
          expect(cubit.state.recentExpenses.length, 2);

          await cubit.close();
        });

    test('recent expenses is capped at 5', () async {
      for (var i = 0; i < 8; i++) {
        await repository.addExpense(
            amount: 1.0 + i, categoryId: foodId, date: now);
      }

      final cubit = DashboardCubit(repository: repository);
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(cubit.state.recentExpenses.length, 5);
      await cubit.close();
    });

    test('reacts live to a new expense added elsewhere', () async {
      final cubit = DashboardCubit(repository: repository);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(cubit.state.monthTotal, 0);

      // Simulates the Add Expense screen saving while dashboard is open.
      await repository.addExpense(amount: 55, categoryId: foodId, date: now);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(cubit.state.monthTotal, 55);
      expect(cubit.state.recentExpenses.length, 1);
      await cubit.close();
    });
  });
}
