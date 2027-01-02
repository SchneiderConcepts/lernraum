import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show kDebugMode;

import '../model/session_access.dart';
import '../model/learner_profile.dart';

final class ProfileStore {
  ProfileStore(this._directory, {required ProfileGrant this._grant});
  ProfileStore.synthetic(this._directory) : _grant = null {
    if (!kDebugMode) throw StateError('Test fixture unavailable');
  }
  final ProfileGrant? _grant;
  bool boundTo(ProfileGrant grant) => identical(grant, _grant);

  final Directory _directory;
  static final _random = Random.secure();
  File get _profiles => File.fromUri(_directory.uri.resolve('profiles.json'));

  Future<List<LearnerProfile>> read() async {
    if (_grant?.valid == false) throw StateError('Expired');
    if (!await _profiles.exists()) return [];
    final data =
        jsonDecode(await _profiles.readAsString()) as Map<String, dynamic>;
    if (data['version'] != 1) {
      throw const FormatException('Unknown profile format');
    }
    final profiles = (data['profiles'] as List)
        .cast<Map<String, dynamic>>()
        .map(LearnerProfile.fromJson)
        .toList();
    if (profiles.map((p) => p.id).toSet().length != profiles.length ||
        profiles.any(
          (p) =>
              p.id.isEmpty ||
              p.id == 'app' ||
              p.id.contains('/') ||
              p.grade < 1 ||
              p.grade > 4,
        )) {
      throw const FormatException('Ambiguous profiles');
    }
    if (_grant?.valid == false) throw StateError('Expired');
    return profiles.where((p) => _grant?.allows(p.id) ?? true).toList();
  }

  Future<void> save(List<LearnerProfile> profiles) async {
    _grant?.requireGuardian();
    await _directory.create(recursive: true);
    final temporary = File.fromUri(_directory.uri.resolve('profiles.tmp'));
    _grant?.requireGuardian();
    await temporary.writeAsString(
      jsonEncode({
        'version': 1,
        'profiles': profiles.map((profile) => profile.toJson()).toList(),
      }),
      flush: true,
    );
    _grant?.requireGuardian();
    await temporary.rename(_profiles.path);
  }

  LearnerProfile create(String name, int grade) {
    _grant?.requireGuardian();
    return LearnerProfile(
      id: base64Url.encode(List.generate(18, (_) => _random.nextInt(256))),
      name: name,
      grade: grade,
    );
  }
}
