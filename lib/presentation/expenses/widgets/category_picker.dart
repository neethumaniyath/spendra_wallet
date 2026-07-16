import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/category_icons.dart';
import '../../../data/database/app_database.dart';
import '../../categories/cubit/categories_cubit.dart';

class CategoryPicker extends StatelessWidget {
  final int? selectedId;
  final ValueChanged<int> onSelected;

  const CategoryPicker({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, List<Category>>(
      builder: (context, categories) {
        if (categories.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            final color = Color(category.colorValue);
            final selected = category.id == selectedId;
            return ChoiceChip(
              selected: selected,
              onSelected: (_) => onSelected(category.id),
              avatar: Icon(
                CategoryIcons.resolve(category.iconKey),
                size: 18,
                color: selected ? Colors.white : color,
              ),
              label: Text(category.name),
              selectedColor: color,
              labelStyle: TextStyle(
                color: selected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
