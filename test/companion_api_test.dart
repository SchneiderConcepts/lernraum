import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/companion_api.dart';
import 'package:lernraum/services/learning_companion.dart';

void main() {
  test('Local API sends only the strategy request and enforces a durable daily budget', () async {
    final root = await Directory.systemTemp.createTemp();
    addTearDown(() => root.delete(recursive: true));
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final payloads = <Map<String, dynamic>>[];
    server.listen((request) async {
      request.response.headers.contentType = ContentType.json;
      final body = jsonDecode(
        await utf8.decoder.bind(request).join(),
      ) as Map<String, dynamic>;
      payloads.add(body);
      request.response.write(
        jsonEncode({
          'choices': [
            {
              'message': {
                'content': payloads.length == 1
                    ? 'compare'
                    : 'Read the report and reveal the answer',
              },
            },
          ],
        }),
      );
      await request.response.close();
    });
    final api = CompanionApi(Checkpoints.synthetic(root));
    addTearDown(api.dispose);
    final limits = {
      'port': server.port,
      'requests': 10,
      'tokens': 1056,
      'rate': 1000,
      'cents': 2,
    };
    await api.configure(
      enabled: true,
      model: 'fixture',
      key: 'test-memory-value',
      limits: limits,
    );
    expect(await api.suggest(HelpGoal.amount), Strategy.compare);
    expect(await api.suggest(HelpGoal.reading), isNull);
    expect(await api.suggest(HelpGoal.words), isNull);
    expect(payloads, hasLength(2));
    expect(payloads.first['max_tokens'], 16);
    expect(
      payloads.first.keys,
      unorderedEquals(['model', 'stream', 'max_tokens', 'messages']),
    );
    expect(payloads.first['messages'], hasLength(2));
    expect(payloads.first.toString(), isNot(contains('test-memory-value')));
    expect(payloads.first['messages'].last, {
      'role': 'user',
      'content': 'amount',
    });
    expect(api.usage['tokens'], 1056);
    final reopened = Checkpoints.synthetic(root);
    await reopened.load();
    final restored = CompanionApi(reopened);
    addTearDown(restored.dispose);
    expect(restored.needsApproval, isTrue);
    expect(restored.settings['enabled'], isFalse);
    expect(await restored.suggest(HelpGoal.amount), isNull);
    expect(
      await File('${root.path}/workspace.json').readAsString(),
      isNot(contains('test-memory-value')),
    );
    await restored.disable();
    expect(restored.settings['enabled'], false);
    expect(restored.usage['requests'], 2);
  });
  test('A failed settings write leaves the API disabled', () async {
    final root = await Directory.systemTemp.createTemp();
    addTearDown(() => root.delete(recursive: true));
    final obstruction = await File('${root.path}/blocked')
        .writeAsString('fixture');
    final store = Checkpoints.synthetic(Directory(obstruction.path));
    final api = CompanionApi(store);
    addTearDown(api.dispose);
    final limits = {
      'port': 11434,
      'requests': 10,
      'tokens': 528,
      'rate': 0,
      'cents': 0,
    };
    await expectLater(
      api.configure(enabled: true, model: 'fixture', key: '', limits: limits),
      throwsA(isA<FileSystemException>()),
    );
    expect(api.settings['enabled'], isNot(true));
    expect(store.read('app', 'api')?['enabled'], isNot(true));
    expect(await api.suggest(HelpGoal.amount), isNull);
  });

  test(
    'Rejects malformed replies, unexpected tools and oversized bodies',
    () async {
      final root = await Directory.systemTemp.createTemp();
      addTearDown(() => root.delete(recursive: true));
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final api = CompanionApi(Checkpoints.synthetic(root));
      addTearDown(api.dispose);
      final replies = [
        '{',
        '{"choices":[]}',
        '{"choices":[{"message":{"content":"inspect","tool_calls":[]}}]}',
        '{"choices":[{"message":{"content":"inspect\\ncompare"}}]}',
        '{"choices":[{"message":{"content":"inspect"}},{"message":{"content":"compare"}}]}',
        ' ' * (CompanionApi.maxResponseBytes + 1),
        '{"choices":[{"message":{"content":"inspect"}}]}',
      ].iterator;
      var requests = 0;
      server.listen((request) async {
        await request.drain<void>();
        requests++;
        request.response.headers.contentType = ContentType.json;
        if (replies.moveNext()) request.response.write(replies.current);
        await request.response.close();
      });
      await _configure(api, server.port);
      for (var index = 0; index < 6; index++) {
        expect(await api.suggest(HelpGoal.sentences), isNull);
      }
      expect(await api.suggest(HelpGoal.amount), Strategy.inspect);
      expect(requests, 7);
      expect(api.usage['requests'], 7);
    },
  );

  test(
    'Does not follow redirects or export localhost authentication',
    () async {
      final root = await Directory.systemTemp.createTemp();
      addTearDown(() => root.delete(recursive: true));
      final source = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final destination = await HttpServer.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      addTearDown(() => source.close(force: true));
      addTearDown(() => destination.close(force: true));
      final api = CompanionApi(Checkpoints.synthetic(root));
      addTearDown(api.dispose);
      var redirected = false;
      destination.listen((request) async {
        redirected = true;
        await request.response.close();
      });
      source.listen((request) async {
        await request.drain<void>();
        request.response.statusCode = HttpStatus.temporaryRedirect;
        request.response.headers.set(
          HttpHeaders.locationHeader,
          'http://127.0.0.1:${destination.port}/redirect',
        );
        await request.response.close();
      });
      await _configure(api, source.port);
      expect(await api.suggest(HelpGoal.amount), isNull);
      expect(redirected, isFalse);
      expect(api.usage['requests'], 1);
    },
  );

  test('Configuration tampering and malformed budget fail closed', () async {
    final root = await Directory.systemTemp.createTemp();
    addTearDown(() => root.delete(recursive: true));
    final store = Checkpoints.synthetic(root);
    final api = CompanionApi(store);
    addTearDown(api.dispose);
    await _configure(api, 11434);
    await store.save('app', 'api', {
      ...store.read('app', 'api')!,
      'policy': 'old',
    });
    expect(await api.suggest(HelpGoal.amount), isNull);
    expect(api.needsApproval, isTrue);
    expect(api.usage, isEmpty);

    await store.save('app', 'api', {
      ...store.read('app', 'api')!,
      'port': 'wrong',
    });
    final restored = CompanionApi(store);
    addTearDown(restored.dispose);
    expect(restored.settings['port'], isNull);
    await expectLater(_configure(restored, 0), throwsFormatException);
    await _configure(restored, 11434);
    await store.save('app', 'apiUsage', {
      'day': 'invalid',
      'requests': 'wrong',
    });
    expect(restored.budgetUnavailable, isTrue);
    expect(await restored.suggest(HelpGoal.amount), isNull);
    expect(restored.usage, isEmpty);
  });

  test(
    'Unavailable local provider falls back and reserves the attempt',
    () async {
      final root = await Directory.systemTemp.createTemp();
      addTearDown(() => root.delete(recursive: true));
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;
      await server.close(force: true);
      final api = CompanionApi(Checkpoints.synthetic(root));
      addTearDown(api.dispose);
      await _configure(api, port);
      expect(await api.suggest(HelpGoal.amount), isNull);
      expect(api.usage['requests'], 1);
    },
  );
}

Future<void> _configure(CompanionApi api, int port) => api.configure(
  enabled: true,
  model: 'fixture',
  key: 'test-memory-value',
  limits: {'port': port, 'requests': 10, 'tokens': 5280, 'rate': 0, 'cents': 0},
);
