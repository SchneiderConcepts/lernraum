import 'lesson_scene.dart';
import 'storybook.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller/workshop_controller.dart';
import '../model/language_task.dart';
import '../model/help_translations.dart';
import '../model/messages.dart';
import '../model/app_text.dart';
import '../model/learning_progress.dart';
import '../model/number_task.dart';
import '../model/number_discovery_text.dart';
import '../model/workshop_task.dart';
import 'language_material.dart';
import 'language_foundations_page.dart';
import 'language_foundations_text.dart';
import 'quantity_foundations_page.dart';
import 'lesson_audio.dart';
import 'companion_panel.dart';
import 'companion_text.dart';
import '../model/learning_world.dart';
import 'learning_encouragement.dart';
import 'learning_layout.dart';
import 'learning_session_routes.dart';
import 'learning_text.dart';
import 'number_material.dart';
import 'number_discovery_page.dart';
import 'number_house.dart';
import 'read_aloud.dart';
import 'spelling_text.dart';
import 'subitizing_page.dart';
import 'subitizing_text.dart';
import 'workshop_strings.dart';

export '../model/workshop_task.dart' show WorkshopKind;

class WorkshopPage extends StatefulWidget {
  const WorkshopPage({
    required this.grade,
    required this.kind,
    required this.tasks,
    required this.onObservation,
    this.relations = const [],
    this.routing,
    this.initialCheckpoint,
    this.onCheckpoint,
    this.onActivity,
    this.onExplored,
    this.onDiscovery,
    this.openSpelling,
    this.quietSuccess = false,
    this.instructionsOnly = false,
    this.bridgeTasks = const [],
    this.links = const [],
    this.difficultiesBeforeOffer = 2,
    super.key,
  });

  final int grade;
  final WorkshopKind kind;
  final List<Map<String, dynamic>> tasks;
  final RecordLearning onObservation;
  final RecordLearning? onActivity;
  final VoidCallback? onExplored;
  final ValueChanged<Discovery>? onDiscovery;
  final void Function(BuildContext)? openSpelling;
  final bool quietSuccess;
  final bool instructionsOnly;
  final FoundationRouting? routing;
  final Map<String, dynamic>? initialCheckpoint;
  final void Function(Map<String, dynamic>?)? onCheckpoint;
  final List<Map<String, dynamic>> relations;
  final List<Map<String, dynamic>> bridgeTasks;
  final List<Map<String, dynamic>> links;
  final int difficultiesBeforeOffer;

  @override
  State<WorkshopPage> createState() => _WorkshopPageState();
}

class _WorkshopPageState extends State<WorkshopPage> {
  late final WorkshopController _main;
  WorkshopController? _bridge;
  final _numberAnswer = TextEditingController();
  var _readable = false;
  bool _settings = false;
  bool _tileAudio = false;

  WorkshopController get _active => _bridge ?? _main;

  @override
  void initState() {
    super.initState();
    _main = _create(widget.kind, widget.tasks, widget.grade);
    _numberAnswer.text = _main.draftAnswer;
    _main.addListener(_persist);
    _numberAnswer.addListener(_persist);
  }

  void _persist() {
    _main.draftAnswer = _numberAnswer.text;
    widget.onCheckpoint?.call(_main.checkpoint);
  }

  WorkshopController _create(
    WorkshopKind kind,
    List<Map<String, dynamic>> tasks,
    int grade,
  ) {
    return WorkshopController(
      grade: grade,
      kind: kind,
      tasks: widget.instructionsOnly
          ? tasks.where((task) => task['kind'] == 'instructions').toList()
          : tasks,
      initialMode: widget.instructionsOnly
          ? WorkshopMode.guided
          : WorkshopMode.exploration,
      onObservation: widget.onObservation,
      onActivity: widget.onActivity,
      onExplored: widget.quietSuccess ? null : widget.onExplored,
      routing: widget.routing,
      checkpoint: kind == widget.kind ? widget.initialCheckpoint : null,
      relations: widget.relations,
      difficultiesBeforeOffer: widget.difficultiesBeforeOffer,
    );
  }

