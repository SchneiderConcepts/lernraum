import 'dart:convert';

import '../infrastructure/knowledge_assets.dart';
import '../infrastructure/signed_knowledge_store.dart';
import '../model/curriculum.dart';
import '../model/knowledge_catalog.dart';
import '../model/knowledge_coverage.dart';

final class KnowledgeController {
  KnowledgeController._(this.bundled, this._store);

  static Future<KnowledgeController> open() async {
    final bundled = await readBundledKnowledge();
    final store = await openConfiguredKnowledgeStore();
    return KnowledgeController._(bundled, store);
  }

  static Future<KnowledgeCoverage> readCurriculumCoverage() async {
    final results = await (
      readBundledKnowledge(),
      Future.wait(CurriculumSubject.values.map(readBundledCurriculum)),
    ).wait;
    final source = results.$1.sources['ris-annex'];
    if (source == null) {
      throw const FormatException('The bundled curriculum has no RIS source');
    }
    return KnowledgeCoverage(results.$2, source: source);
  }

  final SignedKnowledgeStore? _store;
  final KnowledgeCatalog bundled;

  static const maxEncodedLength = SignedKnowledgeStore.maxEncodedLength;

  bool get canImport => _store != null;

  Future<KnowledgeCatalog> read() async => _store?.read(bundled) ?? bundled;

  Future<KnowledgeCatalog> install(
    String input, {
    required bool Function() isAuthorized,
  }) async {
    final store = _store;
    if (store == null || !isAuthorized()) {
      throw StateError('Knowledge package import is unavailable');
    }
    if (input.length > SignedKnowledgeStore.maxEncodedLength) {
      throw const FormatException('Knowledge package exceeds size limit');
    }
    final package = base64Decode(input.trim());
    return store.install(package, bundled: bundled, isAuthorized: isAuthorized);
  }
}
