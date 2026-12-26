enum SpellingEntryKind {
  reminder(240),
  word(48);

  const SpellingEntryKind(this.maxLength);

  final int maxLength;

  String? normalize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.runes.length > maxLength) return null;
    if (this == word && !_wordPattern.hasMatch(trimmed)) return null;
    return trimmed;
  }

  static final _wordPattern = RegExp(
    r"^\p{L}[\p{L}\p{M}]*(?:[-’'][\p{L}\p{M}]+)*$",
    unicode: true,
  );
}

final class SpellingEntry {
  const SpellingEntry(this.id, this.kind, this.text);

  final int id;
  final SpellingEntryKind kind;
  final String text;

  static SpellingEntry? fromMap(Object? value) {
    if (value is! Map ||
        value['id'] is! int ||
        (value['id'] as int) < 1 ||
        value['text'] is! String) {
      return null;
    }
    final kind = SpellingEntryKind.values
        .where((kind) => kind.name == value['kind'])
        .firstOrNull;
    final text = kind?.normalize(value['text'] as String);
    if (kind == null || text == null) return null;
    return SpellingEntry(value['id'] as int, kind, text);
  }

  Map<String, Object> toMap() => {'id': id, 'kind': kind.name, 'text': text};
}

final class SpellingNotebook {
  const SpellingNotebook.empty() : entries = const [], _nextId = 1;
  SpellingNotebook._(Iterable<SpellingEntry> entries, this._nextId)
    : entries = List.unmodifiable(entries);

  static const maxEntries = 100;

  final List<SpellingEntry> entries;
  final int _nextId;

  factory SpellingNotebook.fromMap(Map<String, dynamic>? map) {
    final raw = map?['entries'];
    if (map?['version'] != 1 || raw is! List) {
      return const SpellingNotebook.empty();
    }
    final entries = <SpellingEntry>[];
    final ids = <int>{};
    var nextId = 1;
    for (final value in raw.take(maxEntries)) {
      final entry = SpellingEntry.fromMap(value);
      if (entry == null || !ids.add(entry.id)) continue;
      entries.add(entry);
      if (entry.id >= nextId) nextId = entry.id + 1;
    }
    final storedNext = map?['nextId'];
    if (storedNext is int && storedNext >= nextId) nextId = storedNext;
    return SpellingNotebook._(entries, nextId);
  }

  SpellingNotebook save(SpellingEntryKind kind, String raw, {int? id}) {
    final text = kind.normalize(raw);
    if (text == null) throw const FormatException('Invalid notebook entry');
    if (id == null) {
      if (entries.length >= maxEntries) throw StateError('Notebook full');
      return SpellingNotebook._([
        ...entries,
        SpellingEntry(_nextId, kind, text),
      ], _nextId + 1);
    }
    if (entries.every((entry) => entry.id != id)) {
      throw StateError('Notebook entry unavailable');
    }
    return SpellingNotebook._([
      for (final entry in entries)
        if (entry.id == id) SpellingEntry(id, kind, text) else entry,
    ], _nextId);
  }

  SpellingNotebook remove(int id) =>
      SpellingNotebook._(entries.where((entry) => entry.id != id), _nextId);

  Map<String, dynamic> toMap() => {
    'version': 1,
    'nextId': _nextId,
    'entries': entries.map((entry) => entry.toMap()).toList(),
  };
}
