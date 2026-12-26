import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../model/learning_observation.dart';
import '../model/learner_profile.dart';
import '../model/profile_personalization.dart';
import 'vault_cryptography.dart';

typedef TransferData = ({
  String name,
  int grade,
  List<LearningObservation> history,
  ProfilePersonalization? personalization,
});
typedef SealedTransfer = ({String code, String payload});

abstract final class Transfer {
  static final _aad = utf8.encode('lernraum.profile.transfer.v1');
  static final _cipher = AesGcm.with256bits();
  static const _limit = 8000000;

  static Future<SealedTransfer> seal(
    LearnerProfile profile,
    List<LearningObservation> history, {
    ProfilePersonalization? personalization,
  }) async {
    final bytes = VaultCryptography.secureBytes(32);
    final code = base64Url.encode(bytes);
    final key = SecretKeyData(bytes, overwriteWhenDestroyed: true);
    final clear = utf8.encode(
      jsonEncode({
        'name': profile.name,
        'grade': profile.grade,
        'events': history.map((e) => e.toJson()).toList(),
        if (personalization != null) ...{
          'version': 2,
          'personalization': personalization.toMap(),
        },
      }),
    );
    try {
      final box = await _cipher.encrypt(clear, secretKey: key, aad: _aad);
      final payload = base64Url.encode(box.concatenation());
      if (payload.length > _limit) {
        throw const FormatException('Transfer too large');
      }
      return (code: code, payload: payload);
    } finally {
      key.destroy();
      clear.fillRange(0, clear.length, 0);
    }
  }

  static Future<TransferData> open(String payload, String code) async {
    if (payload.length > _limit || payload.length < 40 || code.length != 44) {
      throw const FormatException('Invalid transfer');
    }
    final bytes = base64Url.decode(code);
    if (bytes.length != 32) throw const FormatException('Invalid key');
    final key = SecretKeyData(bytes, overwriteWhenDestroyed: true);
    try {
      final box = SecretBox.fromConcatenation(
        base64Url.decode(payload),
        nonceLength: 12,
        macLength: 16,
      );
      final clear = await _cipher.decrypt(box, secretKey: key, aad: _aad);
      try {
        final data = jsonDecode(utf8.decode(clear)) as Map;
        final name = data['name'] as String;
        final grade = data['grade'] as int;
        if (name.trim().isEmpty || name.length > 32 || grade < 1 || grade > 4) {
          throw const FormatException('Invalid profile');
        }
        final history = (data['events'] as List)
            .cast<Map<String, dynamic>>()
            .map(LearningObservation.fromJson)
            .toList();
        final personalization = switch (data['version'] ?? 1) {
          1 when !data.containsKey('personalization') => null,
          2 when data['personalization'] is Map<String, dynamic> =>
            ProfilePersonalization.fromTransfer(
              data['personalization'] as Map<String, dynamic>,
            ),
          _ => throw const FormatException('Unsupported transfer version'),
        };
        return (
          name: name,
          grade: grade,
          history: history,
          personalization: personalization,
        );
      } finally {
        clear.fillRange(0, clear.length, 0);
      }
    } finally {
      key.destroy();
    }
  }
}
