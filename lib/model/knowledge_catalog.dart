import 'dart:convert';

typedef KnowledgeSource = ({
  String id,
  String title,
  Uri url,
  String edition,
  String rights,
  String accessed,
});
typedef KnowledgeCompetency = ({
  String id,
  String title,
  String subject,
  String section,
  List<int> grades,
  String source,
});
typedef KnowledgeArticle = ({
  String id,
  String title,
  String body,
  String source,
});

final class KnowledgeCatalog {
  const KnowledgeCatalog._({
    required this.revision,
    required this.approved,
    required this.sources,
    required this.competencies,
    required this.articles,
  });

  factory KnowledgeCatalog.parse(String content) {
    final root = _object(jsonDecode(content), const {
      'schema',
      'revision',
      'reviewStatus',
      'sources',
      'competencies',
      'articles',
    });
    final revision = root['revision'];
    final review = root['reviewStatus'];
    if (root['schema'] != 1 ||
        revision is! int ||
        revision < 1 ||
        (review != 'pending' && review != 'approved')) {
      throw const FormatException('Unsupported knowledge catalog metadata');
    }
    final sources = <String, KnowledgeSource>{};
    for (final entry in _entries(root, 'sources')) {
      final item = _object(entry, const {
        'id',
        'title',
        'url',
        'edition',
        'rights',
        'accessed',
      });
      final id = _text(item, 'id');
      final url = Uri.tryParse(_text(item, 'url'));
      final accessed = _text(item, 'accessed');
      if (sources.containsKey(id) ||
          url == null ||
          url.scheme != 'https' ||
          url.host.isEmpty ||
          url.userInfo.isNotEmpty ||
          !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(accessed) ||
          DateTime.tryParse(accessed) == null) {
        throw const FormatException('Invalid knowledge source');
      }
      sources[id] = (
        id: id,
        title: _text(item, 'title'),
        url: url,
        edition: _text(item, 'edition'),
        rights: _text(item, 'rights'),
        accessed: accessed,
      );
    }
    final competencies = <KnowledgeCompetency>[];
    final competencyIds = <String>{};
    for (final entry in _entries(root, 'competencies')) {
      final item = _object(entry, const {
        'id',
        'title',
        'subject',
        'section',
        'grades',
        'source',
      });
      final id = _text(item, 'id');
      final grades = _entries(item, 'grades');
      final source = _text(item, 'source');
      if (!competencyIds.add(id) ||
          !sources.containsKey(source) ||
          grades.any((grade) => grade is! int || grade < 1 || grade > 4) ||
          grades.toSet().length != grades.length) {
        throw const FormatException('Invalid knowledge competency');
      }
      competencies.add((
        id: id,
        title: _text(item, 'title'),
        subject: _text(item, 'subject'),
        section: _text(item, 'section'),
        grades: List<int>.unmodifiable(grades),
        source: source,
      ));
    }
    final articles = <KnowledgeArticle>[];
    final articleIds = <String>{};
    for (final entry in _entries(root, 'articles')) {
      final item = _object(entry, const {'id', 'title', 'body', 'source'});
      final id = _text(item, 'id');
      final source = _text(item, 'source');
      if (!articleIds.add(id) || !sources.containsKey(source)) {
        throw const FormatException('Invalid knowledge article');
      }
      articles.add((
        id: id,
        title: _text(item, 'title'),
        body: _text(item, 'body'),
        source: source,
      ));
    }
    return KnowledgeCatalog._(
      revision: revision,
      approved: review == 'approved',
      sources: Map.unmodifiable(sources),
      competencies: List.unmodifiable(competencies),
      articles: List.unmodifiable(articles),
    );
  }

  final int revision;
  final bool approved;
  final Map<String, KnowledgeSource> sources;
  final List<KnowledgeCompetency> competencies;
  final List<KnowledgeArticle> articles;

  static Map<String, dynamic> _object(Object? value, Set<String> keys) {
    if (value is! Map<String, dynamic> ||
        value.length != keys.length ||
        !value.keys.every(keys.contains)) {
      throw const FormatException('Invalid knowledge catalog fields');
    }
    return value;
  }

  static String _text(Map<String, dynamic> item, String key) {
    final value = item[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing catalog text: $key');
    }
    return value;
  }

  static List<dynamic> _entries(Map<String, dynamic> item, String key) {
    final values = item[key];
    if (values is! List || values.isEmpty) {
      throw FormatException('Missing catalog list: $key');
    }
    return values;
  }
}
