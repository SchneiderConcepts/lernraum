import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

final class VaultCryptography {
  static const _version = 1;
  static const journalGenerationVersion = 2;
  static const _keyType = KeyPairType.x25519;
  static final _codePattern = RegExp(r'^[A-Za-z0-9_-]{24}$');
  static final _recoveryPattern = RegExp(r'^[A-Za-z0-9_-]{32}$');
  static final _random = Random.secure();
  static final _exchange = X25519();
  static final _cipher = AesGcm.with256bits();
  static final _kdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  static final _accessKdf = Argon2id(
    parallelism: 1,
    memory: 19456,
    iterations: 2,
    hashLength: 32,
  );

  static Uint8List secureBytes(int length) =>
      Uint8List.fromList(List.generate(length, (_) => _random.nextInt(256)));

  String generateCode({bool recovery = false}) =>
      base64Url.encode(secureBytes(recovery ? 24 : 18));

  static List<int> _header(
    String purpose,
    List<int> recipient, [
    List<int> sender = const [],
  ]) => [
    ...utf8.encode('lernraum.report.v1.$purpose'),
    0,
    ...recipient,
    ...sender,
  ];

  static SimplePublicKey _publicKey(Object? encoded) {
    final bytes = base64Url.decode(encoded as String);
    if (bytes.length != 32 || bytes.every((byte) => byte == 0)) {
      throw const FormatException('Invalid report public key');
    }
    return SimplePublicKey(bytes, type: _keyType);
  }

  static SecretBox _box(Object? encoded) => SecretBox.fromConcatenation(
    base64Url.decode(encoded as String),
    nonceLength: _cipher.nonceLength,
    macLength: _cipher.macAlgorithm.macLength,
  );

  static Future<SecretKey> _codeKey(
    String code,
    List<int> salt, {
    required bool recovery,
  }) async {
    final pattern = recovery ? _recoveryPattern : _codePattern;
    if (!pattern.hasMatch(code) || salt.length != 16) {
      throw const FormatException('Invalid report credential');
    }
    final input = SecretKeyData(
      utf8.encode(code),
      overwriteWhenDestroyed: true,
    );
    try {
      return await _accessKdf.deriveKey(secretKey: input, nonce: salt);
    } finally {
      input.destroy();
    }
  }

  Future<Map<String, Object>> createRecipient(String code) async {
    final pair = await _exchange.newKeyPair();
    try {
      final public = await pair.extractPublicKey();
      return {
        'version': _version,
        'recipient': base64Url.encode(public.bytes),
        ...await wrapRecipient(code, pair),
      };
    } finally {
      pair.destroy();
    }
  }

  Future<Map<String, Object>> wrapRecipient(
    String code,
    SimpleKeyPair pair, {
    bool recovery = false,
  }) async {
    final salt = secureBytes(16);
    final key = await _codeKey(code, salt, recovery: recovery);
    try {
      final public = await pair.extractPublicKey();
      final box = await _cipher.encrypt(
        await pair.extractPrivateKeyBytes(),
        secretKey: key,
        aad: _header(recovery ? 'guardian-recovery' : 'guardian', public.bytes),
      );
      return {
        'salt': base64Url.encode(salt),
        'box': base64Url.encode(box.concatenation()),
      };
    } finally {
      key.destroy();
    }
  }

  SimplePublicKey recipient(Map<String, dynamic> document) {
    if (document['version'] != _version &&
        document['version'] != journalGenerationVersion) {
      throw const FormatException('Unsupported report format');
    }
    return _publicKey(document['recipient']);
  }

  Future<SimpleKeyPairData> openRecipient(
    String code,
    Map<String, dynamic> document, {
    bool recovery = false,
  }) async {
    final public = recipient(document);
    final wrapper = recovery
        ? document['recovery'] as Map<String, dynamic>
        : document;
    final salt = base64Url.decode(wrapper['salt'] as String);
    final key = await _codeKey(code, salt, recovery: recovery);
    try {
      final private = await _cipher.decrypt(
        _box(wrapper['box']),
        secretKey: key,
        aad: _header(recovery ? 'guardian-recovery' : 'guardian', public.bytes),
      );
      try {
        if (private.length != 32) {
          throw const FormatException('Invalid private key');
        }
        return SimpleKeyPairData(
          Uint8List.fromList(private),
          publicKey: public,
          type: _keyType,
        );
      } finally {
        private.fillRange(0, private.length, 0);
      }
    } finally {
      key.destroy();
    }
  }

  static Future<SecretKey> _recordKey(
    SimpleKeyPair own,
    SimplePublicKey remote,
    List<int> context,
  ) async {
    final shared = await _exchange.sharedSecretKey(
      keyPair: own,
      remotePublicKey: remote,
    );
    try {
      final bytes = await shared.extractBytes();
      if (bytes.every((byte) => byte == 0)) {
        throw const FormatException('Invalid report key exchange');
      }
      return await _kdf.deriveKey(secretKey: shared, info: context);
    } finally {
      shared.destroy();
    }
  }

  Future<Map<String, Object>> seal(
    Map<String, Object> observation,
    SimplePublicKey recipient,
  ) async {
    final sender = await _exchange.newKeyPair();
    SecretKey? key;
    final clear = utf8.encode(jsonEncode(observation));
    try {
      final public = await sender.extractPublicKey();
      final context = _header('observation', recipient.bytes, public.bytes);
      key = await _recordKey(sender, recipient, context);
      final box = await _cipher.encrypt(clear, secretKey: key, aad: context);
      return {
        'version': _version,
        'sender': base64Url.encode(public.bytes),
        'box': base64Url.encode(box.concatenation()),
      };
    } finally {
      clear.fillRange(0, clear.length, 0);
      key?.destroy();
      sender.destroy();
    }
  }

  Future<Map<String, dynamic>> open(
    Map<String, dynamic> envelope,
    SimpleKeyPairData recipient,
  ) async {
    if (envelope['version'] != _version) {
      throw const FormatException('Unsupported event format');
    }
    final sender = _publicKey(envelope['sender']);
    final context = _header(
      'observation',
      recipient.publicKey.bytes,
      sender.bytes,
    );
    final key = await _recordKey(recipient, sender, context);
    try {
      final clear = await _cipher.decrypt(
        _box(envelope['box']),
        secretKey: key,
        aad: context,
      );
      try {
        return jsonDecode(utf8.decode(clear)) as Map<String, dynamic>;
      } finally {
        clear.fillRange(0, clear.length, 0);
      }
    } finally {
      key.destroy();
    }
  }
}
