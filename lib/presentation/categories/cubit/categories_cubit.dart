import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/category_repository.dart';

/// Exposes the live list of categories. Used by the category picker
/// in the expense form now, and by Settings (custom categories) later.
class CategoriesCubit extends Cubit<List<Category>> {
  final CategoryRepository _repository;
  StreamSubscription<List<Category>>? _subscription;

  CategoriesCubit({required CategoryRepository repository})
      : _repository = repository,
        super(const []) {
    _subscription = _repository.watchAll().listen(emit);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
