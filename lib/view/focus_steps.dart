import 'package:flutter/material.dart';

import '../model/messages.dart';
import 'read_aloud.dart';

bool stepByStep(BuildContext context) =>
    SpeechScope.of(context)?.preferences.focusSteps == true;

class StartStep extends StatelessWidget {
  const StartStep(this.start, {super.key});
  final VoidCallback start;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: FilledButton.icon(
      key: const ValueKey('start-step'),
      onPressed: start,
      icon: const Icon(Icons.arrow_forward),
      label: Text(Messages.text('FocusSteps_start')),
    ),
  );
}

// Keep the prompt scrollable from its beginning, even with large type.
class StepViewport extends StatelessWidget {
  const StepViewport({required this.child, this.action, super.key});
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: child),
      if (action != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: action,
        ),
    ],
  );
}

// Reveal only newly inserted actions. Rebuilds and manual scrolling must not
// repeatedly move the viewport, and screen reader focus stays with the user.
class RevealAction extends StatefulWidget {
  const RevealAction(
    this.child, {
    this.fromStart = false,
    this.enabled = true,
    super.key,
  });
  final bool fromStart, enabled;
  final Widget child;

  @override
  State<RevealAction> createState() => _RevealActionState();
}

class _RevealActionState extends State<RevealAction> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !widget.enabled ||
          ModalRoute.isCurrentOf(context) == false) {
        return;
      }
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: widget.fromStart
            ? ScrollPositionAlignmentPolicy.explicit
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class StepContent extends StatefulWidget {
  const StepContent({required this.children, super.key});
  final List<Widget> children;
  @override
  State<StepContent> createState() => _StepContentState();
}

class _StepContentState extends State<StepContent> {
  bool _ready = false;
  @override
  Widget build(BuildContext context) => stepByStep(context) && !_ready
      ? StartStep(() => setState(() => _ready = true))
      : Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.children,
        );
}
