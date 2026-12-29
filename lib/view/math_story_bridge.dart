import 'focus_steps.dart';
import 'practice_sheet.dart';
import 'learning_text.dart';

import 'package:flutter/material.dart';

import '../model/math_story.dart';
import '../model/messages.dart';
import 'read_aloud.dart';

abstract final class MathStoryText {
  static String get open => Messages.text('MathStoryText_open');
  static String get title => Messages.text('MathStoryText_title');
  static String get original => Messages.text('MathStoryText_original');
  static String get question => Messages.text('MathStoryText_question');
  static String get action => Messages.text('MathStoryText_action');
  static String get foundQuestion =>
      Messages.text('MathStoryText_foundQuestion');
  static String get foundAction => Messages.text('MathStoryText_foundAction');
  static String get otherQuestion =>
      Messages.text('MathStoryText_otherQuestion');
  static String get otherAction => Messages.text('MathStoryText_otherAction');
  static String get next => Messages.text('MathStoryText_next');
  static String get bringAlong => Messages.text('MathStoryText_bringAlong');
  static String get leave => Messages.text('MathStoryText_leave');
  static String spoken(String key) =>
      Messages.text('MathStoryText_$key', channel: MessageChannel.instruction);
}

class MathStoryBridge extends StatefulWidget {
  const MathStoryBridge(this.story, {super.key});

  final MathStory story;

  @override
  State<MathStoryBridge> createState() => _MathStoryBridgeState();
}

class _MathStoryBridgeState extends State<MathStoryBridge> {
  int? _started;
  int _step = 0;
  int _attempt = 0;
  bool? _found;

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final theme = Theme.of(context);
    final labels = _step == 0
        ? (
            MathStoryText.question,
            MathStoryText.foundQuestion,
            MathStoryText.otherQuestion,
          )
        : (
            MathStoryText.action,
            MathStoryText.foundAction,
            MathStoryText.otherAction,
          );
    return Scaffold(
      appBar: AppBar(title: Text(MathStoryText.title)),
      body: PracticeSheet(
        width: 620,
        tip: _step == 0
            ? 'question'
            : _step == 1
            ? 'action'
            : null,
        activity: 'reading',
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(18),
          children: [
            ExpansionTile(
              title: Row(
                children: [
                  Expanded(child: Text(MathStoryText.original)),
                  ReadAloud(story.original, compact: true),
                ],
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [
                LearningText.instruction(
                  story.original,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_step < 2) ...[
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(labels.$1, style: theme.textTheme.titleLarge),
              ),
              ReadAloud(
                MathStoryText.spoken(_step == 0 ? 'question' : 'action'),
                lesson: true,
                autoStart: _found == null,
                autoKey: _step,
              ),
              const SizedBox(height: 8),
              if (stepByStep(context) && _started != _step)
                StartStep(() => setState(() => _started = _step))
              else
                for (final (index, sentence) in story.sentences.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: ValueKey('story-sentence-$index'),
                            style: OutlinedButton.styleFrom(
                              alignment: AlignmentDirectional.centerStart,
                              minimumSize: const Size.fromHeight(48),
                              padding: const EdgeInsets.all(12),
                            ),
                            onPressed: () => setState(() {
                              _attempt++;
                              _found =
                                  index ==
                                  (_step == 0
                                      ? story.questionIndex
                                      : story.actionIndex);
                            }),
                            child: LearningText.instruction(sentence),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ReadAloud(sentence, compact: true, autoKey: _step),
                      ],
                    ),
                  ),
              if (_found case final found?) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(found ? labels.$2 : labels.$3),
                ),
                ReadAloud(
                  MathStoryText.spoken(
                    _step == 0
                        ? (found ? 'foundQuestion' : 'otherQuestion')
                        : (found ? 'foundAction' : 'otherAction'),
                  ),
                  autoStart: true,
                  autoKey: _attempt,
                  compact: true,
                ),
              ],
              if (_found == true)
                Align(
                  alignment: Alignment.center,
                  child: FilledButton(
                    onPressed: () => setState(() {
                      _step++;
                      _found = null;
                    }),
                    child: Text(MathStoryText.next),
                  ),
                ),
            ] else ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  MathStoryText.bringAlong,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              ReadAloud(
                MathStoryText.spoken('bringAlong'),
                lesson: true,
                autoStart: true,
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(MathStoryText.leave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
