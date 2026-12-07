import 'package:beninconnect/core/session/sign_out_hooks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('une tâche en échec ne bloque pas les suivantes', () async {
    final hooks = SignOutHooks();
    final done = <String>[];
    Future<void> failing() async => throw StateError('hors ligne');
    Future<void> unregister() async => done.add('push');
    hooks
      ..add(failing)
      ..add(unregister);
    await hooks.runAll();
    expect(done, ['push']);
    hooks.remove(unregister);
    await hooks.runAll();
    expect(done, ['push']);
  });
}
