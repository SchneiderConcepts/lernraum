import 'package:flutter/material.dart';

import '../controller/guardian_controller.dart';
import '../model/app_text.dart';
import '../model/learning_observation.dart';
import 'guardian_credentials.dart';
import 'overview_text.dart';

class ArchiveReport extends StatefulWidget {
  const ArchiveReport({
    super.key,
    required this.controller,
    required this.profileId,
    required this.report,
    required this.active,
    required this.expanded,
    required this.onChanged,
  });
  final GuardianController controller;
  final String profileId;
  final Widget active;
  final bool expanded;
  final ValueChanged<bool> onChanged;
  final Widget Function(List<LearningObservation>) report;
  @override
  State<ArchiveReport> createState() => _ArchiveReportState();
}

class _ArchiveReportState extends State<ArchiveReport> {
  late final _archives = widget.controller.archives();
  final _code = TextEditingController();
  String? _selected;
  bool _recovery = false, _busy = false, _failed = false;
  List<LearningObservation>? _events;

  @override
  void dispose() {
    _code.clear();
    _code.dispose();
    super.dispose();
  }

  Future<void> _open(String id) async {
    if (_busy || !widget.controller.isUnlocked) return;
    final code = _code.text.trim();
    _code.clear();
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final events = await widget.controller.readArchive(
        id,
        widget.profileId,
        code,
        recovery: _recovery,
      );
      if (mounted && widget.controller.isUnlocked) {
        setState(() => _events = events);
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, DateTime>>(
    future: _archives,
    builder: (context, state) {
      if (state.hasError) {
        return Column(
          children: [Text(OverviewText.archiveFailed), widget.active],
        );
      }
      if (!state.hasData) return widget.active;
      final dates = state.requireData;
      if (dates.isEmpty) return widget.active;
      final id = _selected ?? dates.keys.first;
      final format = MaterialLocalizations.of(context);
      final names = {
        for (final (index, entry) in dates.entries.indexed)
          entry.key: OverviewText.archiveName(
            dates.length - index,
            format.formatCompactDate(entry.value),
          ),
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.expanded) ...[
            Text(OverviewText.archiveHint),
            OutlinedButton.icon(
              icon: const Icon(Icons.archive_outlined),
              label: Text(OverviewText.archive),
              onPressed: () => widget.onChanged(true),
            ),
            widget.active,
          ] else ...[
            OutlinedButton.icon(
              icon: const Icon(Icons.arrow_back),
              label: Text(OverviewText.back),
              onPressed: _busy
                  ? null
                  : () {
                      _code.clear();
                      setState(() {
                        widget.onChanged(false);
                        _events = null;
                        _failed = false;
                      });
                    },
            ),
            Text(OverviewText.archiveInfo),
            DropdownButton<String>(
              isExpanded: true,
              value: id,
              items: [
                for (final entry in names.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: _busy
                  ? null
                  : (value) {
                      _code.clear();
                      setState(() {
                        _selected = value;
                        _events = null;
                        _failed = false;
                        _recovery = false;
                      });
                    },
            ),
            if (_events case final events?) ...[
              if (events.isEmpty)
                Text(OverviewText.archiveEmpty)
              else
                widget.report(events),
              const Divider(thickness: 2),
            ] else ...[
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _recovery,
                onChanged: _busy
                    ? null
                    : (value) {
                        _code.clear();
                        setState(() => _recovery = value ?? false);
                      },
                title: Text(OverviewText.recovery),
              ),
              TextField(
                controller: _code,
                enabled: !_busy,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                keyboardType: TextInputType.visiblePassword,
                decoration: InputDecoration(
                  labelText: _recovery
                      ? CredentialText.existingRecovery
                      : CredentialText.existingCode,
                  errorText: _failed ? OverviewText.archiveFailed : null,
                  errorMaxLines: 4,
                ),
                onSubmitted: (_) => _open(id),
              ),
              if (_busy)
                const LinearProgressIndicator()
              else
                FilledButton(
                  onPressed: () => _open(id),
                  child: Text(AppText.unlock),
                ),
            ],
          ],
        ],
      );
    },
  );
}
