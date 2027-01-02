import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode;

import '../model/session_access.dart';

// Only unfinished workspace state, never report events or assessment history.
final class Checkpoints {
  Checkpoints(
    this._directory, {
    required ProfileGrant this._grant,
    this._settings = false,
  });
  Checkpoints.synthetic(this._directory) : _grant = null, _settings = false {
    if (!kDebugMode) throw StateError('Test fixture unavailable');
  }
  final ProfileGrant? _grant;
  final bool _settings;
  bool boundTo(ProfileGrant grant) => identical(_grant, grant);
  bool _allows(String id, String area, {bool write = false}) {
    final grant = _grant;
    if (grant == null) return true;
    if (id == 'app') {
      return grant.valid &&
          _settings &&
          (grant.guardian ||
              area == 'apiUsage' ||
              (!write && (area == 'appearance' || area == 'api')));
    }
    return grant.allows(id);
  }

  void _check(String id, String area) {
    if (!_allows(id, area, write: true)) throw StateError('Write denied');
  }

  final Directory _directory;
  final _data = <String, Map<String, dynamic>>{};
  File get _file => File.fromUri(_directory.uri.resolve('workspace.json'));
  late Future<void> _tail = Future.value();
  Future<void> get flushed => _tail;
  Future<void> load() async {
    if (_grant?.valid == false) throw StateError('Expired');

    if (!await _file.exists()) return;
    try {
      final raw = jsonDecode(await _file.readAsString());
      if (raw is Map<String, dynamic> &&
          raw['version'] == 1 &&
          raw['entries'] is Map) {
        for (final entry in (raw['entries'] as Map).entries) {
          if (entry.value is Map<String, dynamic>) {
            _data[entry.key as String] = entry.value as Map<String, dynamic>;
          } else if (_grant != null) {
            throw const FormatException('Invalid workspace entry');
          }
        }
      } else if (_grant != null) {
        throw const FormatException('Invalid workspace');
      }
    } on FormatException {
      if (_grant != null) rethrow;
      return;
    }
  }

  Map<String, dynamic>? read(String profile, String area) =>
      _allows(profile, area) ? _data['$profile/$area'] : null;
  Future<void> save(String profile, String area, Map<String, dynamic>? value) =>
      _update(() => _check(profile, area), (updated) {
        final key = '$profile/$area';
        if (value == null) {
          updated.remove(key);
        } else {
          updated[key] = value;
        }
      });

  Future<void> saveProfileSettings(
    String profile,
    Map<String, Map<String, dynamic>> values,
  ) => _update(() => _check(profile, ""), (updated) {
    for (final entry in values.entries) {
      updated['$profile/${entry.key}'] = entry.value;
    }
  });

  Future<void> removeProfile(String profile) => _update(
    () => _grant?.requireGuardian(),
    (updated) => updated.removeWhere((key, _) => key.startsWith('$profile/')),
  );

  Future<void> _update(
    void Function() validate,
    void Function(Map<String, Map<String, dynamic>>) change,
  ) {
    validate();
    final write = _tail.then((_) async {
      validate();
      final updated = {..._data};
      change(updated);
      await _directory.create(recursive: true);
      final temporary = File('${_file.path}.tmp');
      validate();
      await temporary.writeAsString(
        jsonEncode({'version': 1, 'entries': updated}),
        flush: true,
      );
      validate();
      await temporary.rename(_file.path);
      _data
        ..clear()
        ..addAll(updated);
    });
    _tail = write.catchError((Object _) {});
    return write;
  }
}
