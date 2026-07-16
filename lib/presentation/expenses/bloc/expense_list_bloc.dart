import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/daos/expense_dao.dart';
import '../../../data/repositories/expense_repository.dart';

// ---------------- Events ----------------

sealed class ExpenseListEvent extends Equatable {
  const ExpenseListEvent();
  @override
  List<Object?> get props => [];
}

/// Start listening to the DB stream for the current month/filter.
final class ExpenseListSubscribed extends ExpenseListEvent {
  const ExpenseListSubscribed();
}

final class ExpenseListMonthChanged extends ExpenseListEvent {
  final DateTime month;
  const ExpenseListMonthChanged(this.month);
  @override
  List<Object?> get props => [month];
}

final class ExpenseListCategoryFilterChanged extends ExpenseListEvent {
  /// null clears the filter.
  final int? categoryId;
  const ExpenseListCategoryFilterChanged(this.categoryId);
  @override
  List<Object?> get props => [categoryId];
}

final class ExpenseListItemDeleted extends ExpenseListEvent {
  final int expenseId;
  const ExpenseListItemDeleted(this.expenseId);
  @override
  List<Object?> get props => [expenseId];
}

/// Re-inserts a just-deleted expense (snackbar Undo).
final class ExpenseListItemRestored extends ExpenseListEvent {
  final Expense expense;
  const ExpenseListItemRestored(this.expense);
  @override
  List<Object?> get props => [expense];
}

// ---------------- State ----------------

enum ExpenseListStatus { initial, loading, success, failure }

final class ExpenseListState extends Equatable {
  final ExpenseListStatus status;
  final List<ExpenseWithCategory> expenses;
  final DateTime month;
  final int? categoryFilter;
  final String? errorMessage;

  ExpenseListState({
    this.status = ExpenseListStatus.initial,
    this.expenses = const [],
    DateTime? month,
    this.categoryFilter,
    this.errorMessage,
  }) : month = month ?? DateTime(DateTime.now().year, DateTime.now().month);

  ExpenseListState copyWith({
    ExpenseListStatus? status,
    List<ExpenseWithCategory>? expenses,
    DateTime? month,
    int? Function()? categoryFilter, // callable => can set to null explicitly
    String? errorMessage,
  }) {
    return ExpenseListState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      month: month ?? this.month,
      categoryFilter:
      categoryFilter != null ? categoryFilter() : this.categoryFilter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, expenses, month, categoryFilter, errorMessage];
}

// ---------------- Bloc ----------------

class ExpenseListBloc extends Bloc<ExpenseListEvent, ExpenseListState> {
  final ExpenseRepository _repository;

  ExpenseListBloc({required ExpenseRepository repository})
      : _repository = repository,
        super(ExpenseListState()) {
    on<ExpenseListSubscribed>(_onSubscribed, transformer: restartable());
    on<ExpenseListMonthChanged>(_onMonthChanged);
    on<ExpenseListCategoryFilterChanged>(_onFilterChanged);
    on<ExpenseListItemDeleted>(_onDeleted);
    on<ExpenseListItemRestored>(_onRestored);
  }

  Future<void> _onSubscribed(
      ExpenseListSubscribed event,
      Emitter<ExpenseListState> emit,
      ) async {
    emit(state.copyWith(status: ExpenseListStatus.loading));
    await emit.forEach<List<ExpenseWithCategory>>(
      _repository.watchForMonth(state.month, categoryId: state.categoryFilter),
      onData: (expenses) => state.copyWith(
        status: ExpenseListStatus.success,
        expenses: expenses,
      ),
      onError: (error, _) => state.copyWith(
        status: ExpenseListStatus.failure,
        errorMessage: error.toString(),
      ),
    );
  }

  void _onMonthChanged(
      ExpenseListMonthChanged event,
      Emitter<ExpenseListState> emit,
      ) {
    emit(state.copyWith(month: event.month));
    add(const ExpenseListSubscribed()); // restartable() cancels the old stream
  }

  void _onFilterChanged(
      ExpenseListCategoryFilterChanged event,
      Emitter<ExpenseListState> emit,
      ) {
    emit(state.copyWith(categoryFilter: () => event.categoryId));
    add(const ExpenseListSubscribed());
  }

  Future<void> _onDeleted(
      ExpenseListItemDeleted event,
      Emitter<ExpenseListState> emit,
      ) async {
    try {
      await _repository.deleteExpense(event.expenseId);
      // No emit needed: the drift stream fires and updates the list.
    } catch (e) {
      emit(state.copyWith(
        status: ExpenseListStatus.failure,
        errorMessage: 'Could not delete expense',
      ));
    }
  }

  Future<void> _onRestored(
      ExpenseListItemRestored event,
      Emitter<ExpenseListState> emit,
      ) async {
    await _repository.addExpense(
      amount: event.expense.amount,
      categoryId: event.expense.categoryId,
      date: event.expense.date,
      note: event.expense.note,
    );
    // Stream updates the list automatically.
  }
}