  @override
  void dispose() {
    _bridge?.dispose();
    _main.dispose();
    _numberAnswer.dispose();
    super.dispose();
  }

  String? _bridgeTarget() {
    if (_main.kind != WorkshopKind.number ||
        !_main.scored ||
        _main.solved ||
        widget.bridgeTasks.isEmpty ||
        _bridge != null) {
      return null;
    }
    final math = _main.numberTask;
    for (final link in widget.links) {
      final number = link['number'];
      final language = link['language'];
      if (number is Map &&
          language is Map &&
          number['taskId'] == math?.id &&
          number['range'] == _main.scope) {
        final id = language['taskId'];
        if (id is String &&
            widget.bridgeTasks.any((item) => item['id'] == id)) {
          return id;
        }
      }
    }
    return null;
  }

  void _openBridge(String id) {
    final target = widget.bridgeTasks.firstWhere((task) => task['id'] == id);
    final controller = _create(
      WorkshopKind.language,
      widget.bridgeTasks,
      target['grade'] as int,
    );
    controller.selectMode(WorkshopMode.guided);
    controller.selectTask(id);
    _main.useHelp('bridge');
    setState(() => _bridge = controller);
  }

  void _closeBridge() {
    final previous = _bridge;
    if (previous == null || previous.busy) return;
    setState(() => _bridge = null);
    previous.dispose();
    LearningPageRoute.setPaused(context, _main.paused);
  }

  void _setPaused(WorkshopController controller, bool paused) {
    controller.setPaused(paused);
    LearningPageRoute.setPaused(context, controller.paused);
  }

  Future<void> _submit(WorkshopController controller, String answer) async {
    final canCheck = controller.canCheck && controller.canEdit;
    await controller.submit(numberAnswer: answer);
    if (canCheck && controller.feedback == WorkshopFeedback.correct) {
      widget.onDiscovery?.call(Discovery.workshop);
    }
  }

