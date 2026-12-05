# Optional cloud sync

Off by default; the app never needs a backend or credentials.

`RemoteSyncService` (lib/core/sync/remote_sync_service.dart) has `NoopRemoteSyncService` (default) and `DioRemoteSyncService` (`PUT /expenses/:id`, `DELETE /expenses/:id`). `injector.dart` picks Dio only when built with `--dart-define=SYNC_BASE_URL=...`.

`ExpenseRepositoryImpl` writes to Hive first, then fires the push unawaited and swallows errors. Local data is the source of truth; a failed push does not fail the write (tested in test/features/expenses/expense_repository_test.dart).

This is push-only and fire-and-forget. A real sync needs: an outbox of unsent changes, retry, pull, `updatedAt` per record and a conflict rule. Add auth via a Dio interceptor. None of that exists here and the API is hypothetical; it is untested against a real server.
