import 'dart:async';

enum BuildIdentity { development, rehearsal, pilot, generalAvailability }

final class BuildPolicy {
  const BuildPolicy._(this.identity);
  final BuildIdentity identity;
  static BuildPolicy resolve(String value, {required bool debug}) {
    if (value == 'rehearsal') {
      return const BuildPolicy._(BuildIdentity.rehearsal);
    }
    if (debug && (value.isEmpty || value == 'development')) {
      return const BuildPolicy._(BuildIdentity.development);
    }
    throw const FormatException('Unsupported build policy');
  }

  bool get developmentTools => identity == BuildIdentity.development;
  bool get allowLocalModel => developmentTools;
  Duration get challengeLimit => const Duration(minutes: 1);
  bool get disposableWorkspace => identity == BuildIdentity.rehearsal;
  String? get manifestRevision => null;
  Duration lifetime(bool guardian) => Duration(minutes: guardian ? 3 : 30);
}

enum AccessState { locked, approving, guardian, draining, learner }

final class ProfileGrant {
  ProfileGrant._(this._issuer, this.revision, this.profileId, this._deadline);
  final SessionAccess _issuer;
  final int revision;
  final String? profileId;
  final Duration _deadline;
  bool get valid =>
      identical(_issuer.current, this) &&
      revision == _issuer._revision &&
      _issuer._clock.elapsed < _deadline;
  bool get guardian => valid && profileId == null;
  bool allows(String id) => valid && (guardian || id == profileId);
  void requireGuardian() {
    if (!guardian) throw StateError('Guardian access required');
  }

  void requireProfile(String id) {
    if (!allows(id)) throw StateError('Profile unavailable');
  }
}

/// One authority per running application. Only composition owns the issuer.
final class SessionAccess {
  SessionAccess(
    this.policy,
    this._approve, {
    this.changed,
    this.disposeSession,
  });
  final BuildPolicy policy;
  final Future<bool> Function() _approve;
  final void Function()? changed;
  final Future<void> Function()? disposeSession;
  final _clock = Stopwatch()..start();
  Timer? _timer;
  int _revision = 0;
  ProfileGrant? _current;
  ProfileGrant? get current => _current;
  AccessState _state = AccessState.locked;
  AccessState get state => _state;
  bool _foreground = true;
  bool _approved = false;
  bool denied = false;
  Future<void> _barrier = Future.value();
  Future<void> get drained => _barrier;

  Future<void> authorize() async {
    if (!_foreground || _state != AccessState.locked) return;
    final token = ++_revision;
    denied = false;
    _state = AccessState.approving;
    _timer = Timer(policy.challengeLimit, end);
    changed?.call();
    bool ok;
    try {
      ok = await _approve();
    } catch (_) {
      ok = false;
    }
    if (token != _revision) return;
    if (!ok) {
      denied = true;
      end();
      return;
    }
    _approved = true;
    if (_foreground) _issue(null);
  }

  void _issue(String? id) {
    _approved = false;
    final life = policy.lifetime(id == null);
    _timer?.cancel();
    _timer = Timer(life, end);
    _current = ProfileGrant._(this, ++_revision, id, _clock.elapsed + life);
    _state = id == null ? AccessState.guardian : AccessState.learner;
    changed?.call();
  }

  Future<void> handoff(ProfileGrant adult, String id) async {
    if (!identical(adult, _current) || !adult.guardian || !_foreground) {
      throw StateError('Handoff denied');
    }
    if (id.isEmpty || id == 'app' || id.contains('/'))
      throw StateError('Invalid identity');
    final token = _revoke();
    await _barrier;
    if (token == _revision && _foreground) _issue(id);
  }

  // Only a pending device challenge may span inactive. Hidden or paused
  // cancels even that challenge. No active grant survives focus loss.
  void foreground(bool active, {bool inactive = false}) {
    _foreground = active;
    if (active) {
      if (_approved && _state == AccessState.approving) _issue(null);
    } else if (!inactive || _state != AccessState.approving) {
      end();
    }
  }

  int _revoke() {
    final token = ++_revision;
    _approved = false;
    _timer?.cancel();
    if (_current != null) {
      _current = null;
      _state = AccessState.draining;
      _barrier = Future.sync(() => disposeSession?.call());
    } else if (_state != AccessState.draining) {
      _state = AccessState.locked;
    }
    changed?.call();
    return token;
  }

  void end() {
    if (_state == AccessState.locked) return;
    final token = _revoke();
    if (_state == AccessState.draining) {
      _barrier.then((_) {
        if (token != _revision) return;
        _state = AccessState.locked;
        changed?.call();
      });
    }
  }
}
