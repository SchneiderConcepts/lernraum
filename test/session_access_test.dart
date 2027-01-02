import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/session_access.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';

void main() {
  test('cancelled device approval cannot issue access', () async {
    final answer = Completer<bool>();
    final access = SessionAccess(
      BuildPolicy.resolve('rehearsal', debug: false),
      () => answer.future,
    );
    final request = access.authorize();
    access.end();
    answer.complete(true);
    await request;
    expect(access.current, isNull);
  });
  test('queued writes must still have a live matching grant', () async {
    final root = await Directory.systemTemp.createTemp();
    addTearDown(() => root.delete(recursive: true));
    final access = SessionAccess(
      BuildPolicy.resolve('rehearsal', debug: false),
      () async => true,
    );
    await access.authorize();
    final adult = access.current!;
    await access.handoff(adult, 'a');
    final grant = access.current!;
    final store = Checkpoints(root, grant: grant);
    expect(() => store.save('b', 'test', {}), throwsStateError);
    final write = store.save('a', 'test', {});
    access.end();
    await expectLater(write, throwsStateError);
    expect(await root.list().isEmpty, isTrue);
  });
}
