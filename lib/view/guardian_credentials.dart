import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller/guardian_controller.dart';
import '../model/app_text.dart';
import '../model/messages.dart';

abstract final class CredentialText {
  static String get copy =>
      Messages.text('CredentialText_copy', channel: MessageChannel.guardian);
  static String get copied =>
      Messages.text('CredentialText_copied', channel: MessageChannel.guardian);
  static String get copyFailed => Messages.text(
    'CredentialText_copyFailed',
    channel: MessageChannel.guardian,
  );
  static String get restart =>
      Messages.text('CredentialText_restart', channel: MessageChannel.guardian);
  static String get restartConfirm => Messages.text(
    'CredentialText_restartConfirm',
    channel: MessageChannel.guardian,
  );
  static String get restartApproval => Messages.text(
    'CredentialText_restartApproval',
    channel: MessageChannel.guardian,
  );
  static String get restartExplain => Messages.text(
    'CredentialText_restartExplain',
    channel: MessageChannel.guardian,
  );
  static String get restartSaved => Messages.text(
    'CredentialText_restartSaved',
    channel: MessageChannel.guardian,
  );
  static String get management => Messages.text(
    'CredentialText_management',
    channel: MessageChannel.guardian,
  );
  static String get recoveryMissing => Messages.text(
    'CredentialText_recoveryMissing',
    channel: MessageChannel.guardian,
  );
  static String get recoveryAvailable => Messages.text(
    'CredentialText_recoveryAvailable',
    channel: MessageChannel.guardian,
  );
  static String get recoveryUnknown => Messages.text(
    'CredentialText_recoveryUnknown',
    channel: MessageChannel.guardian,
  );
  static String get replaceRecovery => Messages.text(
    'CredentialText_replaceRecovery',
    channel: MessageChannel.guardian,
  );
  static String get recoverySaved => Messages.text(
    'CredentialText_recoverySaved',
    channel: MessageChannel.guardian,
  );
  static String get accessSaved => Messages.text(
    'CredentialText_accessSaved',
    channel: MessageChannel.guardian,
  );
  static String get recoveryUsed => Messages.text(
    'CredentialText_recoveryUsed',
    channel: MessageChannel.guardian,
  );
  static String get denied =>
      Messages.text('CredentialText_denied', channel: MessageChannel.guardian);
  static String get confirmation => Messages.text(
    'CredentialText_confirmation',
    channel: MessageChannel.guardian,
  );
  static String get confirmDenied => Messages.text(
    'CredentialText_confirmDenied',
    channel: MessageChannel.guardian,
  );
  static String get save =>
      Messages.text('CredentialText_save', channel: MessageChannel.guardian);
  static String get existingCode => Messages.text(
    'CredentialText_existingCode',
    channel: MessageChannel.guardian,
  );
  static String get existingRecovery => Messages.text(
    'CredentialText_existingRecovery',
    channel: MessageChannel.guardian,
  );

  static String title(CredentialChange change) => switch (change) {
    CredentialChange.access => Messages.text(
      'CredentialText_title_access',
      channel: MessageChannel.guardian,
    ),
    CredentialChange.recovery => Messages.text(
      'CredentialText_title_recovery',
      channel: MessageChannel.guardian,
    ),
    CredentialChange.restore => Messages.text(
      'CredentialText_title_restore',
      channel: MessageChannel.guardian,
    ),
  };

  static String instructions(CredentialChange change) => switch (change) {
    CredentialChange.access => Messages.text(
      'CredentialText_instructions_access',
      channel: MessageChannel.guardian,
    ),
    CredentialChange.recovery => Messages.text(
      'CredentialText_instructions_recovery',
      channel: MessageChannel.guardian,
    ),
    CredentialChange.restore => Messages.text(
      'CredentialText_instructions_restore',
      channel: MessageChannel.guardian,
    ),
  };
}

class GeneratedCode extends StatelessWidget {
  const GeneratedCode(this.code, {super.key});
  final String code;

  Future<void> _copy(BuildContext context) async {
    String message;
    try {
      await Clipboard.setData(ClipboardData(text: code));
      message = CredentialText.copied;
    } catch (_) {
      message = CredentialText.copyFailed;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SelectionArea(
        child: Text(code, style: Theme.of(context).textTheme.titleLarge),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => _copy(context),
        icon: const Icon(Icons.copy),
        label: Text(CredentialText.copy),
      ),
    ],
  );
}

class GuardianCredentialForm extends StatefulWidget {
  const GuardianCredentialForm({
    required this.change,
    required this.code,
    required this.submit,
    required this.cancel,
    super.key,
  });

  final CredentialChange change;
  final String code;
  final Future<void> Function(String current, String confirmation) submit;
  final VoidCallback cancel;

  @override
  State<GuardianCredentialForm> createState() => _GuardianCredentialFormState();
}

class _GuardianCredentialFormState extends State<GuardianCredentialForm> {
  final _current = TextEditingController();
  final _confirmation = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _current.clear();
    _confirmation.clear();
    _current.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final confirmation = _confirmation.text.trim();
    if (confirmation != widget.code) {
      setState(() => _error = CredentialText.confirmDenied);
      return;
    }
    final current = _current.text.trim();
    _current.clear();
    _confirmation.clear();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.submit(current, confirmation);
    } catch (_) {
      if (mounted) setState(() => _error = CredentialText.denied);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(TextEditingController controller, String label) => TextField(
    controller: controller,
    enabled: !_busy,
    obscureText: true,
    autocorrect: false,
    enableSuggestions: false,
    enableIMEPersonalizedLearning: false,
    keyboardType: TextInputType.visiblePassword,
    decoration: InputDecoration(labelText: label),
  );

  @override
  Widget build(BuildContext context) => AutofillGroup(
    onDisposeAction: AutofillContextAction.cancel,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            CredentialText.title(widget.change),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 12),
        Text(CredentialText.instructions(widget.change)),
        const SizedBox(height: 12),
        GeneratedCode(widget.code),
        const SizedBox(height: 12),
        _field(
          _current,
          widget.change == CredentialChange.restore
              ? CredentialText.existingRecovery
              : CredentialText.existingCode,
        ),
        _field(_confirmation, CredentialText.confirmation),
        if (_error case final error?)
          Semantics(liveRegion: true, child: Text(error)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(CredentialText.save),
            ),
            TextButton(
              onPressed: _busy ? null : widget.cancel,
              child: Text(AppText.guardianCancel),
            ),
          ],
        ),
      ],
    ),
  );
}
