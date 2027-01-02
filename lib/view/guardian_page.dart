import 'storybook.dart';

import 'dart:async';

import '../model/messages.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../controller/guardian_controller.dart';
import 'guardian_credentials.dart';
import 'knowledge_page.dart';
import '../model/app_text.dart';
import '../model/learning_progress.dart';
import 'profile_maintenance.dart';
import 'progress_report.dart';
import 'archive_report.dart';
import '../model/learner_profile.dart';
import '../model/profile_personalization.dart';
import '../model/learning_observation.dart';

class GuardianPage extends StatefulWidget {
  const GuardianPage({
    required this.controller,
    required this.profiles,
    required this.competencies,
    required this.onEnrolled,
    required this.onHistory,
    required this.rules,
    required this.labels,
    required this.create,
    this.changeGrade,
    this.deleteProfile,
    this.personalization,
    this.restorePersonalization,
    this.initialProfile,
    this.requireSelection = false,
    this.settings,
    this.crossingTasks = const {},
    this.practiceTopics,
    this.canPractice,
    this.onPractice,
    this.onCurriculum,
    this.curriculumSubjects = const [],
    super.key,
  });

  final List<String> curriculumSubjects;
  final void Function(LearnerProfile, String)? onCurriculum;
  final GuardianController controller;
  final ImportProfile create;
  final Future<List<LearnerProfile>> Function(String, int)? changeGrade;
  final ProfilePersonalization? Function(String)? personalization;
  final Future<void> Function(String, ProfilePersonalization)?
  restorePersonalization;
  final Future<List<LearnerProfile>> Function(String)? deleteProfile;
  final VoidCallback onEnrolled;
  final HistoryChanged onHistory;
  final ProgressRules rules;
  final Map<String, String> labels;
  final List<LearnerProfile> profiles;
  final bool requireSelection;
  final Map<String, String> competencies;
  final LearnerProfile? initialProfile;
  final Widget? settings;
  final Set<String> crossingTasks;
  final Map<String, String> Function(LearnerProfile)? practiceTopics;
  final bool Function(LearnerProfile, String)? canPractice;
  final void Function(LearnerProfile, String)? onPractice;

  @override
  State<GuardianPage> createState() => _GuardianPageState();
}

class _GuardianPageState extends State<GuardianPage> {
  final _input = TextEditingController();
  late final AppLifecycleListener _lifecycle;
  late Future<bool> _available;
  late Future<bool?> _recoveryAvailable;
  CredentialChange? _credentialChange;
  String? _generatedCode;
  String? _notice;
  late LearnerProfile? _profile;
  late List<LearnerProfile> _profiles;
  Future<List<LearningObservation>>? _report;
  String? _error;
  String? _newCode;
  bool _busy = false, _approving = false, _restarting = false;
  int _revision = 0;
  Timer? _lockTimer, _focusTimer;
  bool _covered = false;

  void _restartIdleTimer() {
    _lockTimer?.cancel();
    _lockTimer = Timer(const Duration(minutes: 3), () {
      _lock();
      _notice = Messages.text(
        'GuardianPageState_idle',
        channel: MessageChannel.guardian,
      );
    });
  }

  void _activity() {
    if (!_covered && widget.controller.isUnlocked) _restartIdleTimer();
  }

  void _inactive() {
    if (_approving) return;
    if (!const {
      TargetPlatform.linux,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }.contains(defaultTargetPlatform)) {
      _background();
      return;
    }
    // Clipboard tools and desktop menus can briefly take keyboard focus.
    // Keep the form mounted but hide sensitive content until focus returns.
    setState(() => _covered = true);
    _focusTimer?.cancel();
    _focusTimer = Timer(const Duration(seconds: 30), _background);
  }

  void _resume() {
    _focusTimer?.cancel();
    if (_covered) setState(() => _covered = false);
  }

