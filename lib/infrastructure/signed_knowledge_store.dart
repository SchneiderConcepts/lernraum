import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../model/knowledge_catalog.dart';

/// Installs data-only catalogs for a caller with a separately provisioned key.
/// Files in [directory] contain no learner information.
final class SignedKnowledgeStore {
  SignedKnowledgeStore({
    required this.directory,
    required this.publicKey,
    required this.readerVersion,
  });

  final Directory directory;
  final SimplePublicKey publicKey;
  final int readerVersion;
  static const _maxCatalogBytes = 512 * 1024;
  static const _signatureBytes = 64;
  static const maxEncodedLength =
      ((_maxCatalogBytes + _signatureBytes + 2) ~/ 3) * 4;
  static final _fileName = RegExp(r'^catalog-([1-9][0-9]*)\.signed$');
  static const _domain = 'Lernraum knowledge package v1\n';

  /// The signature covers the context string followed by the exact UTF-8 bytes
  /// of a JSON document with readerVersion and catalog fields.
  Future<KnowledgeCatalog> _verify(Uint8List package) async {
    if (package.length <= _signatureBytes ||
        package.length > _maxCatalogBytes + _signatureBytes ||
        publicKey.type != KeyPairType.ed25519) {
      throw const FormatException('Invalid signed catalog package');
    }
    final signature = Signature(
      Uint8List.sublistView(package, 0, _signatureBytes),
      publicKey: publicKey,
    );
    final payload = Uint8List.sublistView(package, _signatureBytes);
    final valid = await Ed25519().verify([
      ...utf8.encode(_domain),
      ...payload,
    ], signature: signature);
    if (!valid) throw const FormatException('Invalid catalog signature');
    final envelope = jsonDecode(utf8.decode(payload));
    if (envelope is! Map<String, dynamic> ||
        envelope.length != 2 ||
        envelope['readerVersion'] != readerVersion ||
        envelope['catalog'] is! Map<String, dynamic>) {
      throw const FormatException('Incompatible catalog package');
    }
    final catalog = KnowledgeCatalog.parse(jsonEncode(envelope['catalog']));
    if (!catalog.approved) {
      throw const FormatException('Catalog review is pending');
    }
    return catalog;
  }

  /// Atomically makes a verified revision discoverable. Prior revisions stay
  /// available for recovery, and staged files never count as installed.
  Future<KnowledgeCatalog> install(
    Uint8List bytes, {
    required KnowledgeCatalog bundled,
    required bool Function() isAuthorized,
  }) async {
    final package = Uint8List.fromList(bytes);
    final catalog = await _verify(package);
    await directory.create(recursive: true);
    final staging = await directory.createTemp('.staging-');
    try {
      final staged = File.fromUri(staging.uri.resolve('package'));
      await staged.writeAsBytes(package, flush: true);
      // The short synchronous critical section serializes local installers
      // between the monotonic revision check and publication.
      final lockFile = File.fromUri(directory.uri.resolve('.lock'));
      final lock = lockFile.openSync(mode: FileMode.append);
      try {
        lock.lockSync(FileLock.exclusive);
        if (!isAuthorized()) {
          throw StateError('Knowledge import session expired');
        }
        if (catalog.revision <= bundled.revision ||
            _installed().any((entry) => entry.revision >= catalog.revision)) {
          throw const FormatException('Catalog revision must increase');
        }
        staged.renameSync(
          File.fromUri(
            directory.uri.resolve('catalog-${catalog.revision}.signed'),
          ).path,
        );
      } finally {
        lock.closeSync();
      }
    } finally {
      await staging.delete(recursive: true);
    }
    return catalog;
  }

  List<({File file, int revision})> _installed() {
    if (!directory.existsSync()) return [];
    final entries = [
      for (final entity in directory.listSync(followLinks: false))
        if (entity is File)
          if (_fileName.firstMatch(entity.uri.pathSegments.last)
              case final match?)
            if (int.tryParse(match.group(1)!) case final revision?)
              (file: entity, revision: revision),
    ];
    entries.sort((a, b) => b.revision.compareTo(a.revision));
    return entries;
  }

  Future<KnowledgeCatalog> read(KnowledgeCatalog bundled) async {
    final List<({File file, int revision})> installed;
    try {
      installed = _installed();
    } on FileSystemException {
      return bundled;
    }
    for (final entry in installed) {
      if (entry.revision <= bundled.revision) break;
      try {
        final file = await entry.file.open();
        try {
          final bytes = await file.read(_maxCatalogBytes + _signatureBytes + 1);
          final catalog = await _verify(bytes);
          if (catalog.revision == entry.revision) return catalog;
        } finally {
          await file.close();
        }
      } on FormatException {
        // The signed file is incomplete, incompatible, or unusable.
      } on FileSystemException {
        // The signed file is unavailable.
      }
    }
    return bundled;
  }
}
