@TestOn('mac-os')
library;

import 'package:flutter_js/javascriptcore/jscore_runtime.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a host call reaches the runtime that made it, not the newest one', () {
    final older = JavascriptCoreRuntime();
    final newer = JavascriptCoreRuntime();
    final olderCalls = <dynamic>[];
    final newerCalls = <dynamic>[];
    older.onMessage('host', olderCalls.add);
    newer.onMessage('host', newerCalls.add);

    older.evaluate('sendMessage("host", JSON.stringify({from: "older"}))');
    newer.evaluate('sendMessage("host", JSON.stringify({from: "newer"}))');

    expect(olderCalls, [
      {'from': 'older'},
    ]);
    expect(newerCalls, [
      {'from': 'newer'},
    ]);
    older.dispose();
    newer.dispose();
  });

  test('an older runtime keeps working after a newer one is disposed', () {
    final older = JavascriptCoreRuntime();
    final calls = <dynamic>[];
    older.onMessage('host', calls.add);
    JavascriptCoreRuntime().dispose();

    final result = older.evaluate(
      'sendMessage("host", JSON.stringify({step: 1})); "done"',
    );

    expect(result.isError, isFalse);
    expect(result.stringResult, 'done');
    expect(calls, [
      {'step': 1},
    ]);
    older.dispose();
  });

  test('a handler may dispose the runtime that called it', () {
    final runtime = JavascriptCoreRuntime();
    runtime.onMessage('close', (_) => runtime.dispose());

    final result = runtime.evaluate(
      'sendMessage("close", JSON.stringify({})); "after"',
    );

    expect(result.isError, isTrue);
    expect(() => runtime.onMessage('late', (_) {}), returnsNormally);
  });

  test('a disposed runtime refuses to evaluate', () {
    final runtime = JavascriptCoreRuntime()..dispose();

    final result = runtime.evaluate('1 + 1');

    expect(result.isError, isTrue);
    runtime.dispose();
  });
}
