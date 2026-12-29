import 'package:flutter/material.dart';

import '../controller/discovery_controller.dart';
import '../controller/practice_cursor.dart';
import '../model/discovery_tasks.dart';
import '../model/messages.dart';
import 'adventure_art.dart';
import 'adventure_scene.dart';
import 'companion_panel.dart';
import 'discovery_lesson.dart';
import 'focus_steps.dart';
import 'learning_layout.dart';
import 'learning_session_routes.dart';
import 'learning_text.dart';
import 'lesson_scene.dart';
import 'round_strings.dart';
import 'trail_progress.dart';
import 'storybook.dart';

String _label(DiscoveryArea area) => Messages.text('Explore_${area.name}');
IconData _icon(DiscoveryArea area) => switch (area) {
  DiscoveryArea.science => Icons.eco_outlined,
  DiscoveryArea.english => Icons.language,
  DiscoveryArea.travel => Icons.directions_bus_outlined,
  DiscoveryArea.math => Icons.straighten,
  DiscoveryArea.german => Icons.edit_note,
  DiscoveryArea.music => Icons.music_note_outlined,
  DiscoveryArea.art => Icons.palette_outlined,
  DiscoveryArea.design => Icons.architecture,
  DiscoveryArea.movement => Icons.directions_run,
};

Color _ink(DiscoveryArea area) => switch (area) {
  DiscoveryArea.math ||
  DiscoveryArea.science ||
  DiscoveryArea.movement => StationInk.green,
  DiscoveryArea.english ||
  DiscoveryArea.german ||
  DiscoveryArea.music => StationInk.blue,
  _ => StationInk.red,
};

String _shortName(DiscoveryArea area) => switch (area) {
  DiscoveryArea.english ||
  DiscoveryArea.science ||
  DiscoveryArea.music => _label(area),
  _ => Messages.text('Explore_short_${area.name}'),
};

class SubjectShortcuts extends StatelessWidget {
  const SubjectShortcuts({
    required this.open,
    this.illustrated = false,
    super.key,
  });
  final bool illustrated;
  final ValueChanged<DiscoveryArea> open;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final area in [
          DiscoveryArea.english,
          ...DiscoveryArea.values.where((a) => a != DiscoveryArea.english),
        ])
          if (illustrated)
            stationSign(
              context,
              _shortName(area),
              _icon(area),
              _ink(area),
              () => open(area),
              key: ValueKey(('subject', area)),
            )
          else
            FilledButton.tonalIcon(
              key: ValueKey(('subject', area)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: const Size(48, 48),
              ),
              onPressed: () => open(area),
              icon: Icon(_icon(area), size: 20),
              label: Text(_shortName(area)),
            ),
      ],
    ),
  );
}

