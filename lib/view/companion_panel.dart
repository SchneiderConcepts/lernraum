import 'focus_steps.dart';
import '../model/companion_identity.dart';

import 'package:flutter/material.dart';

import '../controller/app_controller.dart';
import '../infrastructure/companion_api.dart';
import '../services/learning_companion.dart';
import 'companion_portrait.dart';
import 'companion_text.dart';
import 'learning_layout.dart';
import 'learning_text.dart';
import 'read_aloud.dart';
import '../model/messages.dart';

class CompanionScope extends InheritedNotifier<AppController> {
  const CompanionScope({
    super.key,
    required this.api,
    AppController? controller,
    required super.child,
  }) : super(notifier: controller);
  final CompanionApi? api;
  static CompanionScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CompanionScope>();
  @override
  bool updateShouldNotify(CompanionScope oldWidget) =>
      super.updateShouldNotify(oldWidget) || api != oldWidget.api;
}

enum _HelpQuestion { hint, plan, check, example, pause, privacy }

class CompanionPanel extends StatefulWidget {
  const CompanionPanel({
    super.key,
    required this.activity,
    required this.hint,
    this.hintLocale = 'de_AT',
    required this.onHelp,
    this.example,
    this.tools,
    this.schoolGrade,
    this.onPlan,
    this.enabled = true,
    this.asSheet = false,
  });
  final String activity, hint, hintLocale;
  final VoidCallback onHelp;
  final VoidCallback? onPlan;
  final String? example;
  final Widget? tools;
  final int? schoolGrade;
  final bool enabled, asSheet;
  @override
  State<CompanionPanel> createState() => _CompanionPanelState();
}

class _CompanionPanelState extends State<CompanionPanel> {
  Strategy? _strategy;
  _HelpQuestion _question = _HelpQuestion.hint;
  int _step = 0;
  bool _ready = false;
  int _revision = 0;
  bool _ai = false, _started = false;

  String? _profileId;
  bool _showCompanion = true;

  @override
  void initState() {
    super.initState();
    if (widget.asSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_started) _open();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = CompanionScope.of(context)?.notifier;
    final profileId = controller?.selected?.id;
    final showCompanion =
        controller?.preferencesFor(profileId).showCompanion ?? true;
    if (_profileId == profileId && _showCompanion == showCompanion) return;
    _profileId = profileId;
    _showCompanion = showCompanion;
    _revision++;
    _strategy = null;
    _question = _HelpQuestion.hint;
    _step = 0;
    _ready = false;
    _started = false;
    _ai = false;
  }

