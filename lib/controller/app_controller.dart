import 'package:flutter/foundation.dart';

import '../infrastructure/profile_store.dart';
import '../infrastructure/checkpoints.dart';
import '../model/companion_identity.dart';
import '../model/learning_progress.dart';
import '../model/dino.dart';
import '../model/learning_world.dart';
import '../model/world_rewards.dart';
import '../model/profile_personalization.dart';
import '../model/profile_preferences.dart';
import '../model/learner_profile.dart';
import '../model/learning_observation.dart';
import '../model/spelling_notebook.dart';
import '../services/observation_writer.dart';

final class AppController extends ChangeNotifier {
  AppController(
    this._store,
    this._writer,
    List<LearnerProfile> profiles, {
    this.rules = const ProgressRules(),
    this.checkpoints,
    this._companionSettings,
    this.enrolled = false,
  }) : _profiles = List.unmodifiable(profiles),
       _selected = profiles.firstOrNull;

  final ProfileStore _store;
  final ObservationWriter _writer;

  List<LearnerProfile> _profiles;
  LearnerProfile? _selected;
  List<LearnerProfile> get profiles => _profiles;
  LearnerProfile? get selected => _selected;
  final _removals = <String>{};
  Future<void> _profileTail = Future.value();

  bool _isAvailable(String id) =>
      !_removals.contains(id) && _profiles.any((profile) => profile.id == id);

  final Checkpoints? _companionSettings;
  bool get canPersonalizeCompanion => _companionSettings != null;

  static const _deviceSettings = 'app';
  static const _appearance = 'appearance';
  static const _spellingNotebook = 'spellingNotebook';
  Checkpoints? _legacyPreferenceStore;
  Checkpoints? get _preferenceStore =>
      _companionSettings ?? _legacyPreferenceStore;
  final _pendingPreferences = <String, ProfilePreferences>{};

  /// Supports app instances that supplied the appearance store to the widget.
  void usePreferenceStore(Checkpoints? store) {
    if (_companionSettings != null || _legacyPreferenceStore == store) return;
    _legacyPreferenceStore = store;
    _pendingPreferences.clear();
  }

  ProfilePreferences preferencesFor(String? profileId) {
    ProfilePreferences? read(String key) {
      final stored = _preferenceStore?.read(key, _appearance);
      return _pendingPreferences[key] ??
          (stored == null ? null : ProfilePreferences.fromMap(stored));
    }

    return (profileId == null ? null : read(profileId)) ??
        read(_deviceSettings) ??
        ProfilePreferences.defaultValues;
  }

  Future<void> savePreferences(
    String? profileId,
    ProfilePreferences value,
  ) async {
    if (profileId != null && !_isAvailable(profileId)) return;
    final key = profileId ?? _deviceSettings;
    final store = _preferenceStore;
    _pendingPreferences[key] = value;
    notifyListeners();
    if (store == null) return;
    try {
      await _changeProfiles(() async {
        if (profileId == null || _isAvailable(profileId)) {
          await store.save(key, _appearance, value.toMap());
        }
      });
    } catch (_) {
      if (_pendingPreferences[key] == value) {
        _pendingPreferences.remove(key);
        notifyListeners();
      }
      rethrow;
    } finally {
      if (_pendingPreferences[key] == value) _pendingPreferences.remove(key);
    }
  }

  bool get canUseSpellingNotebook => _preferenceStore != null;

  SpellingNotebook spellingNotebookFor(String profileId) {
    if (!_isAvailable(profileId)) return const SpellingNotebook.empty();
    return SpellingNotebook.fromMap(
      _preferenceStore?.read(profileId, _spellingNotebook),
    );
  }

  Future<void> saveSpellingEntry(
    String profileId,
    SpellingEntryKind kind,
    String text, {
    int? id,
  }) => _editSpellingNotebook(
    profileId,
    (notes) => notes.save(kind, text, id: id),
  );

  Future<void> removeSpellingEntry(String profileId, int id) =>
      _editSpellingNotebook(profileId, (notes) => notes.remove(id));

  Future<void> _editSpellingNotebook(
    String profileId,
    SpellingNotebook Function(SpellingNotebook) change,
  ) => _changeProfiles(() async {
    final store = _preferenceStore;
    if (store == null || !_isAvailable(profileId)) {
      throw StateError('Notebook unavailable');
    }
    final notebook = change(spellingNotebookFor(profileId));
    await store.save(profileId, _spellingNotebook, notebook.toMap());
    notifyListeners();
  });

  CompanionIdentity? companionFor(String profileId) =>
      CompanionIdentity.fromMap(
        _companionSettings?.read(profileId, 'companion'),
      );

