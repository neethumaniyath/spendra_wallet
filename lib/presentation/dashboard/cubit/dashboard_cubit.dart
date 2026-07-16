import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/database/daos/expense_dao.dart';
import '../../../data/repositories/expense_repository.dart';

final class DashboardState extends Equatable {
  final double monthTotal;
  final List<CategoryTotal> categoryTotals;
  final List<ExpenseWithCategory> recentExpenses;
  final bool isLoading;

  const DashboardState({
    this.monthTotal = 0,
    this.categoryTotals = const [],
    this.recentExpenses = const [],
    this.isLoading = true,
  });

  DashboardState copyWith({
    double? monthTotal,
    List<CategoryTotal>? categoryTotals,
    List<ExpenseWithCategory>? recentExpenses,
    bool? isLoading,
  }) {
    return DashboardState(
      monthTotal: monthTotal ?? this.monthTotal,
      categoryTotals: categoryTotals ?? this.categoryTotals,
      recentExpenses: recentExpenses ?? this.recentExpenses,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props =>
      [monthTotal, categoryTotals, recentExpenses, isLoading];
}

/// Combines three live queries for the current month into one state.
/// Any add/edit/delete anywhere in the app updates this automatically.
class DashboardCubit extends Cubit<DashboardState> {
  final ExpenseRepository _repository;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  DashboardCubit({required ExpenseRepository repository})
      : _repository = repository,
        super(const DashboardState()) {
    final month = DateTime(DateTime.now().year, DateTime.now().month);

    _subscriptions.add(
      _repository.watchMonthTotal(month).listen(
            (total) =>
            emit(state.copyWith(monthTotal: total, isLoading: false)),
      ),
    );
    _subscriptions.add(
      _repository.watchCategoryTotals(month).listen(
            (totals) => emit(state.copyWith(categoryTotals: totals)),
      ),
    );
    _subscriptions.add(
      _repository.watchForMonth(month).listen(
            (expenses) => emit(
            state.copyWith(recentExpenses: expenses.take(5).toList())),
      ),
    );
  }

  @override
  Future<void> close() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    return super.close();
  }
}
