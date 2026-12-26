import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';

final rules = ProgressRules.fromMap(
  jsonDecode(File('assets/workshops.json').readAsStringSync())['rules'] as Map,
);

LearningObservation answer(
  String id, {
  String? day = '2026-03-01',
  String? view = 'text',
  String? attempt,
  bool transfer = false,
  bool supported = false,
  bool correct = true,
  String? mode,
  String? version,
  String event = 'answer',
}) => LearningObservation(
  subject: 'german',
  taskId: id,
  competency: 'curriculum:D1.06',
  mode: mode ?? (transfer ? 'assessment' : 'practice'),
  day: day,
  representation: view,
  supported: supported,
  transfer: transfer,
  correct: correct,
  rules: version ?? rules.version,
  attemptId: attempt,
  event: event,
);

void main() {
  final a = answer('a', attempt: 'first');
  final b = answer('b');
  final c = answer('c', view: 'diagram');
  final revisit = answer('a', day: '2026-03-04', attempt: 'later');
  final application = answer('novel', transfer: true, view: 'diagram');
  final stable = [a, b, c, revisit];
  LearningProgress progress(List<LearningObservation> history) =>
      LearningProgress(history, rules);

  test('Transfer requires both stable practice and a first independent application', () {
    expect(progress([a, b]).level, ProgressLevel.independent);
    expect(progress([a, b, c]).stable, isFalse);
    expect(progress(stable).level, ProgressLevel.consolidated);
    final early = progress([a, b, revisit, application]);
    expect(early.transferSuccesses, 1);
    expect(early.stable, isFalse);
    expect(early.transferred, isFalse);
    expect(early.level, ProgressLevel.independent);
    expect(progress([...stable, application]).level, ProgressLevel.transfer);
    expect(progress([application, ...stable]).level, ProgressLevel.transfer);
    expect(progress([a, b, answer('c'), revisit, application]).stable, isFalse);
    expect(
      progress([
        a,
        b,
        c,
        application,
        answer('novel', day: '2026-03-08', transfer: true),
      ]).stable,
      isFalse,
    );
  });

  test('Answers outside the reporting window cannot turn a repeat into a fresh application', () {
    for (final prior in [
      answer('novel', transfer: true, correct: false),
      answer('novel', transfer: true, supported: true),
      answer('novel', mode: 'guided'),
      answer('novel', version: 'legacy'),
      answer('novel', event: 'help', attempt: 'prior', supported: true),
    ]) {
      final history = [
        prior,
        for (var i = 0; i < rules.limit; i++) answer('gap', event: 'pause'),
        ...stable,
        application,
      ];
      final result = progress(history);
      expect(result.events.length, rules.limit);
      expect(result.transferSuccesses, 0);
      expect(result.level, ProgressLevel.consolidated);
      expect(
        progress([...history, answer('different', transfer: true)]).level,
        ProgressLevel.transfer,
      );
    }
  });

  test('An assisted, incorrect or previously practised application never counts as fresh on retry', () {
    for (final prior in [
      answer('novel', transfer: true, supported: true),
      answer('novel', transfer: true, correct: false),
      answer('novel'),
      answer('novel', mode: 'guided'),
      answer('novel', version: 'legacy', transfer: true),
    ]) {
      final result = progress([...stable, prior, application]);
      expect(result.transferSuccesses, 0);
      expect(result.level, ProgressLevel.consolidated);
    }
    expect(
      progress([
        ...stable,
        answer('novel', event: 'pause'),
        answer('novel', event: 'skip'),
        application,
      ]).transferred,
      isTrue,
    );
  });

  test(
    'Only a genuine delayed solution with usable evidence confirms practice',
    () {
      for (final invalid in [
        answer('a', day: '2026-03-04', attempt: 'first'),
        answer('a', day: '2026-02-31'),
        answer('a', day: null),
        answer('a', day: '2026-03-04', supported: true),
        answer('a', day: '2026-03-04', mode: 'guided'),
        answer('a', day: '2026-03-04', mode: 'exploration'),
        answer('a', day: '2026-03-04', version: 'legacy'),
      ]) {
        final result = progress([a, b, c, invalid, application]);
        expect(result.independentRevisits, 0);
        expect(result.stable, isFalse);
        expect(result.transferred, isFalse);
      }
      expect(progress([a, b, answer('c', view: ' '), revisit]).stable, isFalse);
      expect(
        progress([a, b, answer(' ', view: 'diagram'), revisit]).stable,
        isFalse,
      );
      final help = answer(
        'a',
        event: 'help',
        attempt: 'later',
        supported: true,
      );
      expect(progress([a, b, c, help, revisit]).stable, isFalse);
    },
  );

  test('An isolated lapse preserves both levels, repeated difficulties require new confirmation', () {
    final history = [
      ...stable,
      application,
      answer('a', correct: false, day: '2026-03-05'),
    ];
    expect(progress(history).level, ProgressLevel.transfer);
    history.add(answer('b', correct: false, day: '2026-03-06'));
    final review = progress(history);
    expect(review.transferSuccesses, 1);
    expect(review.stable, isFalse);
    expect(review.transferred, isFalse);
    expect(review.difficulty, isNotNull);
    history.addAll([
      answer('a', day: '2026-03-07'),
      answer('b', day: '2026-03-07'),
      answer('c', day: '2026-03-07', view: 'diagram'),
    ]);
    expect(progress(history).level, ProgressLevel.transfer);
  });
}
