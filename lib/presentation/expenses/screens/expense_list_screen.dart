import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../bloc/expense_list_bloc.dart';
import '../widgets/expense_tile.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ExpenseListBloc(
            repository: context.read<ExpenseRepository>(),
          )..add(const ExpenseListSubscribed()), // start the stream immediately
        ),
        BlocProvider(
          create: (context) => CategoriesCubit(
            repository: context.read<CategoryRepository>(),
          ),
        ),
      ],
      child: const _ExpenseListView(),
    );
  }
}

class _ExpenseListView extends StatelessWidget {
  const _ExpenseListView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: Column(
        children: [
          const _MonthSwitcher(),
          const _CategoryFilterChips(),
          const Divider(height: 1),
          Expanded(
            child: BlocBuilder<ExpenseListBloc, ExpenseListState>(
              builder: (context, state) {
                switch (state.status) {
                  case ExpenseListStatus.initial:
                  case ExpenseListStatus.loading:
                    return const Center(child: CircularProgressIndicator());
                  case ExpenseListStatus.failure:
                    return Center(
                        child: Text(state.errorMessage ?? 'Something broke'));
                  case ExpenseListStatus.success:
                    if (state.expenses.isEmpty) {
                      return const Center(
                          child: Text('No expenses this month'));
                    }
                    return ListView.builder(
                      itemCount: state.expenses.length,
                      itemBuilder: (context, index) {
                        final item = state.expenses[index];
                        return Dismissible(
                          key: ValueKey(item.expense.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Theme.of(context).colorScheme.error,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete,
                                color: Colors.white),
                          ),
                          onDismissed: (_) =>
                              _deleteWithUndo(context, item.expense),
                          child: ExpenseTile(item: item),
                        );
                      },
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  void _deleteWithUndo(BuildContext context, Expense expense) {
    final bloc = context.read<ExpenseListBloc>();
    bloc.add(ExpenseListItemDeleted(expense.id));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Expense deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            // Note: restored expense gets a new id (fine for our purposes).
            onPressed: () => bloc.add(ExpenseListItemRestored(expense)),
          ),
        ),
      );
  }
}

class _MonthSwitcher extends StatelessWidget {
  const _MonthSwitcher();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ExpenseListBloc>();

    return BlocBuilder<ExpenseListBloc, ExpenseListState>(
      buildWhen: (prev, curr) => prev.month != curr.month,
      builder: (context, state) {
        final month = state.month;
        final now = DateTime.now();
        final isCurrentMonth =
            month.year == now.year && month.month == now.month;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => bloc.add(ExpenseListMonthChanged(
                  DateTime(month.year, month.month - 1))),
            ),
            SizedBox(
              width: 150,
              child: Text(
                DateFormat.yMMMM().format(month),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              // Don't navigate into the future.
              onPressed: isCurrentMonth
                  ? null
                  : () => bloc.add(ExpenseListMonthChanged(
                  DateTime(month.year, month.month + 1))),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryFilterChips extends StatelessWidget {
  const _CategoryFilterChips();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ExpenseListBloc>();

    return SizedBox(
      height: 48,
      child: BlocBuilder<CategoriesCubit, List<Category>>(
        builder: (context, categories) {
          return BlocBuilder<ExpenseListBloc, ExpenseListState>(
            buildWhen: (prev, curr) =>
            prev.categoryFilter != curr.categoryFilter,
            builder: (context, state) {
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: state.categoryFilter == null,
                      onSelected: (_) => bloc
                          .add(const ExpenseListCategoryFilterChanged(null)),
                    ),
                  ),
                  ...categories.map((c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(c.name),
                      selected: state.categoryFilter == c.id,
                      onSelected: (_) => bloc.add(
                          ExpenseListCategoryFilterChanged(c.id)),
                    ),
                  )),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
