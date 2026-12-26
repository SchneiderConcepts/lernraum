import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../infrastructure/companion_api.dart';
import '../model/messages.dart';

class CompanionSettings extends StatefulWidget {
  const CompanionSettings({super.key, required this.api});
  final CompanionApi api;
  @override
  State<CompanionSettings> createState() => _CompanionSettingsState();
}

class _CompanionSettingsState extends State<CompanionSettings> {
  static const defaults = {
    'port': 11434,
    'requests': 20,
    'tokens': 11000,
    'rate': 100,
    'cents': 5,
  };
  static Map<String, String> get labels => {
    'port': Messages.text(
      'CompanionSettingsState_labels_port',
      channel: MessageChannel.guardian,
    ),
    'requests': Messages.text(
      'CompanionSettingsState_labels_requests',
      channel: MessageChannel.guardian,
    ),
    'tokens': Messages.text(
      'CompanionSettingsState_labels_tokens',
      channel: MessageChannel.guardian,
    ),
    'rate': Messages.text(
      'CompanionSettingsState_labels_rate',
      channel: MessageChannel.guardian,
    ),
    'cents': Messages.text(
      'CompanionSettingsState_labels_cents',
      channel: MessageChannel.guardian,
    ),
  };
  late final _entries = {
    for (final name in CompanionApi.fields)
      name: TextEditingController(
        text: '${widget.api.settings[name] ?? defaults[name]}',
      ),
  };
  late final _model = TextEditingController(
    text: widget.api.settings['model'] as String? ?? '',
  );
  final _key = TextEditingController();
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [..._entries.values, _model, _key]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save(bool enabled) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      if (enabled) {
        await widget.api.configure(
          enabled: true,
          model: _model.text.trim(),
          key: _key.text.trim(),
          limits: {
            for (final entry in _entries.entries)
              entry.key: int.parse(entry.value.text.trim()),
          },
        );
        if (mounted) _key.clear();
      } else {
        await widget.api.disable();
      }
      _message = enabled
          ? Messages.text(
              'CompanionSettingsState_save',
              channel: MessageChannel.guardian,
            )
          : Messages.text(
              'CompanionSettingsState_save_2',
              channel: MessageChannel.guardian,
            );
    } catch (_) {
      _message = Messages.text(
        'CompanionSettingsState_save_3',
        channel: MessageChannel.guardian,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(
      Messages.text(
        'CompanionSettingsState_build',
        channel: MessageChannel.guardian,
      ),
    ),
    children: [
      Text(
        Messages.text(
          'CompanionSettingsState_build_2',
          channel: MessageChannel.guardian,
        ),
      ),
      TextField(
        controller: _model,
        maxLength: 100,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        decoration: InputDecoration(
          labelText: Messages.text(
            'CompanionSettingsState_build_3',
            channel: MessageChannel.guardian,
          ),
        ),
      ),
      TextField(
        controller: _key,
        maxLength: 512,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        decoration: InputDecoration(
          labelText: Messages.text(
            'CompanionSettingsState_build_4',
            channel: MessageChannel.guardian,
          ),
          helperText: Messages.text(
            'CompanionSettingsState_build_5',
            channel: MessageChannel.guardian,
          ),
        ),
      ),
      for (final entry in _entries.entries)
        TextField(
          controller: entry.value,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 8,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: labels[entry.key]),
        ),
      const SizedBox(height: 12),
      ListenableBuilder(
        listenable: widget.api,
        builder: (context, _) {
          final usage = widget.api.usage;
          final status = widget.api.settings['enabled'] == true
              ? Messages.text(
                  'CompanionSettingsState_status',
                  channel: MessageChannel.guardian,
                )
              : widget.api.needsApproval
              ? Messages.text(
                  'CompanionSettingsState_status_2',
                  channel: MessageChannel.guardian,
                )
              : Messages.text(
                  'CompanionSettingsState_status_3',
                  channel: MessageChannel.guardian,
                );
          final cost = NumberFormat(
            '#,##0.000',
            Localizations.localeOf(context).toString(),
          ).format((usage['charge'] as int? ?? 0) / 1000000);
          return Text(
            widget.api.budgetUnavailable
                ? Messages.text(
                    'CompanionSettingsState_build_6',
                    values: {'status': status},
                    channel: MessageChannel.guardian,
                  )
                : Messages.text(
                    'CompanionSettingsState_build_7',
                    values: {
                      'status': status,
                      'value': usage['requests'] ?? 0,
                      'value2': usage['tokens'] ?? 0,
                      'cost': cost,
                      'outputTokens': CompanionApi.outputTokens,
                    },
                    channel: MessageChannel.guardian,
                  ),
          );
        },
      ),
      if (_message != null) Text(_message!),
      Wrap(
        spacing: 8,
        children: [
          FilledButton(
            onPressed: _busy ? null : () => _save(true),
            child: Text(
              Messages.text(
                'CompanionSettingsState_build_8',
                channel: MessageChannel.guardian,
              ),
            ),
          ),
          TextButton(
            onPressed: _busy ? null : () => _save(false),
            child: Text(
              Messages.text(
                'CompanionSettingsState_disable',
                channel: MessageChannel.guardian,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
