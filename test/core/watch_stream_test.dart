import 'dart:async';

import 'package:expense_tracker/core/utils/watch_stream.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a change right after the first emission is not lost', () async {
    var value = 1;
    final changes = StreamController<void>.broadcast();
    final seen = <int>[];
    final done = Completer<void>();

    final sub = watchValue(() => value, () => changes.stream).listen((v) {
      seen.add(v);
      if (v == 1) {
        // Write synchronously inside the first emission's callback.
        value = 2;
        changes.add(null);
      }
      if (v == 2) done.complete();
    });

    await done.future.timeout(const Duration(seconds: 2));
    expect(seen, [1, 2]);
    await sub.cancel();
  });
}
