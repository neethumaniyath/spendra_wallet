import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:spendra_wallet/data/database/app_database.dart';
import 'package:spendra_wallet/data/repositories/category_repository.dart';
import 'package:spendra_wallet/data/repositories/expense_repository.dart';
import 'package:spendra_wallet/data/repositories/settings_repository.dart';
import 'package:spendra_wallet/presentation/expenses/screens/add_expense_screen.dart';
import 'package:spendra_wallet/presentation/settings/cubit/settings_cubit.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() async => db.close());

  /// Builds the screen exactly as it lives in the real app:
  /// repositories above, app-scoped SettingsCubit, and a router
  /// (the screen calls context.pop(), which needs GoRouter).
  Widget buildSubject() {
    final router = GoRouter(
      initialLocation: '/add',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('HOME')),
          routes: [
            GoRoute(
              path: 'add',
              builder: (_, _) => const AddExpenseScreen(),
            ),
          ],
        ),
      ],
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => ExpenseRepository(db)),
        RepositoryProvider(create: (_) => CategoryRepository(db)),
        RepositoryProvider(create: (_) => SettingsRepository(db)),
      ],
      child: BlocProvider(
        create: (context) => SettingsCubit(
          repository: context.read<SettingsRepository>(),
        ),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
  }

  /// Disposes the widget tree inside the test so drift's stream-cleanup
  /// timer fires before the framework checks for pending timers.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100)); // advance fake clock
  }

  group('AddExpenseScreen', () {
    testWidgets('save button is disabled until the form is valid',
            (tester) async {
          await tester.pumpWidget(buildSubject());
          await tester.pumpAndSettle(); // let categories stream load

          final button = tester.widget<FilledButton>(find.byType(FilledButton));
          expect(button.onPressed, isNull); // disabled

          // Amount alone is not enough — category still missing.
          await tester.enterText(find.byType(TextField).first, '25.50');
          await tester.pump();
          expect(
            tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
            isNull,
          );

          // Pick a seeded category — now valid.
          await tester.tap(find.text('Food & Drinks'));
          await tester.pump();
          expect(
            tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
            isNotNull,
          );

          await disposeTree(tester);
        });

    testWidgets('valid save persists the expense and pops the screen',
            (tester) async {
          await tester.pumpWidget(buildSubject());
          await tester.pumpAndSettle();

          await tester.enterText(find.byType(TextField).first, '99.90');
          await tester.tap(find.text('Transport'));
          await tester.pump();
          await tester.tap(find.text('Save Expense'));
          await tester.pumpAndSettle();

          // Screen popped back to home...
          expect(find.text('HOME'), findsOneWidget);

          // ...and the expense is really in the database.
          // runAsync escapes the fake-async zone so real DB I/O can complete;
          // a bare await on the stream would hang forever in a widget test.
          await tester.runAsync(() async {
            final saved =
            await ExpenseRepository(db).watchForMonth(DateTime.now()).first;
            expect(saved.length, 1);
            expect(saved.first.expense.amount, 99.90);
            expect(saved.first.category.name, 'Transport');
          });

          await disposeTree(tester);
        });

    testWidgets('shows all seeded categories as chips', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      for (final name in ['Food & Drinks', 'Transport', 'Shopping', 'Bills']) {
        expect(find.text(name), findsOneWidget);
      }

      await disposeTree(tester);
    });
  });
}