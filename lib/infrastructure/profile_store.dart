import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../model/learner_profile.dart';

final class ProfileStore {
  ProfileStore(this.directory);

  final Directory directory;
  static final _random = Random.secure();
  File get _profiles => File.fromUri(directory.uri.resolve('profiles.json'));

  Future<List<LearnerProfile>> read() async {
    if (!await _profiles.exists()) return [];
    final data =
        jsonDecode(await _profiles.readAsString()) as Map<String, dynamic>;
    if (data['version'] != 1) {
      throw const FormatException('Unknown profile format');
    }
    return (data['profiles'] as List)
        .cast<Map<String, dynamic>>()
        .map(LearnerProfile.fromJson)
        .toList();
  }

  Future<void> save(List<LearnerProfile> profiles) async {
    await directory.create(recursive: true);
    final temporary = File.fromUri(directory.uri.resolve('profiles.tmp'));
    await temporary.writeAsString(
      jsonEncode({
        'version': 1,
        'profiles': profiles.map((profile) => profile.toJson()).toList(),
      }),
      flush: true,
    );
    await temporary.rename(_profiles.path);
  }

  LearnerProfile create(String name, int grade) => LearnerProfile(
    id: base64Url.encode(List.generate(18, (_) => _random.nextInt(256))),
    name: name,
    grade: grade,
  );
}
