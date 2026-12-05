import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injector.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/budget/presentation/bloc/budget_bloc.dart';
import 'features/expenses/presentation/bloc/expense_list_bloc.dart';
import 'features/settings/presentation/settings_cubit.dart';
import 'features/stats/presentation/bloc/stats_bloc.dart';
import 'l10n/app_localizations.dart';

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  // Created once; recreating the router on rebuild would reset navigation.
  late final GoRouter _router = createRouter();

  @override
  Widget build(BuildContext context) {
    // App-wide blocs live above MaterialApp so every route and tab shares
    // the same instances (and one repository stream each).
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<SettingsCubit>()),
        BlocProvider(
          create: (_) =>
              getIt<ExpenseListBloc>()..add(const ExpenseListStarted()),
        ),
        BlocProvider(
          create: (_) => getIt<StatsBloc>()..add(const StatsStarted()),
        ),
        BlocProvider(
          create: (_) => getIt<BudgetBloc>()..add(const BudgetStarted()),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          return MaterialApp.router(
            routerConfig: _router,
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
          );
        },
      ),
    );
  }
}
