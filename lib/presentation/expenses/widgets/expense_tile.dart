import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/category_icons.dart';
import '../../../core/utils/money.dart';
import '../../../data/database/daos/expense_dao.dart';

class ExpenseTile extends StatelessWidget {
  final ExpenseWithCategory item;

  const ExpenseTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final color = Color(item.category.colorValue);
    final note = item.expense.note;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(CategoryIcons.resolve(item.category.iconKey),
            color: color, size: 20),
      ),
      title: Text(note?.isNotEmpty == true ? note! : item.category.name),
      subtitle: Text(
        '${item.category.name} \u2022 ${DateFormat.MMMd().format(item.expense.date)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Text(
        context.money(item.expense.amount),
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
