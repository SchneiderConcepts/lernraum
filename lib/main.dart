import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path_provider/path_provider.dart';

import 'controller/curriculum_controller.dart';
import 'controller/learning_session_controller.dart';
import 'model/curriculum.dart';
import 'model/learning_path.dart';
import 'view/path_text.dart';
import 'view/curriculum_page.dart';
import 'view/curriculum_text.dart';
import 'view/curriculum_visual.dart';
import 'controller/app_controller.dart';
import 'infrastructure/checkpoints.dart';
import 'infrastructure/help_assets.dart';
import 'infrastructure/companion_api.dart';
import 'view/companion_panel.dart';
import 'view/read_aloud.dart';
import 'view/companion_settings.dart';
import 'model/learning_progress.dart';
import 'model/learning_observation.dart';
import 'model/practice_catalog.dart';
import 'model/learning_world.dart';
import 'view/rounds.dart';
import 'model/number_task.dart';
import 'view/workshop_strings.dart';
import 'controller/guardian_controller.dart';
import 'infrastructure/profile_store.dart';
import 'infrastructure/report_vault.dart';
import 'model/app_text.dart';
import 'model/learner_profile.dart';
import 'model/profile_preferences.dart';
import 'model/messages.dart';
import 'view/display_typography.dart';
import 'view/guardian_page.dart';
import 'view/progress_report.dart';
import 'view/home_page.dart';
import 'view/learning_session_routes.dart';
import 'view/learning_palette.dart';
import 'view/reduced_motion.dart';
import 'view/spelling_notebook_page.dart';
import 'view/text_display_page.dart';
import 'view/workshops.dart';
import 'view/world_text.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final directory = await getApplicationSupportDirectory();
    final store = ProfileStore(directory);
    final vault = ReportVault(
      Directory.fromUri(directory.uri.resolve('report/')),
    );
    final data = jsonDecode(
      await rootBundle.loadString('assets/workshops.json'),
    ) as Map<String, dynamic>;
    final profiles = await store.read();
    final rounds = jsonDecode(
      await rootBundle.loadString('assets/rounds.json'),
    ) as Map<String, dynamic>;
    final curriculum = {
      for (final subject in CurriculumSubject.values)
        subject: CurriculumCatalog.fromList(
          subject,
          jsonDecode(
            await rootBundle.loadString(
              'assets/curriculum/${subject.name}.json',
            ),
          ) as List,
          practice: jsonDecode(
            await rootBundle.loadString('assets/practice/${subject.name}.json'),
          ) as Map<String, dynamic>,
        ),
    };
    final paths = <String, LearningPath>{
      for (final entry in curriculum.entries)
        ...LearningPath.load(
          entry.value,
          jsonDecode(
            await rootBundle.loadString('assets/paths/${entry.key.name}.json'),
          ) as Map<String, dynamic>,
        ),
    };
    final links = PathLinks.fromMap(
      paths,
      jsonDecode(await rootBundle.loadString('assets/paths/links.json'))
          as Map<String, dynamic>,
      bridges: jsonDecode(
        await rootBundle.loadString('assets/paths/bridges.json'),
      ) as Map<String, dynamic>,
    );
    final drafts = Checkpoints(directory);
    await drafts.load();
    final settings = Checkpoints(
      Directory.fromUri(directory.uri.resolve('settings/')),
    );
    await settings.load();
    await loadOfflineHelp();
    runApp(
      LernraumApp(
        settings: settings,
        api: CompanionApi(settings),
        controller: AppController(
          store,
          vault.childWriter,
          profiles,
          checkpoints: drafts,
          companionSettings: settings,
          enrolled: await vault.isEnrolled(),
          rules: ProgressRules.fromMap(data['rules'] as Map),
        ),
        rounds: rounds,
        curriculum: curriculum,
        paths: paths,
        links: links,
        guardian: () => GuardianController(vault),
        workshopData: data,
      ),
    );
  } on Exception {
    runApp(
      MaterialApp(
        title: AppText.name,
        home: Scaffold(body: Center(child: Text(AppText.loadError))),
      ),
    );
  } on TypeError {
    runApp(
      MaterialApp(
        title: AppText.name,
        home: Scaffold(body: Center(child: Text(AppText.loadError))),
      ),
    );
  }
}

