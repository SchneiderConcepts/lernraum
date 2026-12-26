import 'package:flutter/material.dart';

import '../controller/knowledge_controller.dart';
import '../model/knowledge_catalog.dart';
import 'knowledge_coverage_page.dart';
import 'knowledge_coverage_text.dart';
import 'knowledge_text.dart';

class KnowledgeEntry extends StatefulWidget {
  const KnowledgeEntry({super.key, this.isUnlocked});

  final bool Function()? isUnlocked;

  @override
  State<KnowledgeEntry> createState() => _KnowledgeEntryState();
}

class _KnowledgeEntryState extends State<KnowledgeEntry> {
  MaterialPageRoute<void>? _coverageRoute;

  bool _isUnlocked() => mounted && widget.isUnlocked?.call() == true;

  Future<void> _openCoverage() async {
    if (!_isUnlocked() || _coverageRoute != null) return;
    final route = MaterialPageRoute<void>(
      builder: (_) => KnowledgeCoveragePage(isUnlocked: _isUnlocked),
    );
    _coverageRoute = route;
    try {
      await Navigator.of(context).push(route);
    } finally {
      if (_coverageRoute == route) _coverageRoute = null;
    }
  }

  void _closeCoverage() {
    final route = _coverageRoute;
    if (route == null) return;
    _coverageRoute = null;
    // The guardian timer can remove this entry while the detail route is visible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route.navigator case final navigator? when route.isActive) {
        navigator.removeRoute(route);
      }
    });
  }

  @override
  void didUpdateWidget(KnowledgeEntry oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isUnlocked()) _closeCoverage();
  }

  @override
  void dispose() {
    _closeCoverage();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(KnowledgeText.title),
    children: [
      if (_isUnlocked())
        Padding(
          padding: const EdgeInsets.all(12),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.list_alt_outlined),
            label: Text(KnowledgeCoverageText.title),
            onPressed: _openCoverage,
          ),
        ),
      _KnowledgeContents(isUnlocked: widget.isUnlocked),
    ],
  );
}

class _KnowledgeContents extends StatefulWidget {
  const _KnowledgeContents({required this.isUnlocked});

  final bool Function()? isUnlocked;

  @override
  State<_KnowledgeContents> createState() => _KnowledgeContentsState();
}

class _KnowledgeContentsState extends State<_KnowledgeContents> {
  late final _controller = KnowledgeController.open();
  late final _initialCatalog = _controller.then((controller) async {
    return (catalog: await controller.read(), controller: controller);
  });
  final _input = TextEditingController();
  KnowledgeCatalog? _updated;
  String? _notice;
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _install(KnowledgeController controller) async {
    bool isAuthorized() => mounted && widget.isUnlocked?.call() == true;
    if (!isAuthorized() || _busy) return;

    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final installed = await controller.install(
        _input.text,
        isAuthorized: isAuthorized,
      );
      if (!mounted) return;
      _input.clear();
      _updated = installed;
      _notice = KnowledgeText.installed;
    } on Exception {
      if (mounted) _notice = KnowledgeText.importFailed;
    } on StateError {
      if (mounted) _notice = KnowledgeText.importFailed;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _import(KnowledgeController controller) => ExpansionTile(
    title: Text(KnowledgeText.importTitle),
    childrenPadding: const EdgeInsets.all(16),
    children: [
      TextField(
        controller: _input,
        enabled: !_busy,
        maxLength: KnowledgeController.maxEncodedLength,
        maxLines: 3,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        decoration: InputDecoration(labelText: KnowledgeText.importField),
      ),
      FilledButton(
        onPressed: _busy ? null : () => _install(controller),
        child: Text(KnowledgeText.importAction),
      ),
      if (_busy) const LinearProgressIndicator(),
      if (_notice case final notice?)
        Semantics(liveRegion: true, child: Text(notice)),
    ],
  );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _initialCatalog,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const LinearProgressIndicator();
      }
      if (!snapshot.hasData) return Text(KnowledgeText.error);
      final state = snapshot.requireData;
      final catalog = _updated ?? state.catalog;
      final subjects = catalog.competencies
          .map((entry) => entry.subject)
          .toSet();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(KnowledgeText.revision(catalog.revision)),
            subtitle: Text(
              catalog.approved ? KnowledgeText.approved : KnowledgeText.pending,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(KnowledgeText.scope),
          ),
          for (final subject in subjects)
            ExpansionTile(
              title: Text(subject),
              children: [
                for (final entry in catalog.competencies.where(
                  (entry) => entry.subject == subject,
                ))
                  ListTile(
                    title: Text(entry.title),
                    subtitle: Text(
                      '${entry.section} · ${KnowledgeText.grades(entry.grades)}',
                    ),
                  ),
              ],
            ),
          ExpansionTile(
            title: Text(KnowledgeText.knowledge),
            children: [
              ListTile(title: Text(KnowledgeText.general)),
              for (final article in catalog.articles)
                ListTile(
                  title: Text(article.title),
                  subtitle: Text(
                    '${article.body}\n\n${catalog.sources[article.source]!.title}',
                  ),
                ),
            ],
          ),
          ExpansionTile(
            title: Text(KnowledgeText.sources),
            children: [
              for (final source in catalog.sources.values)
                ListTile(
                  title: Text(source.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(source.edition),
                      Text(
                        KnowledgeText.accessed(switch (DateTime.tryParse(
                          source.accessed,
                        )) {
                          final date? => MaterialLocalizations.of(
                            context,
                          ).formatCompactDate(date),
                          null => source.accessed,
                        }),
                      ),
                      Text(source.rights),
                      SelectableText(source.url.toString()),
                    ],
                  ),
                ),
            ],
          ),
          if (state.controller.canImport && widget.isUnlocked?.call() == true)
            _import(state.controller),
        ],
      );
    },
  );
}
