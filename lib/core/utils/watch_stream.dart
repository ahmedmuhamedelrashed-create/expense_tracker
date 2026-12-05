import 'dart:async';

/// Emits `read()` immediately on listen, then again after every event of
/// [changes].
///
/// Why not an `async*` generator with `yield` followed by `await for`? The
/// subscription to [changes] would only start after the first yield was
/// consumed, so a write in that gap is lost. Here the subscription is
/// created in the same synchronous step as the first emission.
Stream<T> watchValue<T>(T Function() read, Stream<void> Function() changes) {
  late final StreamController<T> controller;
  StreamSubscription<void>? subscription;
  controller = StreamController<T>(
    onListen: () {
      subscription = changes().listen((_) => controller.add(read()));
      controller.add(read());
    },
    onCancel: () => subscription?.cancel(),
  );
  return controller.stream;
}
