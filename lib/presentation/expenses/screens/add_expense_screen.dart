import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/money.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../bloc/expense_form_cubit.dart';
import '../widgets/category_picker.dart';

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Blocs are created here (scoped to this screen) and receive their
    // repositories from the RepositoryProviders declared in main.dart.
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ExpenseFormCubit(
            repository: context.read<ExpenseRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => CategoriesCubit(
            repository: context.read<CategoryRepository>(),
          ),
        ),
      ],
      child: const _AddExpenseView(),
    );
  }
}

class _AddExpenseView extends StatelessWidget {
  const _AddExpenseView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ExpenseFormCubit>();

    // BlocConsumer = BlocBuilder (rebuild UI) + BlocListener (side effects).
    // listener: one-off effects — navigation, snackbars. builder: the UI.
    return BlocConsumer<ExpenseFormCubit, ExpenseFormState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          context.pop(); // saved — close the screen
        } else if (state.status == FormStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Add Expense')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                autofocus: true,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '${context.currency} ',
                  border: const OutlineInputBorder(),
                ),
                onChanged: cubit.amountChanged,
              ),
              const SizedBox(height: 20),
              Text('Category',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              CategoryPicker(
                selectedId: state.categoryId,
                onSelected: cubit.categorySelected,
              ),
              const SizedBox(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: Text(DateFormat.yMMMd().format(state.date)),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: state.date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) cubit.dateChanged(picked);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  border: OutlineInputBorder(),
                ),
                onChanged: cubit.noteChanged,
              ),
              const SizedBox(height: 28),
              FilledButton(
                // Disabled while invalid or submitting.
                onPressed: state.isValid &&
                    state.status != FormStatus.submitting
                    ? cubit.submit
                    : null,
                child: state.status == FormStatus.submitting
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Save Expense'),
              ),
            ],
          ),
        );
      },
    );
  }
}
