import '../model/learner_profile.dart';
import 'app_controller.dart';

/// Local positions and first completions only. No submitted answers.
class PracticeCursor {
  PracticeCursor(this.app, this.profile);
  final AppController? app;
  final LearnerProfile? profile;
  final _entries = <String, Map<String, dynamic>>{};
  Map<String, dynamic> load(String key) {
    final p = profile;
    if (p != null && app?.canLearn(p.id) == false) return const {};
    return _entries[key] ??
        (p == null
            ? null
            : app?.checkpoints?.read(p.id, p.draftArea('practice-$key'))) ??
        const {};
  }

  int read(String key) {
    final value = load(key)['next'];
    return value is int && value >= 0 ? value : 0;
  }

  void save(String key, Map<String, dynamic> entry) {
    final p = profile;
    if (p != null && app?.canLearn(p.id) == false) return;
    _entries[key] = entry;
    if (p != null) {
      app?.saveDraft(p.id, p.draftArea('practice-$key'), entry);
    }
  }

  void advance(String key, int next) => save(key, {'next': next});
}
