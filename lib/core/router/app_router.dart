import 'package:go_router/go_router.dart';
import 'package:spendra_wallet/presentation/settings/screens/setting_screen.dart';
import '../../presentation/dashboard/screens/dashboard_screen.dart';
import '../../presentation/expenses/screens/add_expense_screen.dart';
import '../../presentation/charts/screens/charts_screen.dart';
import '../../presentation/expenses/screens/expense_list_screen.dart';


final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'dashboard',
      builder: (context, state) => const DashboardScreen(),
      routes: [
        GoRoute(
          path: 'expenses',
          name: 'expenses',
          builder: (context, state) => const ExpenseListScreen(),
        ),
        GoRoute(
          path: 'add',
          name: 'addExpense',
          builder: (context, state) => const AddExpenseScreen(),
        ),
        GoRoute(
          path: 'charts',
          name: 'charts',
          builder: (context, state) => const ChartsScreen(),
        ),
        GoRoute(
          path: 'settings',
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);
