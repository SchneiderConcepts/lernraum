final class DotPattern {
  const DotPattern(this.groups);

  final List<DotGroup> groups;

  int get total => groups.fold(0, (total, group) => total + group.total);
  bool matches(int amount) => amount == total;

  static const small = [
    DotPattern([
      DotGroup(2, ['10', '01']),
    ]),
    DotPattern([
      DotGroup(3, ['100', '010', '001']),
    ]),
    DotPattern([
      DotGroup(2, ['11', '11']),
    ]),
    DotPattern([
      DotGroup(3, ['101', '000', '000']),
    ]),
    DotPattern([
      DotGroup(3, ['101', '010', '101']),
    ]),
  ];

  static const grouped = [
    DotPattern([
      DotGroup(3, ['111', '111']),
      DotGroup(3, ['110', '000']),
    ]),
    DotPattern([
      DotGroup(3, ['111', '111']),
      DotGroup(3, ['101', '010']),
    ]),
    DotPattern([
      DotGroup(3, ['111', '111']),
      DotGroup(3, ['100', '000']),
    ]),
    DotPattern([
      DotGroup(3, ['111', '111']),
      DotGroup(3, ['111', '111']),
    ]),
    DotPattern([
      DotGroup(3, ['111', '010']),
      DotGroup(3, ['101', '101']),
    ]),
  ];
}

final class DotGroup {
  const DotGroup(this.columns, this.rows);

  final int columns;
  final List<String> rows;

  bool isFilled(int row, int column) => rows[row][column] == '1';
  int get total => rows.join().codeUnits.where((cell) => cell == 49).length;
}
