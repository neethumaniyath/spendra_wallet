import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/category_dao.dart';
import 'daos/expense_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
    tables: [Categories, Expenses, Settings],
    daos: [CategoryDao, ExpenseDao])
class AppDatabase extends _$AppDatabase {
  /// Production constructor — opens (or creates) spendly.sqlite on device.
  AppDatabase() : super(driftDatabase(name: 'spendly'));

  /// Test constructor — pass NativeDatabase.memory() for an in-memory DB.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedPresetCategories();
    },
    // Existing installs (v1) get the new table without losing data.
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(settings);
      }
    },
  );

  Future<void> _seedPresetCategories() async {
    const presets = [
      (name: 'Food & Drinks', icon: 'food', color: 0xFFEF6C00),
      (name: 'Transport', icon: 'transport', color: 0xFF1976D2),
      (name: 'Shopping', icon: 'shopping', color: 0xFF8E24AA),
      (name: 'Bills', icon: 'bills', color: 0xFF546E7A),
      (name: 'Health', icon: 'health', color: 0xFFD32F2F),
      (name: 'Entertainment', icon: 'entertainment', color: 0xFF00897B),
      (name: 'Education', icon: 'education', color: 0xFF3949AB),
      (name: 'Other', icon: 'other', color: 0xFF757575),
    ];

    await batch((b) {
      b.insertAll(
        categories,
        presets
            .map((p) => CategoriesCompanion.insert(
          name: p.name,
          iconKey: p.icon,
          colorValue: p.color,
          isPreset: const Value(true),
        ))
            .toList(),
      );
    });
  }
}
