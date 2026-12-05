import 'dart:async';

import 'package:dio/dio.dart';

/// Optional cloud sync seam. The app never needs it: the default
/// registration is [NoopRemoteSyncService]. See docs/05-optional-sync.md.
abstract interface class RemoteSyncService {
  bool get enabled;

  /// Best effort push of one changed record. Implementations may throw;
  /// the repository swallows errors so local writes never fail because
  /// the network did.
  Future<void> pushExpense(Map<String, dynamic> expense);
  Future<void> pushDelete(String id);
}

class NoopRemoteSyncService implements RemoteSyncService {
  const NoopRemoteSyncService();

  @override
  bool get enabled => false;

  @override
  Future<void> pushExpense(Map<String, dynamic> expense) async {}

  @override
  Future<void> pushDelete(String id) async {}
}

/// Example Dio implementation against a hypothetical REST API
/// (`PUT /expenses/:id`, `DELETE /expenses/:id`). Only used when the app is
/// launched with `--dart-define=SYNC_BASE_URL=https://...`.
class DioRemoteSyncService implements RemoteSyncService {
  DioRemoteSyncService(this._dio);

  final Dio _dio;

  @override
  bool get enabled => true;

  @override
  Future<void> pushExpense(Map<String, dynamic> expense) =>
      _dio.put<void>('/expenses/${expense['id']}', data: expense);

  @override
  Future<void> pushDelete(String id) => _dio.delete<void>('/expenses/$id');
}
