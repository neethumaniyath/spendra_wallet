import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendra_wallet/data/database/app_database.dart';
import 'package:spendra_wallet/data/repositories/expense_repository.dart';
import 'package:spendra_wallet/presentation/expenses/bloc/expense_form_cubit.dart';

void main() {
  late AppDatabase db;
  late ExpenseRepository repository;
  late int foodCategoryId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = ExpenseRepository(db);
    final cats = await db.categoryDao.getAll();
    foodCategoryId = cats.firstWhere((c) => c.iconKey == 'food').id;
  });

  tearDown(() async => db.close());

  group('ExpenseFormCubit', () {
    test('initial state is editing and invalid', () {
      final cubit = ExpenseFormCubit(repository: repository);
      expect(cubit.state.status, FormStatus.editing);
      expect(cubit.state.isValid, isFalse);
    });

    blocTest<ExpenseFormCubit, ExpenseFormState>(
      'amountChanged parses comma as decimal separator',
      build: () => ExpenseFormCubit(repository: repository),
      act: (cubit) => cubit.amountChanged('12,50'),
      verify: (cubit) => expect(cubit.state.amount, 12.5),
    );

    blocTest<ExpenseFormCubit, ExpenseFormState>(
      'submit without amount/category emits failure with message',
      build: () => ExpenseFormCubit(repository: repository),
      act: (cubit) => cubit.submit(),
      verify: (cubit) {
        expect(cubit.state.status, FormStatus.failure);
        expect(cubit.state.errorMessage, isNotNull);
      },
    );

    blocTest<ExpenseFormCubit, ExpenseFormState>(
      'valid submit goes submitting -> success and persists the expense',
      build: () => ExpenseFormCubit(repository: repository),
      act: (cubit) async {
        cubit.amountChanged('99.90');
        cubit.categorySelected(foodCategoryId);
        cubit.noteChanged('  groceries  ');
        await cubit.submit();
      },
      verify: (cubit) async {
        expect(cubit.state.status, FormStatus.success);

        // The expense really landed in the DB, with the note trimmed.
        final saved =
        await repository.watchForMonth(cubit.state.date).first;
        expect(saved.length, 1);
        expect(saved.first.expense.amount, 99.90);
        expect(saved.first.expense.note, 'groceries');
      },
    );

    blocTest<ExpenseFormCubit, ExpenseFormState>(
      'zero amount is invalid',
      build: () => ExpenseFormCubit(repository: repository),
      act: (cubit) {
        cubit.amountChanged('0');
        cubit.categorySelected(1);
      },
      verify: (cubit) => expect(cubit.state.isValid, isFalse),
    );
  });
}