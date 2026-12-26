import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/infrastructure/signed_knowledge_store.dart';
import 'package:lernraum/model/knowledge_catalog.dart';
import 'package:lernraum/view/knowledge_page.dart';
import 'package:lernraum/view/knowledge_text.dart';

void main() {
  final bundledJson = File('assets/knowledge/catalog.json').readAsStringSync();

  test('bundled catalog maps every exercise competency to its source', () {
    final catalog = KnowledgeCatalog.parse(bundledJson);
    final rounds =
        jsonDecode(File('assets/rounds.json').readAsStringSync()) as Map;
    final workshops =
        jsonDecode(File('assets/workshops.json').readAsStringSync()) as Map;
    final exerciseIds = {
      for (final section in [
        rounds['math'],
        rounds['reading'],
        workshops['number'],
        workshops['language'],
      ])
        for (final exercise in section as List) exercise['competency'],
    };
    expect(catalog.approved, isFalse);
    expect(
      catalog.competencies.map((entry) => entry.id),
      containsAll(exerciseIds),
    );
    expect(catalog.sources['ris-annex']!.url.host, 'ris.bka.gv.at');
  });

  test(
    'installs only trusted approved revisions and recovers after damage',
    () async {
      final directory = await Directory.systemTemp.createTemp('wissen-test');
      addTearDown(() => directory.delete(recursive: true));
      final bundled = KnowledgeCatalog.parse(bundledJson);
      final algorithm = Ed25519();
      final trusted = await algorithm.newKeyPair();
      final other = await algorithm.newKeyPair();
      final store = SignedKnowledgeStore(
        directory: directory,
        publicKey: await trusted.extractPublicKey(),
        readerVersion: 1,
      );

      Future<Uint8List> package(
        int revision, {
        KeyPair? signer,
        int reader = 1,
        bool approved = true,
      }) async {
        final catalog = jsonDecode(bundledJson) as Map<String, dynamic>;
        catalog['revision'] = revision;
        catalog['reviewStatus'] = approved ? 'approved' : 'pending';
        final payload = utf8.encode(
          jsonEncode({'readerVersion': reader, 'catalog': catalog}),
        );
        final signature = await algorithm.sign([
          ...utf8.encode('Lernraum knowledge package v1\n'),
          ...payload,
        ], keyPair: signer ?? trusted);
        return Uint8List.fromList([...signature.bytes, ...payload]);
      }

      expect((await store.read(bundled)).revision, 1);
      final second = await package(2);
      expect(
        (await store.install(
          second,
          bundled: bundled,
          isAuthorized: () => true,
        )).revision,
        2,
      );
      final rejected = [
        await package(3, signer: other),
        await package(3, reader: 2),
        await package(3, approved: false),
        Uint8List.fromList(second)..[64] ^= 1,
        second,
      ];
      for (final data in rejected) {
        await expectLater(
          store.install(data, bundled: bundled, isAuthorized: () => true),
          throwsFormatException,
        );
        expect((await store.read(bundled)).revision, 2);
      }
      await expectLater(
        store.install(
          await package(3),
          bundled: bundled,
          isAuthorized: () => false,
        ),
        throwsStateError,
      );
      expect((await store.read(bundled)).revision, 2);
      await store.install(
        await package(3),
        bundled: bundled,
        isAuthorized: () => true,
      );
      expect((await store.read(bundled)).revision, 3);

      await File.fromUri(directory.uri.resolve('catalog-3.signed'))
          .writeAsString('damaged');
      expect((await store.read(bundled)).revision, 2);
      await File.fromUri(directory.uri.resolve('catalog-2.signed')).delete();
      expect((await store.read(bundled)).revision, 1);
    },
  );

  testWidgets('adult knowledge entry shows source status and articles', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: KnowledgeEntry())),
      ),
    );
    await tester.tap(find.text(KnowledgeText.title));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text(KnowledgeText.pending), findsOneWidget);
    await tester.tap(find.text(KnowledgeText.knowledge));
    await tester.pumpAndSettle();
    expect(find.text('Rückmeldungen zu Aufgaben'), findsOneWidget);
  });
}
