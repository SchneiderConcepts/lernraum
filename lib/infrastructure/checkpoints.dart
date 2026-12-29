import 'dart:convert';
import 'dart:io';

// Only unfinished workspace state, never report events or assessment history.
final class Checkpoints {
  Checkpoints(this.directory);
  final Directory directory;
  final _data = <String, Map<String, dynamic>>{};
  File get _file => File.fromUri(directory.uri.resolve('workspace.json'));
  late Future<void> _tail = Future.value();
  Future<void> get flushed => _tail;
  Future<void> load() async {
    if (!await _file.exists()) return;
    try {
      final raw = jsonDecode(await _file.readAsString());
      if (raw is Map<String, dynamic> &&
          raw['version'] == 1 &&
          raw['entries'] is Map) {
        for (final entry in (raw['entries'] as Map).entries) {
          if (entry.value is Map<String, dynamic>) {
            _data[entry.key as String] = entry.value as Map<String, dynamic>;
          }
        }
      }
    } on FormatException {
      return;
    }
  }

  Map<String, dynamic>? read(String profile, String area) =>
      _data['$profile/$area'];
  Future<void> save(String profile, String area, Map<String, dynamic>? value) =>
      _update((updated) {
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
  ) => _update((updated) {
    for (final entry in values.entries) {
      updated['$profile/${entry.key}'] = entry.value;
    }
  });

  Future<void> removeProfile(String profile) => _update(
    (updated) => updated.removeWhere((key, _) => key.startsWith('$profile/')),
  );

  Future<void> _update(
    void Function(Map<String, Map<String, dynamic>>) change,
  ) {
    final write = _tail.then((_) async {
      final updated = {..._data};
      change(updated);
      await directory.create(recursive: true);
      final temporary = File('${_file.path}.tmp');
      await temporary.writeAsString(
        jsonEncode({'version': 1, 'entries': updated}),
        flush: true,
      );
      await temporary.rename(_file.path);
      _data
        ..clear()
        ..addAll(updated);
    });
    _tail = write.catchError((Object _) {});
    return write;
  }
}