  Future<void> _open() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final revision = ++_revision;
    widget.onHelp();
    final api = _showCompanion ? CompanionScope.of(context)?.api : null;
    setState(() {
      _strategy = const LearningCompanion().suggest(
        widget.activity,
        retry: _started,
      );
      _started = true;
      _question = _HelpQuestion.hint;
      _ai = false;
    });
    final next = await api?.suggest(LearningCompanion.goalFor(widget.activity));
    if (mounted && revision == _revision && next != null) {
      setState(() {
        _strategy = next;
        _ai = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = CompanionScope.of(context)?.notifier;
    final profileId = _profileId;
    final schoolGrade = widget.schoolGrade ?? controller?.selected?.grade ?? 1;
    final identity = _showCompanion && profileId != null
        ? controller?.companionFor(profileId)
        : null;
    final label = _showCompanion
        ? (_strategy == null ? CompanionText.open : CompanionText.close)
        : (_strategy == null
              ? CompanionText.openTips
              : CompanionText.closeTips);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: !widget.enabled
              ? null
              : () {
                  if (_strategy == null) {
                    _open();
                  } else if (widget.asSheet) {
                    Navigator.pop(context);
                  } else {
                    _revision++;
                    setState(() => _strategy = null);
                  }
                },
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              if (_showCompanion &&
                  MediaQuery.viewInsetsOf(context).bottom == 0)
                CompanionPortrait(
                  identity?.animal ?? CompanionAnimal.fox,
                  size: MediaQuery.sizeOf(context).width >= 790 ? 106 : 56,
                  animate:
                      !stepByStep(context) &&
                      (profileId == null ||
                          controller?.worldFor(profileId).quiet != true),
                  reaction: (_strategy, _question, _step, _revision),
                )
              else
                const Icon(Icons.lightbulb_outline),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),
                  if (identity != null) Text(CompanionText.identity(identity)),
                ],
              ),
            ],
          ),
        ),
        if (_strategy case final strategy?)
          LearningSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  container: true,
                  child: switch (_question) {
                    _HelpQuestion.hint => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LearningText(widget.hint, locale: widget.hintLocale),
                        if (!stepByStep(context) &&
                            widget.activity != 'decomposition')
                          LearningText.selectedHelp(
                            CompanionText.prompt(strategy),
                          ),
                        if (_ai)
                          LearningText.selectedHelp(CompanionText.localTip),
                      ],
                    ),
                    _HelpQuestion.plan => _plan(schoolGrade),
                    _HelpQuestion.check => LearningText.selectedHelp(
                      CompanionText.reviewIdea,
                    ),
                    _HelpQuestion.example =>
                      widget.example != null
                          ? LearningText.instruction(widget.example!)
                          : LearningText(
                              widget.hint,
                              locale: widget.hintLocale,
                            ),
                    _HelpQuestion.pause => LearningText.selectedHelp(
                      CompanionText.pausePlan,
                    ),
                    _HelpQuestion.privacy => LearningText.selectedHelp(
                      CompanionText.trustedPerson,
                    ),
                  },
                ),
                if (_spoken(strategy, schoolGrade) case final text?)
                  ReadAloud(
                    text,
                    compact: true,
                    autoStart: true,
                    autoKey: (widget.activity, _question, _step),
                  ),
                if (widget.tools != null) widget.tools!,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_question != _HelpQuestion.hint)
                      _option(_HelpQuestion.hint, CompanionText.hint),
                    if (!stepByStep(context)) ...[
                      _option(_HelpQuestion.plan, CompanionText.plan),
                      if (widget.example?.isNotEmpty ?? false)
                        _option(_HelpQuestion.example, CompanionText.example),
                    ],
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(Messages.text('Lesson_more')),
                      children: [
                        if (stepByStep(context)) ...[
                          _option(_HelpQuestion.plan, CompanionText.plan),
                          if (widget.example?.isNotEmpty ?? false)
                            _option(
                              _HelpQuestion.example,
                              CompanionText.example,
                            ),
                        ],
                        _option(_HelpQuestion.check, CompanionText.check),
                        _option(
                          _HelpQuestion.pause,
                          CompanionText.pauseQuestion,
                        ),
                        _option(
                          _HelpQuestion.privacy,
                          CompanionText.privacyQuestion,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
      ],
    );
  }

  String? _spoken(Strategy strategy, int grade) {
    if (_question == _HelpQuestion.example) return widget.example;
    if (Messages.help != 'de_AT') return null;
    return switch (_question) {
      _HelpQuestion.hint => [
        if (widget.hintLocale == 'de_AT') widget.hint,
        if (!stepByStep(context) && widget.activity != 'decomposition')
          CompanionText.prompt(strategy),
      ].join(' '),
      _HelpQuestion.plan =>
        (grade <= 2
            ? CompanionText.earlyPlan
            : CompanionText.reflectionPlan)[_step],
      _HelpQuestion.check => CompanionText.reviewIdea,
      _HelpQuestion.pause => CompanionText.pausePlan,
      _HelpQuestion.privacy => CompanionText.trustedPerson,
      _HelpQuestion.example => null,
    };
  }

  Widget _option(_HelpQuestion question, String label) {
    final selected = _question == question;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: selected ? colors.secondaryContainer : null,
          foregroundColor: selected ? colors.onSecondaryContainer : null,
        ),
        onPressed: widget.enabled
            ? () => setState(() => _question = question)
            : null,
        child: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (selected) const Icon(Icons.check_rounded, size: 18),
            Text(label),
          ],
        ),
      ),
    );
  }

  Widget _plan(int schoolGrade) {
    final steps = schoolGrade <= 2
        ? CompanionText.earlyPlan
        : CompanionText.reflectionPlan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LearningText.selectedHelp(steps[_step]),
        Wrap(
          spacing: 8,
          children: [
            if (_step > 0)
              TextButton(
                onPressed: () => setState(() => _step--),
                child: Text(CompanionText.back),
              ),
            if (_step < steps.length - 1)
              TextButton(
                onPressed: () => setState(() => _step++),
                child: Text(CompanionText.next),
              )
            else if (!_ready)
              TextButton(
                onPressed: () {
                  setState(() => _ready = true);
                  widget.onPlan?.call();
                },
                child: Text(CompanionText.ready),
              )
            else
              Text(CompanionText.choseStep),
          ],
        ),
      ],
    );
  }
}

/// Keep the learning surface and its scrolling position independent of help.
class LessonFrame extends StatelessWidget {
  const LessonFrame({
    required this.lesson,
    required this.guide,
    this.width = 740,
    super.key,
  });
  final Widget lesson;
  final Widget? guide;
  final double width;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = wideLesson(context, box.maxWidth);
      // Balance the guide with empty space opposite it. Keep enough room
      // for the learning material when the desktop window is narrowed.
      final rail = ((box.maxWidth - width) / 2).clamp(240.0, 310.0);
      final side = wide && guide != null ? rail : 0.0;
      final balance = (box.maxWidth - side - 560).clamp(0.0, side);
      return Align(
        alignment: wide ? Alignment.center : Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width + side + balance),
          child: Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            textDirection: wide ? TextDirection.rtl : TextDirection.ltr,
            verticalDirection: wide
                ? VerticalDirection.down
                : VerticalDirection.up,
            crossAxisAlignment: wide
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              if (wide) SizedBox(width: balance),
              Expanded(
                child: Material(
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(26),
                  color: Theme.of(context).colorScheme.surface,
                  child: lesson,
                ),
              ),

              if (guide != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: wide ? box.maxHeight : box.maxHeight * .38,
                    minWidth: side,
                    maxWidth: wide ? rail : box.maxWidth,
                  ),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: EdgeInsets.only(
                      left: 12,
                      top: wide ? 0 : 2,
                      right: wide ? 16 : 6,
                      bottom: 4,
                    ),
                    child: Material(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: guide,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