class LernraumApp extends StatefulWidget {
  const LernraumApp({
    required this.controller,
    required this.guardian,
    required this.workshopData,
    required this.rounds,
    this.settings,
    this.api,
    this.curriculum = const {},
    this.paths = const {},
    this.links = PathLinks.empty,
    super.key,
  });

  final Map<String, dynamic> rounds;
  final Map<CurriculumSubject, CurriculumCatalog> curriculum;
  final Map<String, LearningPath> paths;
  final PathLinks links;
  final AppController controller;
  final GuardianController Function() guardian;
  final Map<String, dynamic> workshopData;
  final Checkpoints? settings;
  final CompanionApi? api;

  @override
  State<LernraumApp> createState() => _LernraumAppState();
}

class _LernraumAppState extends State<LernraumApp> with WidgetsBindingObserver {
  Map<String, dynamic> get rounds => widget.rounds;
  AppController get controller => widget.controller;
  Map<String, dynamic> get workshopData => widget.workshopData;
  late final _learningSessions = LearningSessionController(
    preferences: (id) => controller.preferencesFor(id),
    onCompleted: (profileId, unit) =>
        controller.creditLearningUnit(profileId, unit),
  );
  late final _learningObserver = LearningSessionObserver(_learningSessions);

  @override
  void initState() {
    super.initState();
    controller.usePreferenceStore(widget.settings);
    controller.addListener(_updateLearningProfiles);
    _updateLearningProfiles();
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    final lifecycle = binding.lifecycleState;
    if (lifecycle != null) didChangeAppLifecycleState(lifecycle);
  }

