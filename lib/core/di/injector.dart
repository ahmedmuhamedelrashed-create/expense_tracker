import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

import '../../features/budget/data/budget_repository_impl.dart';
import '../../features/budget/domain/budget_repository.dart';
import '../../features/budget/presentation/bloc/budget_bloc.dart';
import '../../features/expenses/data/datasources/expense_local_data_source.dart';
import '../../features/expenses/data/repositories/expense_repository_impl.dart';
import '../../features/expenses/domain/expense_repository.dart';
import '../../features/expenses/presentation/bloc/expense_form_cubit.dart';
import '../../features/expenses/presentation/bloc/expense_list_bloc.dart';
import '../../features/settings/data/settings_local_data_source.dart';
import '../../features/settings/presentation/settings_cubit.dart';
import '../../features/stats/presentation/bloc/stats_bloc.dart';
import '../sync/remote_sync_service.dart';
import '../utils/clock.dart';

final getIt = GetIt.instance;

/// Set with `--dart-define=SYNC_BASE_URL=https://api.example.com` to turn
/// the optional sync on. Empty (default) = fully offline.
const _syncBaseUrl = String.fromEnvironment('SYNC_BASE_URL');

/// Opens the Hive boxes. Call after Hive.init / Hive.initFlutter.
Future<void> openBoxes() async {
  await Future.wait([
    Hive.openBox<Map<dynamic, dynamic>>(ExpenseLocalDataSource.boxName),
    Hive.openBox<int>(BudgetRepositoryImpl.boxName),
    Hive.openBox<String>(SettingsLocalDataSource.boxName),
  ]);
}

/// Registration rules used here:
/// - repositories, data sources, services: lazy singletons (one per app)
/// - blocs and cubits: factories (the widget tree owns and closes them)
void configureDependencies() {
  getIt
    ..registerSingleton<Now>(DateTime.now)
    ..registerLazySingleton(() => const Uuid())
    ..registerLazySingleton<RemoteSyncService>(
      () => _syncBaseUrl.isEmpty
          ? const NoopRemoteSyncService()
          : DioRemoteSyncService(
              Dio(
                BaseOptions(
                  baseUrl: _syncBaseUrl,
                  connectTimeout: const Duration(seconds: 10),
                ),
              ),
            ),
    )
    ..registerLazySingleton(
      () => ExpenseLocalDataSource(
        Hive.box<Map<dynamic, dynamic>>(ExpenseLocalDataSource.boxName),
      ),
    )
    ..registerLazySingleton<ExpenseRepository>(
      () => ExpenseRepositoryImpl(getIt(), getIt()),
    )
    ..registerLazySingleton<BudgetRepository>(
      () => BudgetRepositoryImpl(Hive.box<int>(BudgetRepositoryImpl.boxName)),
    )
    ..registerLazySingleton(
      () => SettingsLocalDataSource(
        Hive.box<String>(SettingsLocalDataSource.boxName),
      ),
    )
    ..registerFactory(() => ExpenseListBloc(getIt(), getIt()))
    ..registerFactory(() => ExpenseFormCubit(getIt(), getIt()))
    ..registerFactory(() => StatsBloc(getIt(), getIt()))
    ..registerFactory(() => BudgetBloc(getIt(), getIt(), getIt()))
    ..registerFactory(() => SettingsCubit(getIt()));
}
