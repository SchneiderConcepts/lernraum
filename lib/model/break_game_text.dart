import 'break_game.dart';
import 'messages.dart';

abstract final class BreakGameText {
  static String _text(String key, {Map<String, Object?> values = const {}}) =>
      Messages.text('BreakGameText_$key', values: values);

  static String get invitation => _text('invitation');
  static String get allGames => _text('allGames');
  static String get nextMovement => _text('nextMovement');
  static String get nextNumber => _text('nextNumber');
  static String get nextPicture => _text('nextPicture');
  static String get movementPrompt => _text('movementPrompt');
  static String get numberPrompt => _text('numberPrompt');
  static String get storyPrompt => _text('storyPrompt');
  static String get storyTranscript => _text('storyTranscript');
  static String get rhythmChoice => _text('rhythmChoice');
  static String get rhythmPrompt => _text('rhythmPrompt');
  static String get rhythmTranscript => _text('rhythmTranscript');
  static String get same => _text('same');
  static String get found => _text('found');
  static String get complete => _text('complete');
  static String get matched => _text('matched');
  static String get anotherNumber => _text('anotherNumber');

  static String picturePrompt(int differenceCount) => differenceCount == 1
      ? _text('picturePrompt_1')
      : _text('picturePrompt_many', values: {'count': differenceCount});

  static String title(BreakGameKind game) => _text('title_${game.name}');

  static String scene(int round) => _text('scene_$round');

  static String pictureTitle(bool interactive) =>
      _text(interactive ? 'secondPicture' : 'firstPicture');

  static String cellLabel(int row, int column, BreakPictureItem item) => _text(
    'cellLabel',
    values: {'row': row, 'column': column, 'item': _text('item_${item.name}')},
  );

  static String movement(int grade, int round) =>
      _text('movement_${grade}_${round == 2 ? '_' : round}');

  static String story(int grade) => Messages.text(
    'BreakGameText_story_$grade',
    channel: MessageChannel.instruction,
  );

  static String rhythm(int grade) => Messages.text(
    'BreakGameText_rhythm_$grade',
    channel: MessageChannel.instruction,
  );
}
