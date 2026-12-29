import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller/guardian_controller.dart';
import '../model/app_text.dart';
import '../model/learner_profile.dart';
import '../model/messages.dart';
import '../model/profile_personalization.dart';

abstract final class MaintenanceText {
  static String get title =>
      Messages.text('MaintenanceText_title', channel: MessageChannel.guardian);
  static String get export =>
      Messages.text('MaintenanceText_export', channel: MessageChannel.guardian);
  static String get import =>
      Messages.text('MaintenanceText_import', channel: MessageChannel.guardian);
  static String get code =>
      Messages.text('MaintenanceText_code', channel: MessageChannel.guardian);
  static String get payload => Messages.text(
    'MaintenanceText_payload',
    channel: MessageChannel.guardian,
  );
  static String get copied =>
      Messages.text('MaintenanceText_copied', channel: MessageChannel.guardian);
  static String get caution => Messages.text(
    'MaintenanceText_caution',
    channel: MessageChannel.guardian,
  );
  static String get delete =>
      Messages.text('MaintenanceText_delete', channel: MessageChannel.guardian);
  static String get confirm => Messages.text(
    'MaintenanceText_confirm',
    channel: MessageChannel.guardian,
  );
  static String get done =>
      Messages.text('MaintenanceText_done', channel: MessageChannel.guardian);
  static String get failed =>
      Messages.text('MaintenanceText_failed', channel: MessageChannel.guardian);
  static String get deleteProfile => Messages.text(
    'MaintenanceText_deleteProfile',
    channel: MessageChannel.guardian,
  );
  static String get confirmProfile => Messages.text(
    'MaintenanceText_confirmProfile',
    channel: MessageChannel.guardian,
  );
  static String describeRemoval(String name) => Messages.text(
    'MaintenanceText_describeRemoval',
    values: {'name': name},
    channel: MessageChannel.guardian,
  );
  static String get profileDone => Messages.text(
    'MaintenanceText_profileDone',
    channel: MessageChannel.guardian,
  );
  static String get profileFailed => Messages.text(
    'MaintenanceText_profileFailed',
    channel: MessageChannel.guardian,
  );
}

class ProfileMaintenance extends StatefulWidget {
  const ProfileMaintenance({
    super.key,
    required this.controller,
    required this.profile,
    required this.create,
    required this.onHistory,
    required this.onDeleted,
    required this.onImported,
    this.deleteProfile,
    this.personalization,
    this.restorePersonalization,
    this.profileLabel,
  });
  final GuardianController controller;
  final LearnerProfile? profile;
  final ImportProfile create;
  final ProfilePersonalization? Function(String)? personalization;
  final Future<void> Function(String, ProfilePersonalization)?
  restorePersonalization;
  final HistoryChanged onHistory;
  final VoidCallback onDeleted, onImported;
  final Future<void> Function(String)? deleteProfile;
  final String? profileLabel;
  @override
  State<ProfileMaintenance> createState() => _ProfileMaintenanceState();
}

class _ProfileMaintenanceState extends State<ProfileMaintenance> {
  final _code = TextEditingController(), _payload = TextEditingController();
  bool _confirm = false, _busy = false;
  bool _confirmProfile = false;
  String? _message;
  @override
  void dispose() {
    _code.dispose();
    _payload.dispose();
    super.dispose();
  }

  Future<void> _act(Future<void> Function() action, {String? failure}) async {
    if (_busy || !widget.controller.isUnlocked) return;
    setState(() {
      _busy = true;
      _message = null;
      _confirm = false;
      _confirmProfile = false;
    });
    try {
      await action();
    } catch (_) {
      _message = failure ?? MaintenanceText.failed;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(MaintenanceText.title),
    children: [
      Text(MaintenanceText.caution),
      if (widget.profile case final profile?) ...[
        OutlinedButton(
          onPressed: _busy
              ? null
              : () => _act(() async {
                  final data = await widget.controller.exportProfile(
                    profile,
                    personalization: widget.personalization?.call(profile.id),
                  );
                  if (!mounted || !widget.controller.isUnlocked) return;
                  await Clipboard.setData(ClipboardData(text: data.payload));
                  _message = '${MaintenanceText.copied}\n${data.code}';
                }),
          child: Text(MaintenanceText.export),
        ),
        if (_confirm) ...[
          Text(MaintenanceText.confirm),
          TextButton(
            onPressed: () => setState(() => _confirm = false),
            child: Text(AppText.guardianCancel),
          ),
          FilledButton(
            onPressed: () => _act(() async {
              final historyChanged = widget.onHistory;
              await widget.controller.deleteReport(profile.id);
              await historyChanged(profile.id, const []);
              if (!mounted) return;
              _message = MaintenanceText.done;
              widget.onDeleted();
            }),
            child: Text(MaintenanceText.delete),
          ),
        ] else
          TextButton(
            onPressed: _busy || _confirmProfile
                ? null
                : () => setState(() => _confirm = true),
            child: Text(MaintenanceText.delete),
          ),
        if (widget.deleteProfile case final delete?) ...[
          if (_confirmProfile) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                MaintenanceText.describeRemoval(
                  widget.profileLabel ?? profile.name,
                ),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _confirmProfile = false),
              child: Text(AppText.guardianCancel),
            ),
            FilledButton(
              onPressed: () => _act(
                () => delete(profile.id),
                failure: MaintenanceText.profileFailed,
              ),
              child: Text(MaintenanceText.confirmProfile),
            ),
          ] else
            TextButton(
              onPressed: _busy || _confirm
                  ? null
                  : () => setState(() => _confirmProfile = true),
              child: Text(MaintenanceText.deleteProfile),
            ),
        ],
      ],
      if (_message != null) Semantics(liveRegion: true, child: Text(_message!)),
      for (final input in [_payload, _code])
        TextField(
          controller: input,
          enabled: !_busy,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          decoration: InputDecoration(
            labelText: input == _code
                ? MaintenanceText.code
                : MaintenanceText.payload,
          ),
        ),
      FilledButton(
        onPressed: _busy
            ? null
            : () => _act(() async {
                final data = _payload.text.trim(), code = _code.text.trim();
                _payload.clear();
                _code.clear();
                await widget.controller.importProfile(
                  data,
                  code,
                  widget.create,
                  restore: widget.restorePersonalization,
                  onHistory: widget.onHistory,
                );
                if (mounted) widget.onImported();
              }),
        child: Text(MaintenanceText.import),
      ),
    ],
  );
}
