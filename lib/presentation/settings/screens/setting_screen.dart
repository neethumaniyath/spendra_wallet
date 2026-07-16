import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendra_wallet/presentation/settings/widget/add_category_dialog.dart';

import '../../../core/constants/category_icons.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/category_repository.dart';
import '../../categories/cubit/categories_cubit.dart';
import '../cubit/settings_cubit.dart';


const _currencies = ['AED', 'USD', 'EUR', 'GBP', 'INR', 'SAR'];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // SettingsCubit is app-scoped (from main.dart); only categories are local.
    return BlocProvider(
      create: (context) => CategoriesCubit(
        repository: context.read<CategoryRepository>(),
      ),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final settingsCubit = context.read<SettingsCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionHeader('Appearance'),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Theme'),
            trailing: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                    value: ThemeMode.system, icon: Icon(Icons.phone_android)),
                ButtonSegment(
                    value: ThemeMode.light, icon: Icon(Icons.light_mode)),
                ButtonSegment(
                    value: ThemeMode.dark, icon: Icon(Icons.dark_mode)),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) =>
                  settingsCubit.setThemeMode(selection.first),
            ),
          ),
          const _SectionHeader('Currency'),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: const Text('Currency symbol'),
            trailing: DropdownButton<String>(
              value: _currencies.contains(settings.currency)
                  ? settings.currency
                  : _currencies.first,
              items: _currencies
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) {
                if (value != null) settingsCubit.setCurrency(value);
              },
            ),
          ),
          const _SectionHeader('Categories'),
          BlocBuilder<CategoriesCubit, List<Category>>(
            builder: (context, categories) {
              final custom =
              categories.where((c) => !c.isPreset).toList();
              return Column(
                children: [
                  if (custom.isEmpty)
                    const ListTile(
                      title: Text('No custom categories yet'),
                      subtitle: Text('Presets are always available'),
                    )
                  else
                    ...custom.map((c) => ListTile(
                      leading: Icon(CategoryIcons.resolve(c.iconKey),
                          color: Color(c.colorValue)),
                      title: Text(c.name),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            _deleteCategory(context, c),
                      ),
                    )),
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text('Add category'),
                    onTap: () => showAddCategoryDialog(context),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _deleteCategory(BuildContext context, Category category) async {
    final repository = context.read<CategoryRepository>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await repository.deleteCategory(category.id);
    } catch (_) {
      // FK violation: the category has expenses.
      messenger.showSnackBar(const SnackBar(
        content: Text(
            "Can't delete: this category has expenses. Delete them first."),
      ));
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
