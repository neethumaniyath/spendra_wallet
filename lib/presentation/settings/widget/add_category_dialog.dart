import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/category_icons.dart';
import '../../../data/repositories/category_repository.dart';

const _colorChoices = [
  0xFFEF6C00, 0xFF1976D2, 0xFF8E24AA, 0xFF546E7A,
  0xFFD32F2F, 0xFF00897B, 0xFF3949AB, 0xFF757575,
  0xFF6D4C41, 0xFFC2185B, 0xFF00ACC1, 0xFF7CB342,
];

Future<void> showAddCategoryDialog(BuildContext context) {
  final repository = context.read<CategoryRepository>();
  return showDialog(
    context: context,
    builder: (_) => _AddCategoryDialog(repository: repository),
  );
}

class _AddCategoryDialog extends StatefulWidget {
  final CategoryRepository repository;
  const _AddCategoryDialog({required this.repository});

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _nameController = TextEditingController();
  String _iconKey = 'other';
  int _color = _colorChoices.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New category'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 8),
            const Text('Icon'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: CategoryIcons.map.entries.map((entry) {
                final selected = entry.key == _iconKey;
                return ChoiceChip(
                  selected: selected,
                  showCheckmark: false,
                  label: Icon(entry.value,
                      size: 20,
                      color: selected ? Colors.white : Color(_color)),
                  selectedColor: Color(_color),
                  onSelected: (_) => setState(() => _iconKey = entry.key),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Color'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colorChoices.map((c) {
                final selected = c == _color;
                return GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(c),
                    child: selected
                        ? const Icon(Icons.check,
                        size: 16, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            await widget.repository.addCategory(
              name: name,
              iconKey: _iconKey,
              colorValue: _color,
            );
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
