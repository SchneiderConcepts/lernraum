import 'package:flutter/material.dart';

import '../controller/break_games_controller.dart';
import '../model/break_game.dart';
import '../model/break_game_text.dart';
import 'break_picture_board.dart';
import 'learning_text.dart';
import 'read_aloud.dart';

class BreakGames extends StatefulWidget {
  const BreakGames({super.key, required this.grade});

  final int grade;

  @override
  State<BreakGames> createState() => _BreakGamesState();
}

class _BreakGamesState extends State<BreakGames> {
  late BreakGamesController _games = BreakGamesController(widget.grade);

  @override
  void didUpdateWidget(BreakGames oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.grade != oldWidget.grade) {
      _games.dispose();
      _games = BreakGamesController(widget.grade);
    }
  }

  @override
  void dispose() {
    _games.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _games,
    builder: (context, _) => switch (_games.game) {
      null => _menu(),
      final game => _game(context, game),
    },
  );

  Widget _menu() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Text(BreakGameText.invitation),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final game in BreakGameKind.values)
            OutlinedButton.icon(
              key: ValueKey(game),
              icon: Icon(switch (game) {
                BreakGameKind.movement => Icons.self_improvement,
                BreakGameKind.numbers => Icons.calculate_outlined,
                BreakGameKind.pictures => Icons.find_in_page_outlined,
                BreakGameKind.story => Icons.headphones,
              }),
              label: Text(BreakGameText.title(game)),
              onPressed: () => _games.open(game),
            ),
        ],
      ),
    ],
  );

  Widget _game(BuildContext context, BreakGameKind game) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          autofocus: true,
          icon: const Icon(Icons.arrow_back),
          label: Text(BreakGameText.allGames),
          onPressed: () => _games.open(null),
        ),
      ),
      Semantics(
        header: true,
        child: Text(
          BreakGameText.title(game),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      switch (game) {
        BreakGameKind.movement => _movement(context),
        BreakGameKind.numbers => _numbers(context),
        BreakGameKind.pictures => _pictures(),
        BreakGameKind.story => _story(),
      },
    ],
  );

  Widget _movement(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Text(BreakGameText.movementPrompt),
      Semantics(
        liveRegion: true,
        child: Text(
          BreakGameText.movement(_games.grade, _games.round),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      _nextButton(BreakGameText.nextMovement),
    ],
  );

  Widget _numbers(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(BreakGameText.numberPrompt),
        Semantics(
          liveRegion: true,
          child: Text(
            _games.number.equation,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in _games.number.choices)
              ChoiceChip(
                label: Text('$value'),
                selected: value == _games.selectedNumber,
                onSelected: (_) => _games.chooseNumber(value),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
          ],
        ),
        _feedback(),
        _nextButton(BreakGameText.nextNumber),
      ],
    );
  }

  Widget _pictures() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Text(BreakGameText.picturePrompt(_games.picture.differenceCount)),
      Semantics(
        liveRegion: true,
        child: Text(BreakGameText.scene(_games.round)),
      ),
      BreakPictureBoard(
        picture: _games.picture,
        foundCell: _games.foundCell,
        onCellPressed: _games.compareCell,
      ),
      _feedback(),
      _nextButton(BreakGameText.nextPicture),
    ],
  );

  Widget _story() {
    final rhythm = _games.rhythm;
    final passage = rhythm
        ? BreakGameText.rhythm(_games.grade)
        : BreakGameText.story(_games.grade);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        FilterChip(
          label: Text(BreakGameText.rhythmChoice),
          selected: rhythm,
          onSelected: _games.chooseRhythm,
          materialTapTargetSize: MaterialTapTargetSize.padded,
        ),
        Text(rhythm ? BreakGameText.rhythmPrompt : BreakGameText.storyPrompt),
        ReadAloud(passage),
        ExpansionTile(
          key: ValueKey(('pause-transcript', rhythm)),
          tilePadding: EdgeInsets.zero,
          title: Text(
            rhythm
                ? BreakGameText.rhythmTranscript
                : BreakGameText.storyTranscript,
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [LearningText.instruction(passage)],
        ),
      ],
    );
  }

  Widget _feedback() => Semantics(
    liveRegion: true,
    child: Text(switch (_games.feedback) {
      BreakGameFeedback.found => BreakGameText.found,
      BreakGameFeedback.same => BreakGameText.same,
      BreakGameFeedback.matched => BreakGameText.matched,
      BreakGameFeedback.anotherNumber => BreakGameText.anotherNumber,
      BreakGameFeedback.complete => BreakGameText.complete,
      null => '',
    }),
  );

  Widget _nextButton(String label) =>
      OutlinedButton(onPressed: _games.next, child: Text(label));
}
