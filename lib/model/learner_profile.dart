final class LearnerProfile {
  const LearnerProfile({
    required this.id,
    required this.name,
    required this.grade,
    this.originalGrade,
  });

  final String id;
  final String name;
  final int grade;
  final int? originalGrade;

  // Existing workspaces use the unqualified area for the original grade.
  String draftArea(String area) =>
      grade == (originalGrade ?? grade) ? area : 'grade-$grade/$area';

  LearnerProfile withGrade(int value) {
    if (value < 1 || value > 4) throw RangeError.range(value, 1, 4);
    return LearnerProfile(
      id: id,
      name: name,
      grade: value,
      originalGrade: originalGrade ?? grade,
    );
  }

  factory LearnerProfile.fromJson(Map<String, dynamic> json) => LearnerProfile(
    id: json['id'] as String,
    name: json['name'] as String,
    grade: json['grade'] as int,
    originalGrade: json['originalGrade'] as int?,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'grade': grade,
    'originalGrade': ?originalGrade,
  };
}