class DiscoveryPage extends StatefulWidget {
  const DiscoveryPage({
    required this.grade,
    required this.cursor,
    required this.onSolved,
    this.initialArea,
    this.quiet = false,
    super.key,
  });
  final DiscoveryArea? initialArea;
  final int grade;
  final bool quiet;
  final PracticeCursor cursor;
  final VoidCallback onSolved;
  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> {
  late final c = DiscoveryController(
    widget.grade,
    widget.cursor,
    widget.onSolved,
  );
  @override
  void initState() {
    super.initState();
    if (widget.initialArea case final area?) c.open(area);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  bool _paused = false;
  void _pause(bool paused) {
    setState(() => _paused = paused);
    LearningPageRoute.setPaused(context, paused);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final area = c.area;
      final size = MediaQuery.sizeOf(context);
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final sheet = !wideLesson(context) && size.height < 670 * scale;
      final compact = size.width < (sheet ? 470 : 380) * scale;
      final shortTitle = area != null && size.width < 630 * scale;
      final guide = area != null && c.active;
      final change = LessonAction(
        discoverMore,
        Icons.swap_horiz,
        _switch,
        showLabel: true,
      );
      final title = area == null
          ? Messages.text('Explore_title')
          : _label(area);
      return PopScope(
        canPop: area == null,
        onPopInvokedWithResult: (popped, _) {
          if (popped) return;
          if (_paused) {
            _pause(false);
          } else {
            c.close();
          }
        },
        child: Column(
          children: [
            if (!widget.quiet && !_paused) _path(),
            Expanded(
              child: Scaffold(
                appBar: AppBar(
                  leading: area == null
                      ? null
                      : BackButton(
                          onPressed: _paused ? () => _pause(false) : c.close,
                        ),
                  titleSpacing: shortTitle ? 0 : null,
                  title: compact && area != null && !_paused
                      ? change
                      : shortTitle
                      ? Text(
                          _shortName(area),
                          semanticsLabel: title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        )
                      : Text(title),
                  actions: area == null || _paused
                      ? null
                      : [
                          if (!compact) change,
                          if (sheet && guide)
                            DiscoveryHelpButton(c, widget.grade),
                          LessonAction(
                            RoundStrings.pause,
                            Icons.pause_circle_outline,
                            () => _pause(true),
                          ),
                        ],
                ),
                body: LessonScene(
                  quiet: widget.quiet,
                  child: _paused
                      ? LessonPause(resume: () => _pause(false))
                      : LessonFrame(
                          width: 720,
                          guide: guide && !sheet
                              ? discoveryGuide(c, widget.grade)
                              : null,
                          lesson: area == null
                              ? _subjects()
                              : DiscoveryLesson(
                                  c,
                                  quiet: widget.quiet,
                                  grade: widget.grade,
                                  nextSubject: _label(c.nextArea),
                                ),
                        ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _subjects() {
    final plain =
        widget.quiet ||
        stepByStep(context) ||
        MediaQuery.highContrastOf(context);
    return SingleChildScrollView(
      key: const ValueKey('subject-overview'),
      padding: learningPagePadding(context),
      child: LearningFields(
        children: [
          for (final subject in DiscoveryArea.values)
            _SubjectTile(
              area: subject,
              illustrated: !plain,
              resume: c.hasProject(subject),
              progress: widget.quiet
                  ? null
                  : Messages.text(
                      'Explore_progress',
                      values: {
                        'n': c.count(subject),
                        'total': DiscoveryCatalog.forGrade(
                          subject,
                          widget.grade,
                        ).length,
                      },
                    ),
              open: () => c.open(subject),
            ),
        ],
      ),
    );
  }

  Widget _path() {
    final total = c.total;
    final n = c.completed;
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.secondaryContainer,
      child: InkWell(
        key: const ValueKey('trail-progress'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: Text(Messages.text('Explore_path')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Messages.text(
                    n == total ? 'Explore_complete' : 'Explore_goal',
                  ),
                ),
                if (n == total) Text(Messages.text('Trail_newWorld')),
                for (final a in DiscoveryArea.values)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_label(a)),
                    trailing: Text(
                      '${c.count(a)}/${DiscoveryCatalog.forGrade(a, widget.grade).length}',
                    ),
                    onTap: () {
                      Navigator.pop(dialog);
                      c.open(a);
                    },
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Semantics(
            liveRegion: true,
            button: true,
            label:
                "${Messages.text('Explore_path')}. ${Messages.text('Explore_progress', values: {'n': n, 'total': total})}",
            child: ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                constraints: const BoxConstraints(minHeight: 48),
                child: TrailMeter(
                  title: Messages.text('Explore_path'),
                  completed: n,
                  total: total,
                  group: 4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _switch() async {
    final chosen = await showDialog<int>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: Text(discoverMore),
        children: [
          if (!widget.quiet)
            if (c.firstOpen(c.area!) case final open?)
              ListTile(
                leading: const Icon(Icons.arrow_forward),
                title: Text(Messages.text('Explore_firstOpen')),
                onTap: () => Navigator.pop(dialog, open),
              ),
          for (final (i, task) in c.tasks.indexed)
            ListTile(
              selected: i == c.index,
              leading: Icon(
                c.pending(c.area!, i) != null
                    ? Icons.play_circle_outline
                    : !widget.quiet && c.done(c.area!, i)
                    ? Icons.check_circle_outline
                    : task.transfer
                    ? Icons.extension_outlined
                    : Icons.circle_outlined,
              ),
              title: LearningText.instruction(task.title),
              trailing: widget.quiet ? null : Text('${i + 1}'),
              onTap: () => Navigator.pop(dialog, i),
            ),
        ],
      ),
    );
    if (mounted && chosen != null && c.area != null) {
      c.open(c.area!, position: chosen);
    }
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({
    required this.area,
    required this.illustrated,
    required this.resume,
    required this.progress,
    required this.open,
  });

  final DiscoveryArea area;
  final bool illustrated, resume;
  final String? progress;
  final VoidCallback open;

  Widget _illustration() => switch (area) {
    DiscoveryArea.science => const StoryArt(7),
    DiscoveryArea.english => const StoryArt(1),
    DiscoveryArea.travel => const StoryArt(4),
    DiscoveryArea.math => const StoryArt(0),
    DiscoveryArea.german => const StoryArt(3),
    DiscoveryArea.music => const StoryPicture('music', 5),
    DiscoveryArea.art => const StoryPicture('art', 5),
    DiscoveryArea.design => const StoryArt(2),
    DiscoveryArea.movement => const StoryArt(6),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = illustrated && theme.brightness == Brightness.light
        ? _ink(area)
        : colors.onSurface;
    return Material(
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 12,
              children: [
                if (illustrated)
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: 64,
                      child: _illustration(),
                    ),
                  )
                else
                  Icon(_icon(area), color: ink),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _label(area),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (progress case final label?)
                        Text(label, style: theme.textTheme.labelMedium),
                      if (resume)
                        Text(
                          Messages.text('Explore_resume'),
                          style: theme.textTheme.labelLarge,
                        ),
                    ],
                  ),
                ),
                Icon(
                  resume ? Icons.play_circle_outline : Icons.chevron_right,
                  color: ink,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
