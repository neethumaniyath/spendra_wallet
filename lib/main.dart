import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/router/app_router.dart';
import 'data/database/app_database.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/expense_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'presentation/settings/cubit/settings_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();

  runApp(SpendlyApp(database: database));
}

class SpendlyApp extends StatelessWidget {
  final AppDatabase database;
  const SpendlyApp({super.key, required this.database});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => ExpenseRepository(database)),
        RepositoryProvider(create: (_) => CategoryRepository(database)),
        RepositoryProvider(create: (_) => SettingsRepository(database)),
      ],
      // App-scoped: theme + currency affect every screen.
      child: BlocProvider(
        create: (context) => SettingsCubit(
          repository: context.read<SettingsRepository>(),
        ),
        child: BlocBuilder<SettingsCubit, SettingsState>(
          buildWhen: (prev, curr) => prev.themeMode != curr.themeMode,
          builder: (context, settings) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              title: 'Spendly',
              theme: ThemeData(
                colorScheme:
                ColorScheme.fromSeed(seedColor: const Color(0xFF26A69A)),
                useMaterial3: true,
              ),
              darkTheme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF26A69A),
                  brightness: Brightness.dark,
                ),
                useMaterial3: true,
              ),
              themeMode: settings.themeMode,
              routerConfig: appRouter,
            );
          },
        ),
      ),
    );
  }
}
