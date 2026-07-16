import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/database/daos/expense_dao.dart';
import '../../../data/repositories/expense_repository.dart';

final class ChartsState extends Equatable {
  final List<CategoryTotal> categoryTotals;
  final List<({DateTime month, double total})> trend;
  final bool isLoading;

  const ChartsState({
    this.categoryTotals = const [],
    this.trend = const [],
    this.isLoading = true,
  });

  double get monthTotal =>
      categoryTotals.fold(0, (sum, ct) => sum + ct.total);

  ChartsState copyWith({
    List<CategoryTotal>? categoryTotals,
    List<({DateTime month, double total})>? trend,
    bool? isLoading,
  }) {
    return ChartsState(
      categoryTotals: categoryTotals ?? this.categoryTotals,
      trend: trend ?? this.trend,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [categoryTotals, trend, isLoading];
}

class ChartsCubit extends Cubit<ChartsState> {
  final ExpenseRepository _repository;
  StreamSubscription<List<CategoryTotal>>? _subscription;

  ChartsCubit({required ExpenseRepository repository})
      : _repository = repository,
        super(const ChartsState()) {
    final month = DateTime(DateTime.now().year, DateTime.now().month);

    // Live: pie chart reacts to changes in the current month.
    _subscription = _repository.watchCategoryTotals(month).listen(
          (totals) =>
          emit(state.copyWith(categoryTotals: totals, isLoading: false)),
    );

    // One-shot: 6-month history doesn't change while the screen is open.
    _loadTrend();
  }

  Future<void> _loadTrend() async {
    final trend = await _repository.monthlyTotals(months: 6);
    if (!isClosed) emit(state.copyWith(trend: trend, isLoading: false));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
