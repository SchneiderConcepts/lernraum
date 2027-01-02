import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;

import '../infrastructure/report_vault.dart';
import '../infrastructure/device_approval.dart';
import '../infrastructure/transfer.dart';
import '../model/learner_profile.dart';
import '../model/session_access.dart';
import '../model/profile_personalization.dart';
import '../model/learning_observation.dart';

typedef HistoryChanged = FutureOr<void> Function(
  String,
  List<LearningObservation>,
);
typedef ImportProfile = Future<void> Function(
  String,
  int,
  Future<void> Function(String),
);
typedef RemoveProfile = Future<void> Function(String, Future<void> Function());

enum CredentialChange { access, recovery, restore }

final class GuardianController {
  GuardianController(
    this._vault, {
    this.approve = DeviceApproval.request,
    this._grant,
  }) {
    if (!kDebugMode && _grant == null) throw StateError('Grant required');
    _grant?.requireGuardian();
  }
  final ProfileGrant? _grant;
  void _check() {
    if (_grant?.guardian == false) throw const VaultAccessException();
  }

  final Future<bool> Function(String) approve;
  final ReportVault _vault;
  GuardianSession? _session;
  int _revision = 0;
  int _credentialRevision = 0;
  PreparedVaultCode? _prepared;
  CredentialChange? _credentialChange;

  Future<bool> isEnrolled() => _vault.isEnrolled();
  Future<String> beginEnrollment(String reason) async {
    _check();
    final revision = ++_revision;
    if (await isEnrolled() || !await approve(reason) || revision != _revision) {
      throw const VaultAccessException();
    }
    _check();
    return _vault.generateAccessCode();
  }

  String? _restartRecipient;

  Future<String> beginNewReport(String reason) async {
    _check();
    cancelCredentialChange();
    cancelEnrollment();
    final revision = ++_revision;
    final recipient = await _vault.currentRecipient();
    if (recipient == null ||
        isUnlocked ||
        !await approve(reason) ||
        revision != _revision ||
        isUnlocked) {
      throw const VaultAccessException();
    }
    _check();
    _restartRecipient = recipient;
    _prepared = _vault.prepareCode();
    return _prepared!.value;
  }

  Future<void> saveNewReport(String confirmation) async {
    final prepared = _prepared;
    final recipient = _restartRecipient;
    if (isUnlocked ||
        prepared == null ||
        recipient == null ||
        prepared.value != confirmation) {
      throw const VaultAccessException();
    }
    final revision = ++_revision;
    await _vault.startNewReport(
      recipient,
      prepared,
      permitted: () =>
          (_grant?.guardian ?? true) && !isUnlocked && revision == _revision,
    );
    if (revision == _revision) cancelEnrollment();
  }

  GuardianSession get _active => _grant?.guardian == false
      ? throw const VaultAccessException()
      : _session ?? (throw const VaultAccessException());
  Future<SealedTransfer> exportProfile(
    LearnerProfile profile, {
    ProfilePersonalization? personalization,
  }) => _active.exportProfile(profile, personalization: personalization);
  Future<void> deleteReport(String id) => _active.replace(id, const []);
  Future<void> changeGrade(
    String id,
    int grade,
    Future<void> Function(String, int, bool Function()) save,
  ) async {
    final session = _active;
    await save(id, grade, () => _session == session);
  }

  Future<void> deleteProfile(String id, RemoveProfile remove) async {
    final session = _active;
    await remove(id, () async {
      if (_active != session) throw const VaultAccessException();
      await session.replace(id, const []);
    });
  }

  Future<void> importProfile(
    String payload,
    String code,
    ImportProfile create, {
    Future<void> Function(String, ProfilePersonalization)? restore,
    HistoryChanged? onHistory,
  }) async {
    final session = _active;
    final data = await Transfer.open(payload, code);
    if (_active != session) throw const VaultAccessException();
    final personalization = data.personalization;
    if (personalization != null && restore == null) {
      throw StateError('Profile settings unavailable');
    }
    late final String destination;
    await create(data.name, data.grade, (id) async {
      destination = id;
      if (_active != session) throw const VaultAccessException();
      if (personalization != null) await restore!(id, personalization);
      if (_active != session) throw const VaultAccessException();
      await session.replace(id, data.history);
    });
    if (onHistory != null) await onHistory(destination, data.history);
  }

  Future<bool> hasRecovery() => _vault.hasRecovery();

  String prepareCredential(CredentialChange change) {
    _check();
    if (change != CredentialChange.restore && !isUnlocked) {
      throw const VaultAccessException();
    }
    _credentialRevision++;
    _credentialChange = change;
    final code = _vault.prepareCode(
      recovery: change == CredentialChange.recovery,
    );
    _prepared = code;
    return code.value;
  }

  void cancelCredentialChange() {
    _credentialRevision++;
    _prepared = null;
    _credentialChange = null;
  }

  Future<void> saveCredential(
    CredentialChange change,
    String currentCode,
    String confirmation,
  ) async {
    final prepared = _prepared;
    if (prepared == null ||
        _credentialChange != change ||
        prepared.value != confirmation) {
      throw const VaultAccessException();
    }
    final revision = ++_credentialRevision;
    bool allowed() =>
        (_grant?.guardian ?? true) && _credentialRevision == revision;
    switch (change) {
      case CredentialChange.access:
        await _vault.changeAccessCode(
          _active,
          currentCode,
          prepared,
          permitted: allowed,
        );
      case CredentialChange.recovery:
        await _vault.configureRecovery(
          _active,
          currentCode,
          prepared,
          permitted: allowed,
        );
      case CredentialChange.restore:
        await _vault.recoverAccessCode(
          currentCode,
          prepared,
          permitted: allowed,
        );
    }
    if (!allowed()) return;
    if (change == CredentialChange.recovery) {
      cancelCredentialChange();
    } else {
      lock();
    }
  }

  void cancelEnrollment() {
    _vault.cancelEnrollment();
    if (_restartRecipient != null) {
      _revision++;
      _restartRecipient = null;
      _prepared = null;
    }
  }

  Future<void> enroll(String code) {
    _check();
    return _vault.enroll(code);
  }

  bool get isUnlocked => (_grant?.guardian ?? true) && _session != null;

  Future<void> unlock(String code) async {
    _check();
    final revision = ++_revision;
    final session = await _vault.unlock(code);
    if (_revision != revision || _grant?.guardian == false) {
      session.close();
      throw const VaultAccessException();
    }
    _session?.close();
    _session = session;
  }

  Future<List<LearningObservation>> readFor(String profileId) {
    _check();
    final session = _session;
    if (session == null) throw const VaultAccessException();
    return session.readFor(profileId);
  }

  Future<Map<String, DateTime>> archives() => _active.archives();

  Future<List<LearningObservation>> readArchive(
    String id,
    String profileId,
    String code, {
    required bool recovery,
  }) async {
    try {
      return await _active.readArchive(id, profileId, code, recovery: recovery);
    } catch (_) {
      throw const VaultAccessException();
    }
  }

  void lock() {
    _revision++;
    cancelCredentialChange();
    cancelEnrollment();
    _session?.close();
    _session = null;
  }
}
