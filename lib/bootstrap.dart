part of 'main.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final policy = BuildPolicy.resolve(
      const String.fromEnvironment('LERNRAUM_MODE'),
      debug: kDebugMode,
    );
    final directory = policy.disposableWorkspace
        ? await Directory.systemTemp.createTemp('lernraum-rehearsal-')
        : await getApplicationSupportDirectory();
    final data = jsonDecode(
      await rootBundle.loadString('assets/workshops.json'),
    ) as Map<String, dynamic>;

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
    await loadOfflineHelp();
    runApp(
      SessionGate(
        policy: policy,
        directory: directory,
        buildSession: (controller, guardian, api, intent) => LernraumApp(
          controller: controller,
          guardian: guardian,
          api: api,
          intent: intent,
          rounds: rounds,
          curriculum: curriculum,
          paths: paths,
          links: links,
          workshopData: data,
        ),
        rules: ProgressRules.fromMap(data['rules'] as Map),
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

typedef SessionBuilder = Widget Function(
  AppController,
  GuardianController Function(),
  CompanionApi?,
  (String?, String?)?,
);

class SessionGate extends StatefulWidget {
  const SessionGate({
    required this.policy,
    required this.directory,
    required this.buildSession,
    required this.rules,
    this.testApproval,
    super.key,
  });
  final Future<bool> Function()? testApproval;
  final BuildPolicy policy;
  final Directory directory;
  final SessionBuilder buildSession;
  final ProgressRules rules;
  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> with WidgetsBindingObserver {
  late final access = SessionAccess(
    widget.policy,
    () =>
        kDebugMode &&
            widget.policy.developmentTools &&
            widget.testApproval != null
        ? widget.testApproval!()
        : DeviceApproval.request(Messages.text('Session_reason')),
    changed: _changed,
    disposeSession: _drain,
  );
  AppController? controller;
  GuardianController? guardian;
  CompanionApi? api;
  Widget? child;
  (String?, String?)? intent;
  bool failed = false, closing = false;

  @override
  void initState() {
    super.initState();
    if (widget.policy.developmentTools && !kDebugMode) {
      throw StateError('Development unavailable');
    }
    if (widget.testApproval != null &&
        (!kDebugMode || !widget.policy.developmentTools)) {
      throw StateError('Unsupported adapter');
    }
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null) didChangeAppLifecycleState(state);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    access.foreground(
      state == AppLifecycleState.resumed,
      inactive: state == AppLifecycleState.inactive,
    );
  }

  Future<void> _drain() async {
    final previous = controller;
    child = null;
    controller = null;
    guardian?.lock();
    guardian = null;
    FocusManager.instance.primaryFocus?.unfocus();
    final silence = ReadAloud.stopSession();
    if (intent == null) {
      api?.dispose();
      api = null;
    }
    await previous?.drain();
    await silence;
  }

  void _changed() {
    if (closing) return;
    final grant = access.current;
    if (grant != null) _open(grant);
    if (access.state == AccessState.locked) {
      intent = null;
      api?.dispose();
      api = null;
    }
    setState(() {});
  }

  Future<void> _open(ProfileGrant grant) async {
    try {
      final dir = widget.directory;
      final store = ProfileStore(dir, grant: grant);
      final profiles = await store.read();
      if (!grant.valid) return;
      final drafts = Checkpoints(dir, grant: grant);
      final settings = Checkpoints(
        Directory.fromUri(dir.uri.resolve('settings/')),
        grant: grant,
        settings: true,
      );
      await drafts.load();
      await settings.load();
      final vault = ReportVault(Directory.fromUri(dir.uri.resolve('report/')));
      final enrolled = await vault.isEnrolled();
      if (!grant.valid) return;
      final app = AppController.authorized(
        store,
        vault.writerFor(grant),
        profiles,
        grant,
        rules: widget.rules,
        checkpoints: drafts,
        companionSettings: settings,
        enrolled: enrolled,
        exitSession: () {
          if (identical(access.current, grant)) {
            intent = null;
            access.end();
          }
        },
        handoff: (profile, subject, competency) {
          if (!grant.guardian) return;
          intent = (subject, competency);
          access.handoff(grant, profile.id);
        },
      );
      controller = app;
      if (widget.policy.allowLocalModel) {
        if (grant.guardian) {
          api = CompanionApi(settings);
        } else {
          api?.bindLearner(settings, grant);
        }
      }
      final route = intent;
      intent = null;
      child = KeyedSubtree(
        key: ObjectKey(grant),
        child: widget.buildSession(
          app,
          () {
            grant.requireGuardian();
            guardian?.lock();
            return guardian = GuardianController(vault, grant: grant);
          },
          api,
          route,
        ),
      );
      setState(() {});
    } catch (_) {
      if (grant.valid) {
        failed = true;
        access.end();
      }
    }
  }

  @override
  void dispose() {
    closing = true;
    WidgetsBinding.instance.removeObserver(this);
    access.end();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (child == null) {
      final locale =
          WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      Messages.configure(ui: locale, guardian: locale, help: locale);
    }
    final locked = access.state == AccessState.locked;
    return child ??
        MaterialApp(
          locale: Messages.ui == 'tr_TR'
              ? const Locale('tr', 'TR')
              : const Locale('de', 'AT'),
          supportedLocales: const [Locale('de', 'AT'), Locale('tr', 'TR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Messages.text(
                          widget.policy.developmentTools
                              ? 'Session_dev'
                              : 'Session_rehearsal',
                        ),
                      ),
                      if (access.denied || failed)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            failed
                                ? AppText.loadError
                                : Messages.text('Session_denied'),
                          ),
                        ),
                      if (locked)
                        FilledButton(
                          autofocus: true,
                          onPressed: () {
                            failed = false;
                            access.authorize();
                          },
                          child: Text(Messages.text('Session_entry')),
                        )
                      else ...[
                        const LinearProgressIndicator(),
                        TextButton(
                          onPressed: access.end,
                          child: Text(AppText.cancel),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
  }
}