  Future<void> saveCompanion(
    String profileId,
    CompanionIdentity? identity,
  ) async {
    final settings = _companionSettings;
    if (settings == null || !_isAvailable(profileId)) {
      throw StateError('Companion settings unavailable');
    }
    await settings.save(profileId, 'companion', identity?.toMap());
    if (_isAvailable(profileId)) notifyListeners();
  }

  ProfilePersonalization? personalizationFor(String profileId) {
    if (!_isAvailable(profileId) || _preferenceStore == null) return null;
    final world = _companionSettings?.read(profileId, 'world');
    final companion = companionFor(profileId);
    final preferences = preferencesFor(profileId);
    return ProfilePersonalization(
      companion: companion,
      preferences: preferences,
      world: world == null ? null : LearningWorld.fromMap(world),
    );
  }

  Future<void> restorePersonalization(
    String profileId,
    ProfilePersonalization value,
  ) async {
    final settings = _preferenceStore;
    if (settings == null) throw StateError('Profile settings unavailable');
    await settings.saveProfileSettings(profileId, value.toMap());
  }

  LearningWorld worldFor(String profileId) =>
      LearningWorld.fromMap(_companionSettings?.read(profileId, 'world'));

  static const _rewardsArea = 'rewards';

  WorldRewards rewardsFor(String profileId) =>
      WorldRewards.fromMap(_preferenceStore?.read(profileId, _rewardsArea));

  Future<bool> creditLearningUnit(String profileId, String unit) async {
    var credited = false;
    await _changeProfiles(() async {
      final settings = _preferenceStore;
      if (settings == null ||
          !_isAvailable(profileId) ||
          worldFor(profileId).quiet) {
        return;
      }
      final current = rewardsFor(profileId);
      final updated = current.credit(unit);
      if (updated != current) {
        await settings.save(profileId, _rewardsArea, updated.toMap());
        notifyListeners();
      }
      credited = true;
    });
    return credited;
  }

  Future<void> selectWorldReward(String profileId, WorldReward item) =>
      _changeProfiles(() async {
        final settings = _preferenceStore;
        if (settings == null ||
            !_isAvailable(profileId) ||
            worldFor(profileId).quiet) {
          return;
        }
        final current = rewardsFor(profileId);
        final updated = current.select(item);
        if (updated == current) return;
        await settings.save(profileId, _rewardsArea, updated.toMap());
        notifyListeners();
      });

  Future<void> designWorld(
    String profileId, {
    required String? interest,
    required WorldDecoration decoration,
    required bool quiet,
  }) => _changeProfiles(() async {
    if (!_isAvailable(profileId) || _companionSettings == null) return;
    await _companionSettings.save(
      profileId,
      'world',
      LearningWorld(
        interest: interest,
        decoration: decoration,
        quiet: quiet,
        discoveries: worldFor(profileId).discoveries,
      ).toMap(),
    );
    notifyListeners();
  });

  Future<void> rememberDiscovery(String profileId, Discovery discovery) =>
      _changeProfiles(() async {
        if (!_isAvailable(profileId) || _companionSettings == null) return;
        final world = worldFor(profileId);
        if (world.discoveries.contains(discovery)) return;
        await _companionSettings.save(
          profileId,
          'world',
          LearningWorld(
            interest: world.interest,
            decoration: world.decoration,
            quiet: world.quiet,
            discoveries: {...world.discoveries, discovery},
          ).toMap(),
        );
        notifyListeners();
      });

  void select(LearnerProfile profile) {
    if (_selected == profile || !_profiles.contains(profile)) return;
    _selected = profile;
    notifyListeners();
  }

