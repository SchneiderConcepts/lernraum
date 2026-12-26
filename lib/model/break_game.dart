enum BreakGameKind { movement, numbers, pictures, story }

enum BreakPictureItem {
  tree,
  flower,
  bird,
  sunshine,
  cloud,
  grass,
  leaf,
  bee,
  rain,
  basket,
  egg,
  cookie,
  iceCream,
  fridge,
  cake,
  pizza,
  glass,
  cup,
}

typedef BreakPictureCell = ({BreakPictureItem first, BreakPictureItem second});

final class BreakPicture {
  const BreakPicture(this.columns, this.cells);

  final int columns;
  final List<BreakPictureCell> cells;

  bool differsAt(int index) => cells[index].first != cells[index].second;

  int get differenceCount =>
      cells.where((cell) => cell.first != cell.second).length;
}

final class BreakNumberRound {
  const BreakNumberRound(this.equation, this.choices, this.answer);

  final String equation;
  final List<int> choices;
  final int answer;
}

abstract final class BreakGameCatalog {
  static const movementRoundCount = 3;
  static const pictureRoundCount = 2;
  static const storyRoundCount = 1;

  static const _numberRounds = [
    [
      BreakNumberRound('2 + □ = 5', [2, 3, 4], 3),
      BreakNumberRound('6 − □ = 4', [1, 3, 2], 2),
      BreakNumberRound('□ + 4 = 9', [5, 6, 4], 5),
    ],
    [
      BreakNumberRound('24 + □ = 32', [8, 6, 9], 8),
      BreakNumberRound('□ − 9 = 35', [46, 44, 43], 44),
      BreakNumberRound('4 × □ = 12', [2, 4, 3], 3),
    ],
    [
      BreakNumberRound('7 × □ = 42', [5, 6, 8], 6),
      BreakNumberRound('□ ÷ 4 = 9', [32, 40, 36], 36),
      BreakNumberRound('83 + □ = 120', [37, 27, 47], 37),
    ],
    [
      BreakNumberRound('144 ÷ □ = 12', [12, 14, 11], 12),
      BreakNumberRound('25 × □ = 175', [6, 8, 7], 7),
      BreakNumberRound('□ − 375 = 628', [993, 1003, 1013], 1003),
    ],
  ];

  static int level(int grade) => grade.clamp(1, 4);

  static List<BreakNumberRound> numbersFor(int grade) =>
      _numberRounds[level(grade) - 1];

  static BreakPicture pictureFor(int grade, int round) {
    final level = BreakGameCatalog.level(grade);
    final scene = _scenes[round];
    return BreakPicture(level == 1 ? 3 : 4, [
      for (final (index, cell) in scene.indexed)
        if (level != 1 || index < 6)
          (
            first: cell.first,
            second: cell.changeAt <= level ? cell.second : cell.first,
          ),
    ]);
  }

  static const _scenes = [
    [
      (
        first: BreakPictureItem.sunshine,
        second: BreakPictureItem.cloud,
        changeAt: 3,
      ),
      (first: BreakPictureItem.bird, second: BreakPictureItem.bee, changeAt: 2),
      (
        first: BreakPictureItem.tree,
        second: BreakPictureItem.tree,
        changeAt: 5,
      ),
      (
        first: BreakPictureItem.grass,
        second: BreakPictureItem.grass,
        changeAt: 5,
      ),
      (
        first: BreakPictureItem.flower,
        second: BreakPictureItem.leaf,
        changeAt: 1,
      ),
      (
        first: BreakPictureItem.tree,
        second: BreakPictureItem.tree,
        changeAt: 5,
      ),
      (
        first: BreakPictureItem.cloud,
        second: BreakPictureItem.rain,
        changeAt: 4,
      ),
      (
        first: BreakPictureItem.grass,
        second: BreakPictureItem.grass,
        changeAt: 5,
      ),
    ],
    [
      (
        first: BreakPictureItem.basket,
        second: BreakPictureItem.basket,
        changeAt: 5,
      ),
      (
        first: BreakPictureItem.cookie,
        second: BreakPictureItem.pizza,
        changeAt: 4,
      ),
      (first: BreakPictureItem.egg, second: BreakPictureItem.cup, changeAt: 1),
      (
        first: BreakPictureItem.iceCream,
        second: BreakPictureItem.iceCream,
        changeAt: 5,
      ),
      (
        first: BreakPictureItem.fridge,
        second: BreakPictureItem.fridge,
        changeAt: 5,
      ),
      (first: BreakPictureItem.cup, second: BreakPictureItem.cup, changeAt: 5),
      (
        first: BreakPictureItem.pizza,
        second: BreakPictureItem.cake,
        changeAt: 2,
      ),
      (
        first: BreakPictureItem.glass,
        second: BreakPictureItem.fridge,
        changeAt: 3,
      ),
    ],
  ];
}