  void _clearNumberInput() {
    if (_active.kind == WorkshopKind.number) _numberAnswer.clear();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _active;
    final kind = controller.kind;
    return PopScope(
      canPop: _bridge == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _closeBridge();
      },
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Scaffold(
          appBar: AppBar(
            actions: [
              if (!controller.paused) ...[
                LessonAction(
                  discoverMore,
                  _settings ? Icons.close : Icons.tune_rounded,
                  () => setState(() => _settings = !_settings),
                  active: _settings,
                  key: const ValueKey('more-workshop'),
                ),
                LessonAction(
                  WorkshopStrings.pause,
                  Icons.pause_circle_outline,
                  controller.busy
                      ? null
                      : () {
                          _setPaused(controller, true);
                          widget.onDiscovery?.call(Discovery.pause);
                        },
                ),
              ],
            ],
            title: Text(
              widget.instructionsOnly
                  ? AppText.instructions
                  : WorkshopStrings.title(kind),
            ),
            leading: _bridge == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: WorkshopStrings.bridgeReturn,
                    onPressed: _closeBridge,
                  ),
          ),
          body: LessonScene(child: _body(context, controller)),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, WorkshopController controller) {
    final task = controller.task;
    final number = controller.kind == WorkshopKind.number;
    final bridgeTarget = _bridgeTarget();
    final responses = task == null || controller.paused
        ? const <Widget>[]
        : _responseWidgets(controller);
    final taskHint = task == null || controller.paused || controller.solved
        ? null
        : _hintFor(controller);
    return LessonFrame(
      guide: task != null && taskHint != null
          ? CompanionPanel(
              key: ValueKey('companion-${controller.mode.name}-${task.id}'),
              schoolGrade: widget.grade,
              activity: task.activity,
              enabled: controller.canEdit,
              hint: taskHint.text,
              hintLocale: taskHint.locale,
              example: _hintFor(controller, example: true).text,
              onPlan: () => widget.onDiscovery?.call(Discovery.strategy),
              onHelp: () => controller.useHelp('companion'),
            )
          : null,
      lesson: ListView(
        shrinkWrap: true,
        key: ValueKey('workshop-${controller.kind.name}'),
        padding: learningPagePadding(context),
        children: [
          if (controller.paused) ...[
            Semantics(
              header: true,
              child: Text(
                WorkshopStrings.pauseTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Text(WorkshopStrings.pauseBody),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _setPaused(controller, false),
              child: Text(WorkshopStrings.resume),
            ),
            if (_bridge != null)
              TextButton(
                onPressed: _closeBridge,
                child: Text(WorkshopStrings.bridgeReturn),
              ),
          ] else ...[
            if (_bridge != null) ...[
              Text(WorkshopStrings.bridgeIntro),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: controller.busy ? null : _closeBridge,
                  child: Text(WorkshopStrings.bridgeReturn),
                ),
              ),
            ],
            if (_settings) ...[
              LearningFields(
                children: [
                  _selector<WorkshopMode>(
                    key: ValueKey('mode-${controller.mode.name}'),
                    label: WorkshopStrings.mode,
                    current: controller.mode,
                    values: WorkshopMode.values,
                    title: WorkshopStrings.modeLabel,
                    onChanged: controller.busy
                        ? null
                        : (next) {
                            _clearNumberInput();
                            controller.selectMode(next);
                          },
                  ),
                  if (task != null && (!number || controller.scored)) ...[
                    _selector<String>(
                      key: ValueKey('task-${task.id}'),
                      label: WorkshopStrings.task,
                      current: task.id,
                      values: controller.tasks.map((item) => item.id),
                      title: (id) => switch (controller.tasks.firstWhere(
                        (item) => item.id == id,
                      )) {
                        NumberTask task => _taskLabel(controller, task),
                        LanguageTask task => task.title,
                        _ => id,
                      },
                      onChanged: controller.busy
                          ? null
                          : (next) {
                              _clearNumberInput();
                              controller.selectTask(next);
                            },
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              if (!controller.scored || !number) ...[
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: controller.busy
                          ? null
                          : () => Navigator.of(context).push(
                              LearningPageRoute.child<void>(
                                context,
                                (_) => number
                                    ? QuantityFoundationsPage(
                                        grade: widget.grade,
                                      )
                                    : LanguageFoundationsPage(
                                        grade: widget.grade,
                                      ),
                              ),
                            ),
                      icon: Icon(
                        number
                            ? Icons.scatter_plot_outlined
                            : Icons.record_voice_over_outlined,
                      ),
                      label: Text(
                        number
                            ? QuantityFoundationsText.open
                            : LanguageFoundationsText.open,
                      ),
                    ),
                    if (!number &&
                        _bridge == null &&
                        widget.openSpelling != null)
                      OutlinedButton.icon(
                        onPressed: controller.busy
                            ? null
                            : () => widget.openSpelling!(context),
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(SpellingText.open),
                      ),
                    if (number) ...[
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          LearningPageRoute.child<void>(
                            context,
                            (_) => NumberDiscoveryPage(grade: widget.grade),
                          ),
                        ),
                        icon: const Icon(Icons.grid_on_outlined),
                        label: Text(NumberDiscoveryText.text('open')),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          LearningPageRoute.child<void>(
                            context,
                            (_) => SubitizingPage(
                              schoolGrade: widget.grade,
                              quietSuccess: widget.quietSuccess,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.grain_rounded),
                        label: Text(SubitizingText.open),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
              ],
              if (controller.scopes.isNotEmpty)
                _selector<int>(
                  key: ValueKey('scope-${controller.scope}'),
                  label: number
                      ? WorkshopStrings.numberRange
                      : WorkshopStrings.grade,
                  current: controller.scope,
                  values: controller.scopes,
                  title: number
                      ? WorkshopStrings.numberScope
                      : WorkshopStrings.gradeScope,
                  onChanged: controller.busy
                      ? null
                      : (next) {
                          _clearNumberInput();
                          controller.selectScope(next);
                        },
                ),
              Text(
                WorkshopStrings.modeDescription(
                  controller.mode,
                  controller.kind,
                ),
              ),
              const SizedBox(height: 8),
              if (number && task != null) ...[
                if (controller.numberRepresentations.length > 1)
                  _selector<NumberRepresentation>(
                    key: ValueKey(
                      'representation-${controller.representation.name}',
                    ),
                    label: WorkshopStrings.representation,
                    current: controller.representation,
                    values: controller.numberRepresentations,
                    title: WorkshopStrings.representationLabel,
                    onChanged: controller.busy
                        ? null
                        : controller.setRepresentation,
                  ),
                if (controller.canEditNumber &&
                    (!controller.scored ||
                        !controller.numberTask!.usesManualGrouping))
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(WorkshopStrings.automatic),
                    value: controller.automatic,
                    onChanged: controller.setAutomatic,
                  ),
              ],
              if (!number)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(Messages.text('Lesson_tiles')),
                  value: _tileAudio,
                  onChanged: (value) => setState(() => _tileAudio = value),
                ),
              if (!number)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(WorkshopStrings.readable),
                  value: _readable,
                  onChanged: (value) =>
                      setState(() => _readable = value ?? false),
                ),
              const Divider(height: 24),
            ],
            if (task == null)
              Text(WorkshopStrings.empty)
            else if (number)
              ..._numberWidgets(context, controller)
            else ...[
              LanguageMaterial(
                controller: controller,
                readable: _readable,
                tileAudio: _tileAudio,
              ),
            ],
            if (responses.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...responses,
            ],
            if (bridgeTarget != null) ...[
              Text(WorkshopStrings.bridgePrompt),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton(
                  onPressed: controller.busy
                      ? null
                      : () => _openBridge(bridgeTarget),
                  child: Text(WorkshopStrings.bridgeOpen),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  String _taskLabel(WorkshopController controller, NumberTask task) {
    final label = WorkshopStrings.numberTaskLabel(task);
    final similar = controller.tasks
        .where((e) => e.activity == task.activity)
        .toList();
    final index = similar.indexOf(task);
    return index <= 0 ? label : '$label · ${index + 1}';
  }

  List<Widget> _numberWidgets(
    BuildContext context,
    WorkshopController controller,
  ) {
    final task = controller.numberTask!;
    return [
      if (controller.scored)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Semantics(
            header: true,
            child: LearningText.instruction(
              WorkshopStrings.numberPrompt(task),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      if (controller.scored && task.operation == NumberActivity.decomposition)
        NumberHouse(
          key: const ValueKey('number-house'),
          task: task,
          solved: controller.solved,
        ),
      if (controller.numberRepresentations.isNotEmpty)
        NumberMaterial(controller: controller),
      if (controller.scored && !task.editsBoard && !controller.solved)
        TextField(
          key: const ValueKey('number-answer'),
          controller: _numberAnswer,
          decoration: InputDecoration(labelText: WorkshopStrings.answer),
          keyboardType: TextInputType.number,
          maxLength: task.range.toString().length,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          enabled: !controller.busy,
          onSubmitted: (answer) => _submit(controller, answer),
        ),
      if (controller.scored)
        ReadAloud(
          WorkshopStrings.numberPrompt(task),
          lesson: true,
          autoStart: controller.feedback == null,
          autoKey: controller.attempt,
          key: ValueKey('number-speech-${task.id}'),
        ),
    ];
  }

  LocalizedHelp _hintFor(
    WorkshopController controller, {
    bool example = false,
  }) {
    final number = controller.numberTask;
    if (number != null) {
      final original = WorkshopStrings.numberHelp(
        number.operation,
        part: number.part,
        example: example,
        dotsPerRow: number.range >= 100 ? 10 : 5,
      );
      return example
          ? (text: original, locale: 'de_AT')
          : HelpTranslations.resolve(
              'number.${number.id}',
              original,
              fallbackKey: 'number.${number.operation.name}',
              originalLocale: Messages.help,
            );
    }
    final language = controller.languageTask!;
    return example
        ? (text: language.example, locale: 'de_AT')
        : HelpTranslations.resolve('language.${language.id}', language.hint);
  }

  List<Widget> _responseWidgets(WorkshopController controller) {
    final language = controller.languageTask;
    final stage = controller.hintStage;

    final feedback = controller.feedback;
    return [
      if (!controller.solved && (controller.scored || language != null)) ...[
        if (_settings || stage > 0 || feedback != null)
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              TextButton(
                onPressed: controller.busy
                    ? null
                    : () => controller.guidance(stage == 0 ? 1 : 0),
                child: LearningText.selectedHelp(
                  stage == 0
                      ? WorkshopStrings.showHint
                      : WorkshopStrings.hideHint,
                ),
              ),
              if (stage == 1)
                TextButton(
                  onPressed: controller.busy
                      ? null
                      : () => controller.guidance(2),
                  child: LearningText.selectedHelp(WorkshopStrings.showExample),
                ),
            ],
          ),
        if (stage > 0)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: LearningText.help(
                _hintFor(controller, example: stage == 2),
              ),
            ),
          ),
        if (controller.canCheck)
          Align(
            alignment: wideLesson(context)
                ? Alignment.center
                : AlignmentDirectional.centerStart,
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(156, 54)),
              onPressed: controller.busy
                  ? null
                  : () => _submit(controller, _numberAnswer.text),
              child: Text(WorkshopStrings.check),
            ),
          ),
      ],
      if (feedback == WorkshopFeedback.correct)
        LearningEncouragement(
          CompanionText.success(controller.task!.activity),
          quiet: widget.quietSuccess,
          schoolGrade: widget.grade,
        )
      else if (feedback != null)
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(WorkshopStrings.feedback(feedback)),
          ),
        ),
      if (feedback != null && feedback != WorkshopFeedback.notSaved)
        ReadAloud(
          LessonAudio.feedback(
            feedback == WorkshopFeedback.correct,
            feedback == WorkshopFeedback.incomplete,
          ),
          autoStart: true,
          compact: true,
          autoKey: controller.attempt,
        ),
      if (controller.foundationOffer != null) ...[
        Text(WorkshopStrings.foundationPrompt),
        OutlinedButton(
          onPressed: controller.busy
              ? null
              : () {
                  _clearNumberInput();
                  controller.openFoundation();
                },
          child: Text(WorkshopStrings.optionalFoundation),
        ),
      ],
      if (controller.returning)
        TextButton(
          onPressed: controller.busy
              ? null
              : () {
                  _clearNumberInput();
                  controller.revisitTask();
                },
          child: Text(WorkshopStrings.returnToTask),
        ),
      if (controller.canRedo)
        TextButton(
          onPressed: controller.busy ? null : controller.redo,
          child: Text(WorkshopStrings.redo),
        ),
      if (!controller.solved &&
          controller.scored &&
          controller.tasks.length > 1 &&
          (_settings || feedback != null))
        TextButton(
          onPressed: controller.busy
              ? null
              : () {
                  _clearNumberInput();
                  controller.skip();
                },
          child: Text(WorkshopStrings.skip),
        ),
      if (controller.solved)
        TextButton(
          onPressed: () {
            _clearNumberInput();
            controller.retry();
          },
          child: Text(WorkshopStrings.retry),
        ),
    ];
  }
}

Widget _selector<T>({
  required Key key,
  required String label,
  required T current,
  required Iterable<T> values,
  required String Function(T) title,
  required ValueChanged<T>? onChanged,
}) => StoryChoice<T>(
  key: key,
  label: label,
  current: current,
  values: values,
  title: title,
  onChanged: onChanged,
  showLabel: T == int || T == NumberRepresentation,
  icon: T == WorkshopMode ? Icons.touch_app_outlined : Icons.swap_horiz_rounded,
);
