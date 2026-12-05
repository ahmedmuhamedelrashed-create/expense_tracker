import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/budget/presentation/pages/budget_page.dart';
import '../../features/budget/presentation/widgets/budget_alert_listener.dart';
import '../../features/expenses/presentation/bloc/expense_form_cubit.dart';
import '../../features/expenses/presentation/pages/expense_form_page.dart';
import '../../features/expenses/presentation/pages/expense_list_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/stats/presentation/pages/stats_page.dart';
import '../di/injector.dart';
import '../utils/context_ext.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/expenses',
    routes: [
      // Four tabs, each keeping its own navigation state and scroll position.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/expenses',
                builder: (_, _) => const ExpenseListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/stats', builder: (_, _) => const StatsPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/budget', builder: (_, _) => const BudgetPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      // Full-screen form above the tabs. `new` is declared before `:id`
      // so it is matched first.
      GoRoute(
        path: '/expense/new',
        builder: (_, _) => BlocProvider(
          create: (_) => getIt<ExpenseFormCubit>(),
          child: const ExpenseFormPage(),
        ),
      ),
      GoRoute(
        path: '/expense/:id',
        builder: (_, state) => BlocProvider(
          create: (_) =>
              getIt<ExpenseFormCubit>()..load(state.pathParameters['id']!),
          child: const ExpenseFormPage(),
        ),
      ),
    ],
  );
}

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BudgetAlertListener(
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.receipt_long),
              label: l10n.tabExpenses,
            ),
            NavigationDestination(
              icon: const Icon(Icons.pie_chart),
              label: l10n.tabStats,
            ),
            NavigationDestination(
              icon: const Icon(Icons.savings),
              label: l10n.tabBudget,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings),
              label: l10n.tabSettings,
            ),
          ],
        ),
      ),
    );
  }
}