  @override
  void didUpdateWidget(LernraumApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != controller ||
        oldWidget.settings != widget.settings) {
      controller.usePreferenceStore(widget.settings);
    }
    if (oldWidget.controller != controller) {
      oldWidget.controller.removeListener(_updateLearningProfiles);
      controller.addListener(_updateLearningProfiles);
      _updateLearningProfiles();
    }
  }

  void _updateLearningProfiles() => _learningSessions.updateProfiles(
    controller.selected?.id,
    controller.profiles,
  );

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _learningSessions.setForeground(state == AppLifecycleState.resumed);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.removeListener(_updateLearningProfiles);
    _learningSessions.dispose();
    super.dispose();
  }

  static Locale _locale(PreferenceLanguage language) => switch (language) {
    PreferenceLanguage.austrianGerman => const Locale('de', 'AT'),
    PreferenceLanguage.turkish => const Locale('tr', 'TR'),
  };

  void _setTheme(ThemeMode mode) {
    final profileId = controller.selected?.id;
    final preferences = controller.preferencesFor(profileId);
    _savePreferences(
      profileId,
      preferences.copyWith(theme: PreferenceTheme.values.byName(mode.name)),
    );
  }

  Future<void> _savePreferences(
    String? profileId,
    ProfilePreferences preferences,
  ) async {
    try {
      await controller.savePreferences(profileId, preferences);
    } catch (_) {
      if (mounted) {
        _messenger.currentState?.showSnackBar(
          SnackBar(content: Text(AppText.displaySaveError)),
        );
      }
    }
  }

  void _openPreferences(BuildContext context) {
    final profileId = controller.selected?.id;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ListenableBuilder(
          listenable: controller,
          builder: (context, _) => TextDisplayPage(
            profileScope: profileId != null,
            preferences: controller.preferencesFor(profileId),
            onChanged: (value) => _savePreferences(profileId, value),
          ),
        ),
      ),
    );
  }

  final _messenger = GlobalKey<ScaffoldMessengerState>();
  ThemeData _theme(
    Brightness brightness,
    PreferencePalette palette, {
    bool highContrast = false,
  }) {
    final colors =
        ColorScheme.fromSeed(
          seedColor: palette.seed,
          brightness: brightness,
          contrastLevel: highContrast ? 1 : 0,
        ).copyWith(
          surface: brightness == Brightness.light && !highContrast
              ? const Color(0xfffff8e9)
              : null,
          surfaceContainerLow: brightness == Brightness.light && !highContrast
              ? const Color(0xfffffdf6)
              : null,
          onSurface: brightness == Brightness.light && !highContrast
              ? const Color(0xff243c31)
              : null,
        );
    final type = ThemeData(colorScheme: colors).textTheme;
    ButtonStyle focusStyle({bool filled = false}) => ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      textStyle: WidgetStatePropertyAll(
        type.labelLarge!.copyWith(fontWeight: FontWeight.w700, fontSize: 16),
      ),
      side: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? BorderSide(
                width: 3,
                color: filled ? colors.onPrimary : colors.onSurface,
              )
            : null,
      ),
    );
    return ThemeData(
      colorScheme: colors,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        scrolledUnderElevation: 0,
        titleTextStyle: type.titleLarge!.copyWith(
          color: colors.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 2,
        shadowColor: colors.shadow.withValues(alpha: .28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(backgroundColor: colors.surface),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      iconButtonTheme: IconButtonThemeData(style: focusStyle()),
      visualDensity: VisualDensity.standard,
      filledButtonTheme: FilledButtonThemeData(style: focusStyle(filled: true)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: focusStyle()),
      textButtonTheme: TextButtonThemeData(style: focusStyle()),
    );
  }

  Widget _buildApp(
    BuildContext context,
    Widget? child,
    ProfilePreferences preferences,
  ) {
    final base = Theme.of(context);
    final theme = preferences.highContrast
        ? _theme(base.brightness, preferences.palette, highContrast: true)
        : base;
    final media = MediaQuery.of(context);
    final reduceMotion =
        preferences.focusSteps ||
        preferences.reduceMotion ||
        media.reduceMotion ||
        media.disableAnimations;
    return DisplayTypography(
      preferences: preferences.text,
      child: Theme(
        data: theme.copyWith(
          pageTransitionsTheme: reduceMotion
              ? PageTransitionsTheme(
                  builders: {
                    for (final platform in TargetPlatform.values)
                      platform: const NoMotionPageTransitions(),
                  },
                )
              : null,
          expansionTileTheme: reduceMotion
              ? theme.expansionTileTheme.copyWith(
                  expansionAnimationStyle: AnimationStyle.noAnimation,
                )
              : null,
          textTheme: DisplayTypography.adjustTheme(
            theme.textTheme,
            preferences.text,
          ),
          primaryTextTheme: DisplayTypography.adjustTheme(
            theme.primaryTextTheme,
            preferences.text,
          ),
        ),
        child: MediaQuery(
          data: media.copyWith(
            textScaler: DisplayTypography.scale(
              media.textScaler,
              preferences.text,
            ),
            disableAnimations: reduceMotion,
            reduceMotion: reduceMotion,
            highContrast: media.highContrast || preferences.highContrast,
          ),
          child: SpeechScope(
            preferences: preferences,
            grade: controller.selected?.grade,
            child: CompanionScope(
              api: widget.api,
              controller: controller,
              child: LearningSessionScope(
                controller: _learningSessions,
                child: child!,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _tasks(String subject) =>
      (workshopData[subject] as List).cast<Map<String, dynamic>>();

  Map<String, String> _competencyLabels([
    MessageChannel channel = MessageChannel.guardian,
  ]) {
    final graph = workshopData['graph'] as Map<String, dynamic>;
    return ReportText.competencyLabels({
      for (final catalog in widget.curriculum.values)
        for (final goal in catalog.goals) goal.competency: goal.title,
      ...(rounds['labels'] as Map).cast<String, String>(),
      for (final node
          in (graph['competencies'] as List).cast<Map<String, dynamic>>())
        if (node['label'] case final String label) node['id'] as String: label,
    }, channel: channel);
  }

  Future<void> _rememberDiscovery(String profileId, Discovery discovery) async {
    if (discovery == Discovery.strategy) _learningSessions.plan(profileId);
    try {
      await controller.rememberDiscovery(profileId, discovery);
    } on Exception {
      final messenger = _messenger.currentState;
      messenger?.showSnackBar(SnackBar(content: Text(WorldText.saveError)));
    }
  }

  List<Map<String, dynamic>> _roundTasks(RoundKind kind) =>
      (rounds[kind.name] as List).cast<Map<String, dynamic>>();

  Future<void> _recordLearning(
    String profileId,
    LearningObservation event, {
    Iterable<String> practiceVariants = const [],
  }) {
    _learningSessions.observe(profileId, event);
    return controller.saveObservation(
      profileId,
      event,
      practiceVariants: practiceVariants,
      onDiscovery: (item) => _rememberDiscovery(profileId, item),
    );
  }

  Iterable<Map<String, dynamic>> _roundPractice(RoundKind kind) sync* {
    yield* _roundTasks(kind);
    if ((kind == RoundKind.math ? rounds['mathPractice'] : null)
        case final List practice) {
      yield* practice.cast<Map<String, dynamic>>();
    }
  }

  late final _crossingTasks = _roundPractice(RoundKind.math)
      .where(PracticeCatalog.crossesTen)
      .map((task) => task['id'] as String)
      .toSet();

  Iterable<String> _practiceVariants(LearningObservation event) sync* {
    if (event.competency != PracticeCatalog.subtraction) return;
    if (_crossingTasks.contains(event.taskId)) yield PracticeCatalog.crossing;
    if (event.representation == 'story') yield PracticeCatalog.stories;
  }

  Map<String, String> _roundTopics(
    RoundKind kind,
    int grade, {
    MessageChannel channel = MessageChannel.ui,
  }) {
    final catalog = _roundPractice(kind)
        .where((task) => task['grade'] == grade);
    final labels = _competencyLabels(channel);
    return {
      if (kind == RoundKind.math) ...{
        if (catalog.any(PracticeCatalog.crossesTen))
          PracticeCatalog.crossing: Messages.text(
            'ReportText_crossing',
            channel: channel,
          ),
        if (catalog.any(
          (task) =>
              task['competency'] == PracticeCatalog.subtraction &&
              task['contexts'] is Map,
        ))
          PracticeCatalog.stories: Messages.text(
            'ReportText_stories',
            channel: channel,
          ),
      },
      for (final task in catalog)
        if (labels[task['competency']] case final String label)
          task['competency'] as String: label,
    };
  }

  Map<String, String> _guardianTopics(LearnerProfile profile) => {
    for (final kind in RoundKind.values)
      ..._roundTopics(kind, profile.grade, channel: MessageChannel.guardian),
    for (final path in widget.paths.values)
      if (path.goal.grade == profile.grade)
        path.goal.competency: path.goal.title,
    for (final entry in _competencyLabels().entries)
      if (!entry.key.startsWith('round.') &&
          !entry.key.startsWith('curriculum:') &&
          _practiceChoice(profile, entry.key) != null)
        entry.key: entry.value,
  };

  PracticeChoice? _practiceChoice(LearnerProfile profile, String competency) {
    for (final kind in RoundKind.values) {
      final match = PracticeCatalog.round(
        kind,
        _roundPractice(kind),
        profile.grade,
        competency,
        nearby: true,
      );
      if (match != null) return match;
    }
    for (final kind in WorkshopKind.values) {
      final match = PracticeCatalog.workshop(
        kind,
        _tasks(kind == WorkshopKind.number ? 'number' : 'language'),
        profile.grade,
        competency,
      );
      if (match != null) return match;
    }
    return null;
  }

  void _openPractice(
    BuildContext context,
    LearnerProfile profile,
    PracticeChoice choice,
  ) {
    if (choice.round case final kind?) {
      _openRound(context, kind, profile, practice: choice);
    } else if (choice.workshop case final kind?) {
      _openWorkshop(context, kind, profile, foundation: choice.taskIds.single);
    }
  }

  void _openRound(
    BuildContext context,
    RoundKind kind,
    LearnerProfile profile, {
    PracticeChoice? practice,
  }) {
    final key = kind.name;
    final topics = _roundTopics(kind, profile.grade);
    final suggested = practice == null
        ? controller.suggestPractice(profile.id, topics.keys)
        : null;
    final suggestion = suggested == null
        ? null
        : PracticeCatalog.round(
            kind,
            _roundPractice(kind),
            profile.grade,
            suggested.competency,
            preferredTask: suggested.preferredTask,
          );
    final practiceIds = practice?.taskIds;
    final tasks = _roundTasks(kind);
    final focused = practiceIds == null
        ? null
        : {for (final task in _roundPractice(kind)) task['id'] as String: task};
    Navigator.of(context).push(
      LearningPageRoute<void>(
        profile: profile,
        builder: (_) => RoundPage(
          grade: practice?.grade ?? profile.grade,
          schoolGrade: profile.grade,
          kind: kind,
          interestId:
              controller.worldFor(profile.id).interest ?? practice?.interest,
          quietSuccess: controller.worldFor(profile.id).quiet,
          onDiscovery: (discovery) => _rememberDiscovery(profile.id, discovery),
          practiceSuggestion: topics[suggested?.competency],
          storyPractice: practice?.interest != null,
          practiceTopics: practice == null
              ? (grade) => _roundTopics(kind, grade)
              : null,
          openPracticeTopic: practice == null
              ? (grade, topic) {
                  final choice = PracticeCatalog.round(
                    kind,
                    _roundPractice(kind),
                    grade,
                    topic,
                  );
                  if (choice != null) _openPractice(context, profile, choice);
                }
              : null,
          linkedGoal: widget.links.fromRound,
          openGoal: (target) => _openFocusedGoal(
            context,
            profile,
            target.source.goal,
            index: target.index,
          ),
          onPracticeSuggested: suggestion == null
              ? null
              : () => _openPractice(context, profile, suggestion),
          openFoundation: (grade, competency) => _openWorkshop(
            context,
            kind == RoundKind.math
                ? WorkshopKind.number
                : WorkshopKind.language,
            profile,
            foundation:
                (rounds['foundations'][competency] as List)[grade - 1]
                    as String,
          ),
          tasks: practiceIds == null
              ? tasks
              : [for (final id in practiceIds) focused![id]!],
          roundSize: rounds['${key}RoundSize'] as int,
          onLeave: practice == null
              ? (data) => controller.rememberRound(profile, key, data)
              : null,
          initialCheckpoint: practice == null
              ? controller.roundDraft(profile, key)
              : null,
          onCheckpoint: practice == null
              ? (data) => controller.saveDraft(
                  profile.id,
                  profile.draftArea(key),
                  data,
                )
              : null,
          onObservation: (event) => _recordLearning(
            profile.id,
            event,
            practiceVariants: _practiceVariants(event),
          ),
        ),
      ),
    );
  }

  void _openWorkshop(
    BuildContext context,
    WorkshopKind kind,
    LearnerProfile profile, {
    String? foundation,
    bool instructionsOnly = false,
  }) {
    final checkpointArea = instructionsOnly ? 'instructions' : kind.name;

    Navigator.of(context).push(
      LearningPageRoute<void>(
        profile: profile,
        builder: (context) => WorkshopPage(
          grade: profile.grade,
          kind: kind,
          instructionsOnly: instructionsOnly,
          onLeave: foundation != null
              ? null
              : (finished) {
                  if (!finished ||
                      controller.lastLesson(profile) == checkpointArea) {
                    controller.rememberLesson(
                      profile,
                      finished ? null : checkpointArea,
                    );
                  }
                },
          onExplored: () => controller.exploreForDino(profile.id),
          openSpelling:
              kind == WorkshopKind.language &&
                  !instructionsOnly &&
                  controller.canUseSpellingNotebook
              ? (context) => _openSpellingNotebook(context, profile)
              : null,
          quietSuccess: controller.worldFor(profile.id).quiet,
          onDiscovery: (discovery) => _rememberDiscovery(profile.id, discovery),
          routing: controller.routing(profile.id),
          initialCheckpoint: foundation != null
              ? {'version': 1, 'task': foundation, 'mode': 'guided'}
              : controller.checkpoints?.read(
                  profile.id,
                  profile.draftArea(checkpointArea),
                ),
          onCheckpoint: foundation != null
              ? null
              : (data) => controller.saveDraft(
                  profile.id,
                  profile.draftArea(checkpointArea),
                  data,
                ),
          onActivity: (event) => _recordLearning(profile.id, event),
          tasks: _tasks(kind == WorkshopKind.number ? 'number' : 'language'),
          bridgeTasks: kind == WorkshopKind.number
              ? _tasks('language')
              : const [],
          relations: ((workshopData['graph'] as Map)['relations'] as List)
              .cast<Map<String, dynamic>>(),
          links: (workshopData['workshopLinks'] as List)
              .cast<Map<String, dynamic>>(),
          difficultiesBeforeOffer:
              (workshopData['rules'] as Map)['difficultiesBeforeOffer'] as int,
          onObservation: (event) => _recordLearning(profile.id, event),
        ),
      ),
    );
  }

  void _openSpellingNotebook(BuildContext context, LearnerProfile profile) {
    Navigator.of(context).push(
      LearningPageRoute<void>(
        profile: profile,
        builder: (_) => SpellingNotebookPage(
          controller: controller,
          profileId: profile.id,
          grade: profile.grade,
        ),
      ),
    );
  }

  Future<void> _openFocusedGoal(
    BuildContext context,
    LearnerProfile profile,
    CurriculumGoal goal, {
    int index = 0,
  }) {
    final subject = CurriculumSubject.values.firstWhere(
      (s) => goal.id.startsWith(s.prefix),
    );
    return _openCurriculum(
      context,
      profile,
      subject.name,
      focused: goal,
      index: index,
    );
  }

  LearningPath? _pathFor(String competency) => widget.paths.values
      .where((path) => path.goal.competency == competency)
      .firstOrNull;

  Future<void> _openCurriculum(
    BuildContext context,
    LearnerProfile profile,
    String subject, {
    CurriculumGoal? focused,
    int index = 0,
  }) async {
    final catalog = widget.curriculum[CurriculumSubject.values.byName(subject)];
    if (catalog == null) return;
    final area = 'curriculum-$subject';
    await Navigator.of(context).push(
      LearningPageRoute<void>(
        profile: profile,
        builder: (_) => CurriculumPage(
          buildVisual: CurriculumVisual.new,
          focused: focused != null,
          openSuggestion: (choice) => _openFocusedGoal(
            context,
            profile,
            choice.goal,
            index: choice.taskIndex,
          ),
          schoolGrade: profile.grade,
          quietSuccess: controller.worldFor(profile.id).quiet,
          controller: CurriculumController(
            catalog,
            profile.grade,
            onObservation: (event) => _recordLearning(profile.id, event),
            paths: widget.paths,
            links: widget.links,
            startGoal: focused,
            startIndex: index,
            routing: controller.routing(profile.id),
            difficultiesBeforeOffer:
                ((workshopData['rules'] as Map?)?['difficultiesBeforeOffer']
                    as int?) ??
                2,
            suggest: (available) =>
                controller.suggestPractice(profile.id, available),
            checkpoint: focused == null
                ? controller.checkpoints?.read(
                    profile.id,
                    profile.draftArea(area),
                  )
                : null,
            onCheckpoint: focused == null
                ? (data) => controller.saveDraft(
                    profile.id,
                    profile.draftArea(area),
                    data,
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Map<String, String> _taskLabels() => {
    for (final path in widget.paths.values)
      for (final app in path.applications.toSet())
        app.id:
            '${path.goal.title} · ${PathText.reportLabel} · ${app.transfer.prompt}',
    for (final catalog in widget.curriculum.values)
      for (final goal in catalog.goals)
        for (var index = 0; index < goal.tasks.length; index++)
          goal.taskId(index): CurriculumText.taskLabel(goal, index),
    for (final task in _tasks('language'))
      task['id'] as String: task['title'] as String,
    for (final task in _tasks('number').map(NumberTask.fromMap))
      task.id: '${WorkshopStrings.numberTaskLabel(task)} · ${task.value}',
    for (final task in _roundPractice(RoundKind.math))
      task['id'] as String:
          task['question'] as String? ??
          "${task['a']} ${task['op']} ${task['b']}",
    for (final task in rounds['reading'] as List)
      task['id'] as String: task['title'] as String,
  };

  void _openGuardian(BuildContext context) {
    final accessController = widget.guardian();
    final preferences = controller.preferencesFor(controller.selected?.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Localizations.override(
          context: context,
          locale: _locale(preferences.guardian),
          child: GuardianPage(
            controller: accessController,
            settings: widget.api == null
                ? null
                : CompanionSettings(api: widget.api!),
            profiles: controller.profiles,
            initialProfile: controller.selected,
            competencies: _competencyLabels(),
            labels: _taskLabels(),
            create: controller.createProfile,
            personalization: controller.personalizationFor,
            restorePersonalization: controller.restorePersonalization,
            changeGrade: (id, grade) async {
              await accessController.changeGrade(
                id,
                grade,
                controller.changeGrade,
              );
              return controller.profiles;
            },
            deleteProfile: (id) async {
              await accessController.deleteProfile(
                id,
                controller.removeProfile,
              );
              return controller.profiles;
            },
            rules: controller.rules,
            onEnrolled: controller.enrolledNow,
            onHistory: (id, events) =>
                controller.seedRouting(id, events, variants: _practiceVariants),
            crossingTasks: _crossingTasks,
            curriculumSubjects: widget.curriculum.keys
                .map((item) => item.name)
                .toList(),
            onCurriculum: (profile, subject) {
              controller.select(profile);
              _openCurriculum(context, profile, subject);
            },
            practiceTopics: _guardianTopics,
            canPractice: (profile, competency) =>
                _pathFor(competency) != null ||
                _practiceChoice(profile, competency) != null,
            onPractice: (profile, competency) {
              if (_pathFor(competency) case final path?) {
                controller.select(profile);
                _openFocusedGoal(context, profile, path.goal);
                return;
              }
              final choice = _practiceChoice(profile, competency);
              if (choice != null) {
                controller.select(profile);
                _openPractice(context, profile, choice);
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final preferences = controller.preferencesFor(controller.selected?.id);
      Messages.configure(
        ui: preferences.ui.tag,
        guardian: preferences.guardian.tag,
        help: preferences.help.tag,
      );
      return _materialApp(context, preferences);
    },
  );

  Widget _materialApp(BuildContext context, ProfilePreferences preferences) =>
      MaterialApp(
        title: AppText.name,
        debugShowCheckedModeBanner: false,
        locale: _locale(preferences.ui),
        supportedLocales: [
          for (final language in PreferenceLanguage.values) _locale(language),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: _theme(Brightness.light, preferences.palette),
        darkTheme: _theme(Brightness.dark, preferences.palette),
        highContrastTheme: _theme(
          Brightness.light,
          preferences.palette,
          highContrast: true,
        ),
        highContrastDarkTheme: _theme(
          Brightness.dark,
          preferences.palette,
          highContrast: true,
        ),
        themeAnimationStyle:
            (preferences.reduceMotion ||
                MediaQuery.maybeReduceMotionOf(context) == true ||
                MediaQuery.maybeDisableAnimationsOf(context) == true)
            ? AnimationStyle.noAnimation
            : null,
        themeMode: ThemeMode.values.byName(preferences.theme.name),
        scaffoldMessengerKey: _messenger,
        navigatorObservers: [_learningObserver],
        builder: (context, child) => _buildApp(context, child, preferences),
        home: Builder(
          builder: (context) => HomePage(
            controller: controller,
            themeMode: ThemeMode.values.byName(preferences.theme.name),
            onTheme: _setTheme,
            openTextDisplay: () => _openPreferences(context),
            openRound: (kind, profile) => _openRound(context, kind, profile),
            recommend: (p, easy) {
              if (easy) {
                final warm = PracticeCatalog.warmUp(
                  _roundTasks(RoundKind.math),
                  p.grade,
                );
                if (warm == null) return null;
                return (
                  Messages.text('Day_warm'),
                  () => _openPractice(context, p, warm),
                );
              }
              final topics = {
                for (final kind in RoundKind.values)
                  ..._roundTopics(kind, p.grade),
              };
              final plan = controller.suggestPractice(p.id, topics.keys);
              if (plan == null) return null;
              for (final kind in RoundKind.values) {
                final choice = PracticeCatalog.round(
                  kind,
                  _roundPractice(kind),
                  p.grade,
                  plan.competency,
                  preferredTask: plan.preferredTask ?? plan.retryTask,
                );
                if (choice != null) {
                  final label = Messages.text(
                    'Day_suggest',
                    values: {'topic': topics[plan.competency]!},
                  );
                  return (label, () => _openPractice(context, p, choice));
                }
              }
              return null;
            },
            openGuardian: () => _openGuardian(context),
            openWorkshop: (kind, profile) =>
                _openWorkshop(context, kind, profile),
            openInstructions: (profile) => _openWorkshop(
              context,
              WorkshopKind.language,
              profile,
              instructionsOnly: true,
            ),
          ),
        ),
      );
}
