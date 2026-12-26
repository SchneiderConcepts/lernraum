enum WorkshopKind {
  number('mathematics'),
  language('german');

  const WorkshopKind(this.observationSubject);
  final String observationSubject;
}

enum WorkshopMode { exploration, guided, practice, assessment }

abstract interface class WorkshopTask {
  String get id;
  String get competency;
  String get activity;
  bool get transfer;
}
