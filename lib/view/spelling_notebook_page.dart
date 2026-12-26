import 'lesson_scene.dart';
import 'practice_sheet.dart';

import 'package:flutter/material.dart';

import '../controller/app_controller.dart';
import '../model/spelling_notebook.dart';
import 'learning_layout.dart';
import 'learning_text.dart';
import 'spelling_practice_panel.dart';
import 'spelling_text.dart';

class SpellingNotebookPage extends StatefulWidget {
  const SpellingNotebookPage({
    required this.controller,
    required this.profileId,
    required this.grade,
    super.key,
  });

  final AppController controller;
  final String profileId;
  final int grade;

  @override
  State<SpellingNotebookPage> createState() => _SpellingNotebookPageState();
}

class _SpellingNotebookPageState extends State<SpellingNotebookPage> {
  bool _exercises = false;

  void _edit(SpellingEntryKind kind, [SpellingEntry? entry]) {
    showDialog<void>(
      context: context,
      builder: (context) => _EntryEditor(
        kind: kind,
        entry: entry,
        onSave: (text) => widget.controller.saveSpellingEntry(
          widget.profileId,
          kind,
          text,
          id: entry?.id,
        ),
      ),
    );
  }

  Future<void> _remove(SpellingEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(SpellingText.removeQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(SpellingText.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(SpellingText.remove),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await widget.controller.removeSpellingEntry(widget.profileId, entry.id);
    } on Exception {
      if (mounted) _showError();
    } on StateError {
      if (mounted) _showError();
    }
  }

  void _showError() =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(SpellingText.changeError)));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(SpellingText.open),
      actions: [
        LessonAction(
          _exercises ? SpellingText.notebook : SpellingText.exercises,
          _exercises ? Icons.menu_book_outlined : Icons.edit_outlined,
          () => setState(() => _exercises = !_exercises),
        ),
      ],
    ),
    body: PracticeSheet(
      width: 660,
      tip: _exercises ? 'spelling' : null,
      activity: 'spelling',
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final notebook = widget.controller.spellingNotebookFor(
            widget.profileId,
          );
          return ListView(
            shrinkWrap: true,
            padding: learningPagePadding(context),
            children: [
              if (_exercises)
                SpellingPracticePanel(
                  grade: widget.grade,
                  notebook: notebook,
                  openNotebook: () => setState(() => _exercises = false),
                )
              else
                ..._notebook(context, notebook),
            ],
          );
        },
      ),
    ),
  );
  List<Widget> _notebook(BuildContext context, SpellingNotebook notebook) {
    final theme = Theme.of(context);
    final hasSpace = notebook.entries.length < SpellingNotebook.maxEntries;
    return [
      Semantics(
        header: true,
        child: Text(SpellingText.entries, style: theme.textTheme.titleLarge),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: hasSpace
                ? () => _edit(SpellingEntryKind.reminder)
                : null,
            icon: const Icon(Icons.add),
            label: Text(SpellingText.addReminder),
          ),
          OutlinedButton.icon(
            onPressed: hasSpace ? () => _edit(SpellingEntryKind.word) : null,
            icon: const Icon(Icons.add),
            label: Text(SpellingText.addWord),
          ),
        ],
      ),
      const SizedBox(height: 12),
      if (notebook.entries.isEmpty) Text(SpellingText.empty),
      if (!hasSpace) Text(SpellingText.full),
      for (final entry in notebook.entries)
        Padding(
          key: ValueKey(entry.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: LearningSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(SpellingText.entryKind(entry.kind)),
                Text(entry.text, style: theme.textTheme.bodyLarge),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => _edit(entry.kind, entry),
                      child: Text(SpellingText.edit),
                    ),
                    TextButton(
                      onPressed: () => _remove(entry),
                      child: Text(SpellingText.remove),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 20),
      ExpansionTile(
        title: Text(SpellingText.rules),
        children: [
          for (final key in SpellingText.ruleKeys)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: LearningText.selectedHelp(SpellingText.rule(key)),
            ),
        ],
      ),
    ];
  }
}

class _EntryEditor extends StatefulWidget {
  const _EntryEditor({
    required this.kind,
    required this.entry,
    required this.onSave,
  });

  final SpellingEntryKind kind;
  final SpellingEntry? entry;
  final Future<void> Function(String) onSave;

  @override
  State<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<_EntryEditor> {
  final _form = GlobalKey<FormState>();
  late final _input = TextEditingController(text: widget.entry?.text);
  bool _saving = false, _failed = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.onSave(_input.text);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final word = kind == SpellingEntryKind.word;
    return AlertDialog(
      title: Text(
        widget.entry != null
            ? SpellingText.edit
            : (word ? SpellingText.addWord : SpellingText.addReminder),
      ),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _input,
              decoration: InputDecoration(
                labelText: SpellingText.entryKind(kind),
              ),
              autofocus: true,
              enabled: !_saving,
              minLines: word ? 1 : 3,
              maxLines: word ? 1 : 5,
              maxLength: kind.maxLength,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              validator: (value) => kind.normalize(value ?? '') != null
                  ? null
                  : (word
                        ? SpellingText.invalidWord
                        : SpellingText.invalidReminder),
              onFieldSubmitted: word ? (_) => _save() : null,
            ),
            if (_failed)
              Semantics(
                liveRegion: true,
                child: Text(SpellingText.changeError),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(SpellingText.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(SpellingText.save),
        ),
      ],
    );
  }
}