  Future<void> createProfile(
    String name,
    int grade, [
    Future<void> Function(String)? prepare,
  ]) => _changeProfiles(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 32 || grade < 1 || grade > 4) {
      throw const FormatException('Invalid learning profile');
    }
    final profile = _store.create(trimmed, grade);
    final updated = [..._profiles, profile];
    try {
      final preferences = preferencesFor(null);
      await _preferenceStore?.save(
        profile.id,
        _appearance,
        preferences.toMap(),
      );
      if (prepare != null) await prepare(profile.id);
      await _store.save(updated);
    } catch (_) {
      await _preferenceStore?.removeProfile(profile.id);
      rethrow;
    }
    _profiles = List.unmodifiable(updated);
    _selected = profile;
    notifyListeners();
  });

  Future<void> changeGrade(String id, int grade, bool Function() permitted) =>
      _changeProfiles(() async {
        if (!_isAvailable(id) || !permitted()) {
          throw StateError('Profile unavailable');
        }
        final index = _profiles.indexWhere((profile) => profile.id == id);
        final current = _profiles[index];
        if (current.grade == grade) return;
        final replacement = current.withGrade(grade);
        final updated = [..._profiles]..[index] = replacement;
        await _store.save(updated);
        _profiles = List.unmodifiable(updated);
        if (_selected?.id == id) _selected = replacement;
        notifyListeners();
      });

  Future<void> removeProfile(
    String id,
    Future<void> Function() removeReport,
  ) async {
    if (!_isAvailable(id)) throw StateError('Profile unavailable');
    _removals.add(id);
    try {
      await _changeProfiles(() async {
        await _tail;
        await removeReport();
        resetRouting(id);
        _recentAttempts.remove(id);
        await checkpoints?.removeProfile(id);
        await _preferenceStore?.removeProfile(id);
        _pendingPreferences.remove(id);

        final updated = _profiles.where((profile) => profile.id != id).toList();
        await _store.save(updated);
        _profiles = List.unmodifiable(updated);
        if (_selected?.id == id) _selected = _profiles.firstOrNull;
      });
    } finally {
      _removals.remove(id);
      notifyListeners();
    }
  }

  Future<void> _changeProfiles(Future<void> Function() action) {
    final write = _profileTail.then((_) => action());
    _profileTail = write.catchError((Object _) {});
    return write;
  }

  final ProgressRules rules;
  final Checkpoints? checkpoints;
  bool enrolled;
  bool draftFailed = false;
  final _routing = <String, FoundationRouting>{};
  FoundationRouting routing(String id) =>
      _routing[id] ??= FoundationRouting(rules);
  void enrolledNow() {
    enrolled = true;
    notifyListeners();
  }

  final _discoveries = <String, DiscoverySession>{};
  final _practiceRouting = <String, PracticeRouting>{};

  PracticePrompt? suggestPractice(String id, Iterable<String> available) =>
      _practiceRouting[id]?.suggest(available);

  void seedRouting(
    String id,
    List<LearningObservation> events, {
    Iterable<String> Function(LearningObservation)? variants,
  }) {
    if (!_isAvailable(id)) return;
    _routing[id] = FoundationRouting(rules)..seed(events);
    _practiceRouting[id] = PracticeRouting(rules);
    for (final event in events) {
      _practiceRouting[id]!.observe(
        event,
        variants: variants?.call(event) ?? const [],
      );
    }
  }

  void resetRouting(String id) {
    _routing.remove(id);
    _practiceRouting.remove(id);
    _discoveries.remove(id);
  }

  void saveDraft(String id, String area, Map<String, dynamic>? data) {
    if (!_isAvailable(id)) return;
    checkpoints?.save(id, area, data).catchError((Object _) {
      draftFailed = true;
      notifyListeners();
    });
  }

  Future<void> _tail = Future.value();
  Dino dinoFor(String id) => Dino.read(_companionSettings?.read(id, 'dino'));
  final _recentAttempts = <String, Set<(String, String)>>{};
  Future<void> _advanceDino(String id, [int? index]) async {
    if (!_isAvailable(id) || _companionSettings == null || worldFor(id).quiet)
      return;
    final old = dinoFor(id);
    final next = old.advance(index);
    if (old.steps == next.steps && old.done == next.done) return;
    await _companionSettings.save(id, 'dino', next.toMap());
    if (_isAvailable(id)) notifyListeners();
  }

  void exploreForDino(String id) {
    _tail = _tail.then((_) => _advanceDino(id)).catchError((Object _) {
      draftFailed = true;
      notifyListeners();
    });
  }

  Future<void> finishDino(String id, int index) {
    RangeError.checkValidIndex(index, Dino.answers);
    final write = _tail.then((_) => _advanceDino(id, index));
    _tail = write.catchError((Object _) {});
    return write;
  }

  Future<void> saveObservation(
    String profileId,
    LearningObservation event, {
    Iterable<String> practiceVariants = const [],
    void Function(Discovery)? onDiscovery,
  }) {
    if (!_isAvailable(profileId)) return Future.value();
    final dated = LearningObservation.fromJson({
      ...event.toJson(),
      'day': event.day ?? LearningObservation.today(),
      'rules': rules.version,
    });
    final write = _tail.then((_) async {
      await _writer.record(profileId, dated);
      if (dated.answered &&
          dated.correct &&
          dated.mode != 'exploration' &&
          dinoFor(profileId).steps < 15) {
        final seen = _recentAttempts[profileId] ??= {};
        if (dated.attemptId == null ||
            seen.add((dated.taskId, dated.attemptId!))) {
          try {
            await _advanceDino(profileId);
          } catch (_) {
            draftFailed = true;
            notifyListeners();
          }
        }
      }
      routing(profileId).observe(dated);
      (_practiceRouting[profileId] ??= PracticeRouting(
        rules,
      )).observe(dated, variants: practiceVariants);
      if (onDiscovery != null && _isAvailable(profileId)) {
        final session = _discoveries[profileId] ??= DiscoverySession();
        for (final discovery in session.observe(dated)) {
          onDiscovery(discovery);
        }
      }
    });
    _tail = write.catchError((Object _) {});
    return write;
  }
}
