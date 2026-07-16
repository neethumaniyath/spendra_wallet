import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendra_wallet/data/database/app_database.dart';
import 'package:spendra_wallet/data/repositories/expense_repository.dart';
import 'package:spendra_wallet/presentation/expenses/bloc/expense_list_bloc.dart';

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

  group('ExpenseListBloc', () {
    blocTest<ExpenseListBloc, ExpenseListState>(
      'subscribed emits loading then success with this month\'s expenses',
      setUp: () async {
        await repository.addExpense(
            amount: 25, categoryId: foodId, date: now);
      },
      build: () => ExpenseListBloc(repository: repository),
      act: (bloc) => bloc.add(const ExpenseListSubscribed()),
      wait: const Duration(milliseconds: 100),
      verify: (bloc) {
        expect(bloc.state.status, ExpenseListStatus.success);
        expect(bloc.state.expenses.length, 1);
        expect(bloc.state.expenses.first.expense.amount, 25);
      },
    );

    blocTest<ExpenseListBloc, ExpenseListState>(
      'month change restarts stream and shows the other month',
      setUp: () async {
        final lastMonth = DateTime(now.year, now.month - 1, 10);
        await repository.addExpense(
            amount: 10, categoryId: foodId, date: now);
        await repository.addExpense(
            amount: 77, categoryId: foodId, date: lastMonth);
      },
      build: () => ExpenseListBloc(repository: repository),
      act: (bloc) async {
        bloc.add(const ExpenseListSubscribed());
        await Future<void>.delayed(const Duration(milliseconds: 100));
        bloc.add(
            ExpenseListMonthChanged(DateTime(now.year, now.month - 1)));
      },
      wait: const Duration(milliseconds: 150),
      verify: (bloc) {
        expect(bloc.state.expenses.length, 1);
        expect(bloc.state.expenses.first.expense.amount, 77);
      },
    );

    blocTest<ExpenseListBloc, ExpenseListState>(
      'category filter narrows the stream',
      setUp: () async {
        await repository.addExpense(
            amount: 10, categoryId: foodId, date: now);
        await repository.addExpense(
            amount: 20, categoryId: transportId, date: now);
      },
      build: () => ExpenseListBloc(repository: repository),
      act: (bloc) async {
        bloc.add(const ExpenseListSubscribed());
        await Future<void>.delayed(const Duration(milliseconds: 100));
        bloc.add(ExpenseListCategoryFilterChanged(transportId));
      },
      wait: const Duration(milliseconds: 150),
      verify: (bloc) {
        expect(bloc.state.expenses.length, 1);
        expect(bloc.state.expenses.first.expense.amount, 20);
      },
    );

    blocTest<ExpenseListBloc, ExpenseListState>(
      'delete removes from the live list; restore brings it back',
      build: () => ExpenseListBloc(repository: repository),
      act: (bloc) async {
        final id = await repository.addExpense(
            amount: 42, categoryId: foodId, date: now);
        bloc.add(const ExpenseListSubscribed());
        await Future<void>.delayed(const Duration(milliseconds: 100));

        bloc.add(ExpenseListItemDeleted(id));
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(bloc.state.expenses, isEmpty);

        final deleted = Expense(
          id: id,
          amount: 42,
          categoryId: foodId,
          date: now,
          note: null,
          createdAt: now,
        );
        bloc.add(ExpenseListItemRestored(deleted));
      },
      wait: const Duration(milliseconds: 150),
      verify: (bloc) {
        expect(bloc.state.expenses.length, 1);
        expect(bloc.state.expenses.first.expense.amount, 42);
      },
    );
  });
}
