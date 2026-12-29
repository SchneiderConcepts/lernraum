import '../model/number_discovery.dart';
import 'read_aloud.dart';
import 'focus_steps.dart';
import 'learning_layout.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/number_discovery_text.dart';

class DiscoveryNumberEntry extends StatefulWidget {
  const DiscoveryNumberEntry({
    super.key,
    required this.label,
    required this.action,
    required this.maximum,
    required this.onSubmit,
    this.initial,
    this.onEdit,
    this.minimum = 0,
  });

  final VoidCallback? onEdit;
  final String label;
  final String action;
  final int maximum;
  final int? initial;
  final int minimum;
  final ValueChanged<int> onSubmit;

  @override
  State<DiscoveryNumberEntry> createState() => _DiscoveryNumberEntryState();
}

class _DiscoveryNumberEntryState extends State<DiscoveryNumberEntry> {
  final _form = GlobalKey<FormState>();
  late String _entry = widget.initial?.toString() ?? '';

  void _submit() {
    if (_form.currentState!.validate()) widget.onSubmit(int.parse(_entry));
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Wrap(
      alignment: wideLesson(context)
          ? WrapAlignment.center
          : WrapAlignment.start,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        SizedBox(
          width: 280,
          child: TextFormField(
            initialValue: _entry,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: widget.label,
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(
                widget.maximum.toString().length,
              ),
            ],
            validator: (text) {
              final number = int.tryParse(text ?? '');
              if (number != null &&
                  number >= widget.minimum &&
                  number <= widget.maximum) {
                return null;
              }
              return NumberDiscoveryText.text(
                'range',
                values: {'minimum': widget.minimum, 'maximum': widget.maximum},
              );
            },
            onChanged: (value) {
              _entry = value;
              widget.onEdit?.call();
            },
            onFieldSubmitted: (_) => _submit(),
          ),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.action)),
      ],
    ),
  );
}

class DiscoveryFeedback extends StatefulWidget {
  const DiscoveryFeedback(this.result, {this.prefix = '', super.key});

  final DiscoveryResult? result;
  final String prefix;

  @override
  State<DiscoveryFeedback> createState() => _DiscoveryFeedbackState();
}

class _DiscoveryFeedbackState extends State<DiscoveryFeedback> {
  Object _attempt = Object();

  @override
  void didUpdateWidget(DiscoveryFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.result != oldWidget.result) _attempt = Object();
  }

  @override
  Widget build(BuildContext context) {
    final key = widget.result?.name;
    if (key == null) return const SizedBox.shrink();
    return RevealAction(
      key: ValueKey(key),
      Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text('${widget.prefix}${NumberDiscoveryText.text(key)}'),
            ),
          ),
          ReadAloud(
            NumberDiscoveryText.instruction(key),
            compact: true,
            autoStart: true,
            autoKey: _attempt,
          ),
        ],
      ),
    );
  }
}
