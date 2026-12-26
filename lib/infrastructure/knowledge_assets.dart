import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../model/curriculum.dart';
import '../model/knowledge_catalog.dart';
import 'signed_knowledge_store.dart';

Future<KnowledgeCatalog> readBundledKnowledge() async {
  final content = await rootBundle.loadString('assets/knowledge/catalog.json');
  return KnowledgeCatalog.parse(content);
}

Future<CurriculumCatalog> readBundledCurriculum(
  CurriculumSubject subject,
) async {
  final files = await Future.wait([
    rootBundle.loadString('assets/curriculum/${subject.name}.json'),
    rootBundle.loadString('assets/practice/${subject.name}.json'),
  ]);
  return CurriculumCatalog.fromList(
    subject,
    jsonDecode(files[0]) as List,
    practice: jsonDecode(files[1]) as Map<String, dynamic>,
  );
}

Future<SignedKnowledgeStore?> openConfiguredKnowledgeStore() async {
  const encodedKey = String.fromEnvironment('LERNRAUM_KNOWLEDGE_PUBLIC_KEY');
  if (encodedKey.isEmpty) return null;
  final key = base64Decode(encodedKey);
  if (key.length != 32) {
    throw const FormatException('Invalid configured knowledge key');
  }
  final directory = await getApplicationSupportDirectory();
  return SignedKnowledgeStore(
    directory: Directory.fromUri(directory.uri.resolve('knowledge/')),
    publicKey: SimplePublicKey(key, type: KeyPairType.ed25519),
    readerVersion: 1,
  );
}
