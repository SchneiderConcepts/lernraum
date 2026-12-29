import 'focus_steps.dart';
import '../controller/practice_cursor.dart';
import '../model/messages.dart';
import 'practice_sheet.dart';

import 'package:flutter/material.dart';

import '../controller/language_foundations_controller.dart';
import '../model/language_foundations.dart';
import 'language_foundations_text.dart';
import 'learning_layout.dart';
import 'learning_text.dart';
import 'read_aloud.dart';

class LanguageFoundationsPage extends StatefulWidget {
  const LanguageFoundationsPage({
    required this.grade,
    this.cursor,
    this.onSolved,
    super.key,
  });

  final int grade;
  final PracticeCursor? cursor;
  final VoidCallback? onSolved;

  @override
  State<LanguageFoundationsPage> createState() =>
      _LanguageFoundationsPageState();
}

class _LanguageFoundationsPageState extends State<LanguageFoundationsPage> {
  late final _controller = LanguageFoundationsController(
    widget.grade,
    cursor: widget.cursor,
    onSolved: widget.onSolved,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: Text(LanguageFoundationsText.title)),
      body: PracticeSheet(
        tip: _controller.topic?.name,
        activity: _controller.topic?.name ?? 'words',
        child: switch (_controller.exercise) {
          final exercise? => _exercise(exercise),
          null => _topics(),
        },
      ),
    ),
  );

  Widget _topics() => ListView(
    shrinkWrap: true,
    key: const ValueKey('language-foundations-topics'),
    padding: learningPagePadding(context),
    children: [
      Semantics(
        header: true,
        child: Text(
          LanguageFoundationsText.topic,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      const SizedBox(height: 12),
      LearningFields(
        children: [
          for (final topic in FoundationTopic.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton.tonalIcon(
                icon: Icon(switch (topic) {
                  FoundationTopic.sounds => Icons.record_voice_over_outlined,
                  FoundationTopic.syllables => Icons.music_note_outlined,
                  FoundationTopic.wordFamilies => Icons.hub_outlined,
                  FoundationTopic.listening => Icons.headphones_rounded,
                }),
                key: ValueKey('language-foundations-topic-${topic.name}'),
                onPressed: () => _controller.open(topic),
                label: Text(LanguageFoundationsText.topicLabel(topic)),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _exercise(FoundationExercise exercise) {
    final phase = _controller.phase;
    if (phase == FoundationPhase.feedback) {
      return ListView(
        shrinkWrap: true,
        key: ValueKey((exercise.id, phase)),
        padding: learningPagePadding(context),
        children: [
          _feedback(exercise),
          TextButton(
            onPressed: _controller.closeTopic,
            child: Text(LanguageFoundationsText.topics),
          ),
        ],
      );
    }
    return ListView(
      shrinkWrap: true,
      key: ValueKey((exercise.id, phase)),
      padding: learningPagePadding(context),
      children: [
        _StepIndicator(phase: phase),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: lessonAxis(context),
          spacing: 12,
          children: [
            if (phase == FoundationPhase.study) ...[
              _instruction(exercise.instruction),
              ReadAloud(
                '${exercise.instruction} ${exercise.passage}',
                key: ValueKey('${exercise.id}-study'),
                lesson: true,
                autoStart: true,
                autoKey: '${exercise.id}-study',
              ),
            ] else ...[
              _instruction(exercise.question),
              if (phase == FoundationPhase.choose)
                ReadAloud(
                  exercise.question,
                  playLabel: exercise.topic == FoundationTopic.listening
                      ? Messages.text(
                          'Practice_hearQuestion',
                          channel: MessageChannel.help,
                        )
                      : null,
                  key: ValueKey('${exercise.id}-question'),
                  lesson: true,
                  autoStart: true,
                  autoKey: '${exercise.id}-question',
                ),
              if (phase == FoundationPhase.choose &&
                  exercise.topic == FoundationTopic.listening)
                ReadAloud(
                  exercise.passage,
                  playLabel: Messages.text(
                    'Practice_hearStory',
                    channel: MessageChannel.help,
                  ),
                  lesson: true,
                  key: ValueKey('${exercise.id}-repeat-passage'),
                ),
            ],
            if (exercise.topic != FoundationTopic.syllables)
              Align(
                alignment: Alignment.center,
                child: OutlinedButton.icon(
                  key: const ValueKey('language-foundations-cards'),
                  onPressed: _controller.toggleCards,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(
                    _controller.cardsVisible
                        ? LanguageFoundationsText.hideCards
                        : LanguageFoundationsText.showCards,
                  ),
                ),
              ),
            if (_controller.cardsVisible) _VisualCards(cards: exercise.cards),
            switch (phase) {
              FoundationPhase.study => FilledButton(
                onPressed: _controller.beginQuestion,
                child: Text(LanguageFoundationsText.question),
              ),
              FoundationPhase.choose => _options(exercise),
              FoundationPhase.feedback => _feedback(exercise),
            },
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.center,
          child: TextButton(
            onPressed: _controller.closeTopic,
            child: Text(LanguageFoundationsText.topics),
          ),
        ),
      ],
    );
  }

  Widget _instruction(String text) => Semantics(
    header: true,
    child: LearningText.instruction(
      text,
      style: Theme.of(context).textTheme.titleLarge,
    ),
  );

  Widget _options(FoundationExercise lesson) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RadioGroup<int>(
        groupValue: _controller.choice,
        onChanged: (choice) {
          _controller.select(choice);
          if (lesson.topic == FoundationTopic.syllables) _controller.check();
        },
        child: Column(
          children: [
            for (final (index, option) in lesson.options.indexed)
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<int>(
                      key: ValueKey('language-foundations-option-$index'),
                      value: index,
                      contentPadding: EdgeInsets.zero,
                      title: LearningText.instruction(option),
                    ),
                  ),
                  ReadAloud(
                    option,
                    key: ValueKey('${lesson.id}-option-$index'),
                    compact: true,
                  ),
                ],
              ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      if (lesson.topic != FoundationTopic.syllables)
        RevealAction(
          key: ValueKey(_controller.canCheck),
          enabled: _controller.canCheck,
          FilledButton(
            onPressed: _controller.canCheck ? _controller.check : null,
            child: Text(LanguageFoundationsText.check),
          ),
        ),
    ],
  );

  Widget _feedback(FoundationExercise exercise) {
    final correct = _controller.correct == true;
    final status = Messages.text(correct ? "Trail_yes" : "Trail_no");
    final feedback = correct ? exercise.explanation : exercise.hint;
    final responseType = correct ? 'solution' : 'hint';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Icon(correct ? Icons.check_circle : Icons.refresh, size: 48),
        Semantics(liveRegion: true, child: _instruction(status)),
        Semantics(
          liveRegion: true,
          child: LearningText.instruction(
            feedback,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        ReadAloud(
          '$status $feedback',
          key: ValueKey('${exercise.id}-$responseType'),
          lesson: true,
          autoStart: true,
          autoKey: '${exercise.id}-$responseType',
        ),
        FilledButton(
          onPressed: correct ? _controller.next : _controller.retry,
          child: Text(
            !correct
                ? LanguageFoundationsText.retry
                : _controller.hasNext
                ? LanguageFoundationsText.next
                : Messages.text(
                    'Trail_next',
                    values: {
                      'name': LanguageFoundationsText.topicLabel(
                        _controller.following,
                      ),
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.phase});

  final FoundationPhase phase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          LanguageFoundationsText.stage(phase),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 145,
          child: LinearProgressIndicator(
            value: (phase.index + 1) / FoundationPhase.values.length,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ],
    );
  }
}

class _VisualCards extends StatelessWidget {
  const _VisualCards({required this.cards});

  final List<FoundationCard> cards;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final card in cards)
          LearningSurface(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                if (card.picture case final picture?)
                  ExcludeSemantics(child: Icon(_icon(picture), size: 36)),
                LearningText.instruction(
                  card.text,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
      ],
    );
  }

  IconData _icon(FoundationPicture picture) => switch (picture) {
    FoundationPicture.home => Icons.home_outlined,
    FoundationPicture.door => Icons.door_front_door_outlined,
    FoundationPicture.chair => Icons.chair_alt_outlined,
    FoundationPicture.umbrella => Icons.beach_access_outlined,
    FoundationPicture.tree => Icons.park_outlined,
    FoundationPicture.clock => Icons.schedule_outlined,
    FoundationPicture.book => Icons.book_outlined,
    FoundationPicture.bicycle => Icons.directions_bike_outlined,
    FoundationPicture.note => Icons.notes_outlined,
  };
}
