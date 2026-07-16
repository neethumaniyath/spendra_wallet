import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendra_wallet/data/database/app_database.dart';
import 'package:spendra_wallet/data/repositories/settings_repository.dart';
import 'package:spendra_wallet/presentation/settings/cubit/settings_cubit.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = SettingsRepository(db);
  });

  tearDown(() async => db.close());

  group('SettingsCubit', () {
    test('defaults to AED and system theme', () async {
      final cubit = SettingsCubit(repository: repository);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(cubit.state.currency, 'AED');
      expect(cubit.state.themeMode, ThemeMode.system);
      await cubit.close();
    });

    test('setCurrency persists and a NEW cubit sees it (restart survival)',
            () async {
          final cubit = SettingsCubit(repository: repository);
          await cubit.setCurrency('EUR');
          await Future<void>.delayed(const Duration(milliseconds: 100));
          expect(cubit.state.currency, 'EUR');
          await cubit.close();

          // Simulates app restart: fresh cubit, same database.
          final restarted = SettingsCubit(repository: repository);
          await Future<void>.delayed(const Duration(milliseconds: 100));
          expect(restarted.state.currency, 'EUR');
          await restarted.close();
        });

    test('setThemeMode round-trips through the string mapping', () async {
      final cubit = SettingsCubit(repository: repository);
      await cubit.setThemeMode(ThemeMode.dark);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(cubit.state.themeMode, ThemeMode.dark);
      await cubit.close();
    });
  });
}
