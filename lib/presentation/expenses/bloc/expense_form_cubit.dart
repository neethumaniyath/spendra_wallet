import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/expense_repository.dart';

enum FormStatus { editing, submitting, success, failure }

final class ExpenseFormState extends Equatable {
  final FormStatus status;
  final double? amount;
  final int? categoryId;
  final DateTime date;
  final String note;
  final String? errorMessage;

  ExpenseFormState({
    this.status = FormStatus.editing,
    this.amount,
    this.categoryId,
    DateTime? date,
    this.note = '',
    this.errorMessage,
  }) : date = date ?? DateTime.now();

  bool get isValid => amount != null && amount! > 0 && categoryId != null;

  ExpenseFormState copyWith({
    FormStatus? status,
    double? amount,
    int? categoryId,
    DateTime? date,
    String? note,
    String? errorMessage,
  }) {
    return ExpenseFormState(
      status: status ?? this.status,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, amount, categoryId, date, note, errorMessage];
}

class ExpenseFormCubit extends Cubit<ExpenseFormState> {
  final ExpenseRepository _repository;

  ExpenseFormCubit({required ExpenseRepository repository})
      : _repository = repository,
        super(ExpenseFormState());

  void amountChanged(String raw) {
    final parsed = double.tryParse(raw.replaceAll(',', '.'));
    emit(state.copyWith(amount: parsed, status: FormStatus.editing));
  }

  void categorySelected(int categoryId) =>
      emit(state.copyWith(categoryId: categoryId, status: FormStatus.editing));

  void dateChanged(DateTime date) =>
      emit(state.copyWith(date: date, status: FormStatus.editing));

  void noteChanged(String note) =>
      emit(state.copyWith(note: note, status: FormStatus.editing));

  Future<void> submit() async {
    if (!state.isValid) {
      emit(state.copyWith(
        status: FormStatus.failure,
        errorMessage: 'Enter an amount and pick a category',
      ));
      return;
    }
    emit(state.copyWith(status: FormStatus.submitting));
    try {
      await _repository.addExpense(
        amount: state.amount!,
        categoryId: state.categoryId!,
        date: state.date,
        note: state.note.trim().isEmpty ? null : state.note.trim(),
      );
      emit(state.copyWith(status: FormStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: FormStatus.failure,
        errorMessage: 'Could not save expense',
      ));
    }
  }
}