  @override
  void initState() {
    super.initState();
    _activity();
    _available = widget.controller.isEnrolled();
    _recoveryAvailable = _checkRecovery();
    _profiles = widget.profiles;
    _profile =
        widget.initialProfile ??
        (widget.requireSelection ? null : _profiles.firstOrNull);
    _lifecycle = AppLifecycleListener(
      onInactive: _inactive,
      onResume: _resume,
      onHide: _background,
      onPause: _background,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _focusTimer?.cancel();
    _lockTimer?.cancel();
    widget.controller.cancelEnrollment();
    widget.controller.lock();
    _input.clear();
    _input.dispose();
    super.dispose();
  }

  void _background() {
    if (!_approving) _lock();
  }

  Future<List<LearningObservation>> _read(String id) async {
    final revision = _revision;
    final events = await widget.controller.readFor(id);
    if (mounted && revision == _revision && widget.controller.isUnlocked) {
      await widget.onHistory(id, events);
    }
    return events;
  }

  bool _archiveOpen = false;
  int? _pendingGrade;
  bool _savingGrade = false;

  Future<void> _saveGrade() async {
    final profile = _profile!;
    final grade = _pendingGrade;
    if (_savingGrade || grade == null || !widget.controller.isUnlocked) return;
    setState(() {
      _savingGrade = true;
      _notice = null;
    });
    try {
      final profiles = await widget.changeGrade!(profile.id, grade);
      if (!mounted) return;
      _profiles = profiles;
      _profile = profiles.firstWhere((item) => item.id == profile.id);
      _pendingGrade = null;
    } catch (_) {
      if (mounted && widget.controller.isUnlocked) {
        _notice = Messages.text(
          'AppText_saveError',
          channel: MessageChannel.guardian,
        );
      }
    } finally {
      if (mounted) setState(() => _savingGrade = false);
    }
  }

  Future<void> _removeProfile(String id) async {
    final List<LearnerProfile> remaining;
    try {
      remaining = await widget.deleteProfile!(id);
    } catch (_) {
      if (mounted && widget.controller.isUnlocked && _profile?.id == id) {
        setState(() => _report = _read(id));
      }
      rethrow;
    }
    if (!mounted) return;
    setState(() {
      _profiles = remaining;
      if (_profile?.id == id) {
        _pendingGrade = null;
        _profile = null;
        _archiveOpen = false;
        _report = null;
      }
      if (widget.controller.isUnlocked) _notice = MaintenanceText.profileDone;
    });
  }

  String _profileLabel(LearnerProfile profile) {
    final matching = _profiles
        .where(
          (other) => other.name == profile.name && other.grade == profile.grade,
        )
        .toList();
    return AppText.profileLabel(
      profile.name,
      profile.grade,
      matching.length > 1
          ? matching.indexWhere((other) => other.id == profile.id) + 1
          : null,
      channel: MessageChannel.guardian,
    );
  }

  Future<void> _confirmRestart() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(CredentialText.restart),
        content: Text(CredentialText.restartExplain),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppText.guardianCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              Messages.text(
                'GuardianPageState_confirmed',
                channel: MessageChannel.guardian,
              ),
            ),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await _approve(restart: true);
  }

  Future<void> _approve({bool restart = false}) async {
    if (_busy) return;
    final revision = ++_revision;
    setState(() {
      _approving = true;
      _busy = true;
      _error = null;
    });
    try {
      final code = restart
          ? await widget.controller.beginNewReport(
              CredentialText.restartApproval,
            )
          : await widget.controller.beginEnrollment(AppText.approve);
      if (!mounted || revision != _revision) return;
      for (
        var i = 0;
        i < 30 &&
            mounted &&
            WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (!mounted || revision != _revision) return;
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        widget.controller.cancelEnrollment();
        _error = AppText.approvalError;
      } else {
        _input.clear();
        _newCode = code;
        _restarting = restart;
        _lockTimer = Timer(const Duration(minutes: 3), _lock);
      }
    } catch (_) {
      if (mounted && revision == _revision) _error = AppText.approvalError;
    } finally {
      if (mounted && revision == _revision) {
        setState(() {
          _approving = false;
          _busy = false;
        });
      }
    }
  }

  Future<bool?> _checkRecovery() async {
    try {
      return await widget.controller.hasRecovery();
    } on Exception {
      return null;
    }
  }

  void _startCredentialChange(CredentialChange change) {
    final code = widget.controller.prepareCredential(change);
    _input.clear();
    setState(() {
      _credentialChange = change;
      _generatedCode = code;
      _notice = null;
      _error = null;
    });
  }

  void _cancelCredentialChange() {
    widget.controller.cancelCredentialChange();
    setState(() {
      _credentialChange = null;
      _generatedCode = null;
    });
  }

  Future<void> _saveCredential(String current, String confirmation) async {
    final change = _credentialChange!;
    final revision = _revision;
    await widget.controller.saveCredential(change, current, confirmation);
    if (!mounted || revision != _revision) return;
    if (change == CredentialChange.recovery) {
      setState(() {
        _notice = CredentialText.recoverySaved;
        _credentialChange = null;
        _generatedCode = null;
        _recoveryAvailable = _checkRecovery();
      });
    } else {
      _lock();
      setState(
        () => _notice = change == CredentialChange.restore
            ? CredentialText.recoveryUsed
            : CredentialText.accessSaved,
      );
    }
  }

  void _lock() {
    _focusTimer?.cancel();
    _covered = false;
    _archiveOpen = false;
    _pendingGrade = null;
    _lockTimer?.cancel();
    _revision++;
    widget.controller.lock();
    widget.controller.cancelEnrollment();
    _input.clear();
    if (!mounted) return;
    setState(() {
      _newCode = null;
      _restarting = false;
      _credentialChange = null;
      _generatedCode = null;
      _notice = null;
      _report = null;
      _error = null;
      _busy = false;
      _available = widget.controller.isEnrolled();
      _recoveryAvailable = _checkRecovery();
    });
  }

  Future<void> _submit({required bool enroll}) async {
    if (_busy) return;
    final code = _input.text.trim();
    if (enroll && _newCode != code) {
      setState(() => _error = AppText.wrongConfirmation);
      return;
    }
    final restart = enroll && _restarting;
    final revision = ++_revision;
    _input.clear();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (enroll) {
        if (restart) {
          final historyChanged = widget.onHistory;
          final profiles = _profiles;
          await widget.controller.saveNewReport(code);
          await Future.wait([
            for (final profile in profiles)
              Future.sync(() => historyChanged(profile.id, const [])),
          ]);
          if (!mounted) return;
        } else {
          await widget.controller.enroll(code);
        }
        widget.onEnrolled();
        _recoveryAvailable = _checkRecovery();
      } else {
        await widget.controller.unlock(code);
      }
      if (!mounted || revision != _revision) return;
      _lockTimer?.cancel();
      if (!enroll) _restartIdleTimer();
      setState(() {
        _newCode = null;
        _busy = false;
        _available = Future.value(true);
        _restarting = false;
        _notice = restart ? CredentialText.restartSaved : null;
        final id = _profile?.id;
        _report = enroll || id == null ? null : _read(id);
      });
    } on Exception {
      if (!mounted || revision != _revision) return;
      setState(() {
        _error = AppText.denied;
        _busy = false;
        if (enroll) {
          widget.controller.cancelEnrollment();
          _newCode = null;
          _restarting = false;
        }
      });
    }
  }

  Widget _credentialForm(bool enroll) => AutofillGroup(
    onDisposeAction: AutofillContextAction.cancel,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (enroll) ...[
          if (_restarting) Text(CredentialText.restartExplain),
          Text(AppText.keepCode),
          const SizedBox(height: 12),
          GeneratedCode(_newCode!),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _input,
          enabled: !_busy,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: enroll ? AppText.confirmCode : AppText.codeLabel,
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(enroll: enroll),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : () => _submit(enroll: enroll),
          child: Text(
            _restarting
                ? CredentialText.restartConfirm
                : enroll
                ? AppText.enroll
                : AppText.unlock,
          ),
        ),
        if (_restarting)
          TextButton(
            onPressed: _busy ? null : _lock,
            child: Text(AppText.guardianCancel),
          ),
      ],
    ),
  );

  Widget _locked(bool enrolled) {
    if (_newCode != null) return _credentialForm(true);
    if (enrolled) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _credentialForm(false),
          FutureBuilder<bool?>(
            future: _recoveryAvailable,
            builder: (context, state) {
              if (state.connectionState == ConnectionState.waiting)
                return const SizedBox.shrink();
              return switch (state.data) {
                true => TextButton(
                  onPressed: _busy
                      ? null
                      : () => _startCredentialChange(CredentialChange.restore),
                  child: Text(CredentialText.title(CredentialChange.restore)),
                ),
                false => Text(CredentialText.recoveryMissing),
                null => Text(CredentialText.recoveryUnknown),
              };
            },
          ),
          TextButton(
            onPressed: _busy ? null : _confirmRestart,
            child: Text(CredentialText.restart),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppText.enrollmentNotice),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : () => _approve(),
          child: Text(AppText.enroll),
        ),
        if (_error != null) Text(_error!),
      ],
    );
  }

  void _openPractice(LearnerProfile profile, String id) {
    final open = widget.onPractice;
    if (open == null || !widget.controller.isUnlocked || _profile != profile) {
      return;
    }
    _lock();
    Navigator.of(context).pop();
    open(profile, id);
  }

  Widget _unlocked() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OutlinedButton.icon(
        onPressed: _lock,
        icon: const Icon(Icons.lock),
        label: Text(AppText.lock),
      ),
      const SizedBox(height: 16),
      if (_profiles.isEmpty)
        Text(AppText.noProfile)
      else ...[
        DropdownMenu<LearnerProfile>(
          key: ValueKey(_profile),
          enabled: !_savingGrade,
          initialSelection: _profile,
          label: Text(AppText.guardianProfiles),
          dropdownMenuEntries: [
            for (final profile in _profiles)
              DropdownMenuEntry(value: profile, label: _profileLabel(profile)),
          ],
          onSelected: (profile) {
            if (profile == null) return;
            setState(() {
              _pendingGrade = null;
              if (_profile != profile) _archiveOpen = false;
              _profile = profile;
              _report = _read(profile.id);
            });
          },
        ),
        const SizedBox(height: 16),
      ],
      if (_profile != null) ...[
        if (!_archiveOpen && widget.changeGrade != null) ...[
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownMenu<int>(
                key: ValueKey((_profile, _pendingGrade)),
                enabled: !_savingGrade,
                initialSelection: _pendingGrade ?? _profile!.grade,
                label: Text(
                  Messages.text(
                    'MaintenanceText_changeGrade',
                    channel: MessageChannel.guardian,
                  ),
                ),
                dropdownMenuEntries: [
                  for (var grade = 1; grade <= 4; grade++)
                    DropdownMenuEntry(
                      value: grade,
                      label: AppText.gradeNumber(
                        grade,
                        channel: MessageChannel.guardian,
                      ),
                    ),
                ],
                onSelected: (grade) => setState(() => _pendingGrade = grade),
              ),
              FilledButton(
                onPressed:
                    _savingGrade ||
                        _pendingGrade == null ||
                        _pendingGrade == _profile!.grade
                    ? null
                    : _saveGrade,
                child: Text(
                  Messages.text(
                    'AppText_save',
                    channel: MessageChannel.guardian,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        Text(
          AppText.observations,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        ArchiveReport(
          expanded: _archiveOpen,
          onChanged: (value) => setState(() => _archiveOpen = value),
          key: ValueKey('archives-${_profile!.id}'),
          profileId: _profile!.id,
          controller: widget.controller,
          report: (events) => ProgressReport(
            events: events,
            competencies: widget.competencies,
            rules: widget.rules,
            labels: widget.labels,
            crossingTasks: widget.crossingTasks,
          ),
          active: FutureBuilder<List<LearningObservation>>(
            key: ValueKey(_profile?.id),
            future: _report,
            builder: (context, state) {
              if (state.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }
              if (state.hasError) return Text(AppText.denied);
              final events = state.data ?? const [];
              final profile = _profile!;
              return ProgressReport(
                crossingTasks: widget.crossingTasks,
                canPractice: (id) =>
                    widget.canPractice?.call(profile, id) == true,
                onPractice: (id) => _openPractice(profile, id),
                rules: widget.rules,
                labels: widget.labels,
                events: events,
                competencies: widget.competencies,
              );
            },
          ),
        ),
      ],
      if (!_archiveOpen) ...[
        if (_profile case final profile?)
          if (widget.practiceTopics?.call(profile) case final topics?
              when topics.isNotEmpty)
            ExpansionTile(
              key: ValueKey('practice-${profile.id}'),
              title: Text(ReportText.practiceTopics),
              children: [
                for (final entry in topics.entries)
                  ListTile(
                    title: Text(entry.value),
                    onTap: () => _openPractice(profile, entry.key),
                  ),
              ],
            ),
        if (_profile case final profile?
            when widget.onCurriculum != null &&
                widget.curriculumSubjects.isNotEmpty)
          ExpansionTile(
            title: Text(
              Messages.text(
                'AppText_curriculum',
                channel: MessageChannel.guardian,
              ),
            ),
            children: [
              for (final subject in widget.curriculumSubjects)
                ListTile(
                  title: Text(
                    Messages.text(
                      subject == 'math'
                          ? 'AppText_mathCurriculum'
                          : 'AppText_germanCurriculum',
                      channel: MessageChannel.guardian,
                    ),
                  ),
                  onTap: () {
                    if (!widget.controller.isUnlocked || _profile != profile)
                      return;
                    _lock();
                    Navigator.of(context).pop();
                    widget.onCurriculum!(profile, subject);
                  },
                ),
            ],
          ),
        KnowledgeEntry(isUnlocked: () => widget.controller.isUnlocked),
        ExpansionTile(
          title: Text(CredentialText.management),
          children: [
            TextButton(
              onPressed: () => _startCredentialChange(CredentialChange.access),
              child: Text(CredentialText.title(CredentialChange.access)),
            ),
            FutureBuilder<bool?>(
              future: _recoveryAvailable,
              builder: (context, state) => TextButton(
                onPressed: state.connectionState == ConnectionState.waiting
                    ? null
                    : () => _startCredentialChange(CredentialChange.recovery),
                child: Text(
                  state.data == true
                      ? CredentialText.replaceRecovery
                      : CredentialText.title(CredentialChange.recovery),
                ),
              ),
            ),
          ],
        ),
        if (widget.settings case final settings?) settings,
        ProfileMaintenance(
          key: ValueKey('maintenance-${_profile?.id}'),
          controller: widget.controller,
          profile: _profile,
          profileLabel: _profile == null ? null : _profileLabel(_profile!),
          create: widget.create,
          personalization: widget.personalization,
          restorePersonalization: widget.restorePersonalization,
          deleteProfile: widget.deleteProfile == null ? null : _removeProfile,
          onHistory: widget.onHistory,
          onDeleted: () {
            if (!widget.controller.isUnlocked || _profile == null) return;
            setState(() => _report = _read(_profile!.id));
          },
          onImported: () {
            _lock();
            Navigator.of(context).pop();
          },
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      flexibleSpace: const ForestCanopy(),
      title: Text(AppText.guardianTitle),
    ),
    body: Visibility(
      visible: !_covered,
      maintainState: true,
      replacement: const Center(child: Icon(Icons.visibility_off_outlined)),
      child: Listener(
        onPointerDown: (_) => _activity(),
        onPointerSignal: (_) => _activity(),
        onPointerPanZoomStart: (_) => _activity(),
        child: Focus(
          canRequestFocus: false,
          onKeyEvent: (_, _) {
            _activity();
            return KeyEventResult.ignored;
          },
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    if (_notice case final notice?)
                      Semantics(liveRegion: true, child: Text(notice)),
                    if (_credentialChange case final change?)
                      GuardianCredentialForm(
                        key: ValueKey(change),
                        change: change,
                        code: _generatedCode!,
                        submit: _saveCredential,
                        cancel: _cancelCredentialChange,
                      )
                    else if (widget.controller.isUnlocked)
                      _unlocked()
                    else
                      FutureBuilder<bool>(
                        future: _available,
                        builder: (context, state) {
                          if (state.hasError) return Text(AppText.denied);
                          if (!state.hasData) {
                            return const LinearProgressIndicator();
                          }
                          return _locked(state.requireData);
                        },
                      ),
                    if (_busy) const LinearProgressIndicator(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
