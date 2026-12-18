import 'package:flutter_test/flutter_test.dart';
import 'package:anxietytoolkit/core/billing/gating.dart';
import 'package:anxietytoolkit/core/data/lessons.dart';
import 'package:anxietytoolkit/core/data/pattern.dart';
import 'package:anxietytoolkit/core/data/tools.dart';
import 'package:anxietytoolkit/core/state/app_state.dart';

void main() {
  test('the programme is 88 lessons in eight stages', () {
    expect(lessons.length, lessonCount);
    expect(lessons.length, 88);
    expect(stages.length, 8);
    final stageNumbers = lessons.map((l) => l.stage).toSet();
    expect(stageNumbers, {1, 2, 3, 4, 5, 6, 7, 8});
    // Eleven lessons per stage; previously saved IDs keep their meaning.
    for (final stage in stages) {
      expect(lessons.where((l) => l.stage == stage.number).length, 11,
          reason: 'stage ${stage.number}');
    }
    expect(lessons.map((l) => l.index).toList(),
        List<int>.generate(88, (i) => i + 1));
  });

  test('every lesson has both languages and an action', () {
    for (final lesson in lessons) {
      expect(lesson.titleEn.trim().isNotEmpty, true);
      expect(lesson.titleAr.trim().isNotEmpty, true);
      expect(lesson.bodyEn.split(' ').length, greaterThan(60),
          reason: 'lesson ${lesson.index} body is too thin');
      expect(lesson.bodyAr.split(' ').length, greaterThan(40),
          reason: 'lesson ${lesson.index} Arabic body is too thin');
      expect(lesson.actionEn.trim().isNotEmpty, true);
      expect(lesson.actionAr.trim().isNotEmpty, true);
    }
  });

  test('every written exercise asks at least three questions in both languages',
      () {
    for (final exercise in writtenExercises) {
      expect(exercise.fieldsEn.length, greaterThanOrEqualTo(3));
      expect(exercise.fieldsEn.length, exercise.fieldsAr.length);
    }
  });

  test('breathing patterns have real timings', () {
    for (final pattern in breathingPatterns) {
      expect(pattern.cycleSeconds, greaterThan(5));
      expect(pattern.cycles, greaterThan(0));
      expect(pattern.totalSeconds, pattern.cycleSeconds * pattern.cycles);
    }
  });

  test('35% per stage: ceil(11 * 0.35) = 4 free in each of 8 stages', () {
    expect(freePerStageFor(11), 4);
    expect(freeLessonCount, 32);
    expect(freeLessonIndices.length, 32);
    expect(
        unlockedLessonCount(pro: false, rewardedUnlocked: const []), 32);
    expect(unlockedLessonCount(pro: true, rewardedUnlocked: const []), 88);
    // Stage boundaries: lesson 5 is locked while the first lessons of the
    // next stage are free. The old whole-app split locked all of these.
    expect(isLessonIndexUnlocked(4, pro: false, rewardedUnlocked: const []),
        true);
    expect(isLessonIndexUnlocked(5, pro: false, rewardedUnlocked: const []),
        false);
    expect(isLessonIndexUnlocked(11, pro: false, rewardedUnlocked: const []),
        true);
    expect(isLessonIndexUnlocked(81, pro: false, rewardedUnlocked: const []),
        false);
    // Unknown lessons fail closed.
    expect(isLessonIndexUnlocked(999, pro: false, rewardedUnlocked: const []),
        false);
    // A rewarded unlock opens exactly the named lesson, no other.
    expect(
        isLessonIndexUnlocked(5, pro: false, rewardedUnlocked: const [5]),
        true);
    expect(
        isLessonIndexUnlocked(6, pro: false, rewardedUnlocked: const [5]),
        false);
    expect(nextLockedLesson(pro: false, rewardedUnlocked: const [])?.index, 5);
    // Legacy rewardedExtra migrates to the first locked lessons.
    expect(legacyRewardedLessons(2), [5, 6]);
  });

  test('practices are never behind the paywall', () {
    for (final exercise in writtenExercises) {
      expect(practiceAlwaysFree(exercise.id), true);
    }
    expect(practiceAlwaysFree('breathing'), true);
  });

  group('reading the record back', () {
    test('a number is found in free text, Latin or Arabic digits', () {
      expect(numberIn('about 12 minutes'), 12);
      expect(numberIn('حوالي ١٢ دقيقة'), 12);
      expect(numberIn('no number here'), isNull);
      expect(numberIn(''), isNull);
    });

    test('months are counted with the empty ones kept', () {
      final entries = [
        Entry(exerciseId: 'panic_log', date: '2026-11-02', values: const []),
        Entry(exerciseId: 'panic_log', date: '2026-11-20', values: const []),
        Entry(exerciseId: 'panic_log', date: '2026-12-05', values: const []),
        Entry(exerciseId: 'panic_log', date: '2025-01-05', values: const []),
      ];
      final months =
          countsByMonth(entries, now: DateTime(2026, 12, 15), months: 3);
      expect(months.keys.toList(), ['2026-10', '2026-11', '2026-12']);
      expect(months['2026-10'], 0);
      expect(months['2026-11'], 2);
      expect(months['2026-12'], 1);
    });

    test('the last 30 days excludes older entries', () {
      final entries = [
        Entry(exerciseId: 'panic_log', date: '2026-12-01', values: const []),
        Entry(exerciseId: 'panic_log', date: '2026-10-01', values: const []),
      ];
      expect(entriesInLastDays(entries, now: DateTime(2026, 12, 15)), 1);
    });

    test('averages and the newest number come from one field only', () {
      final entries = [
        Entry(exerciseId: 'panic_log', date: '2026-12-02', values: const [
          'kitchen',
          'heart',
          'this is it',
          '20 minutes',
          'breathing',
        ]),
        Entry(exerciseId: 'panic_log', date: '2026-12-01', values: const [
          'bus',
          'hands',
          'it will not stop',
          '10',
          'walked',
        ]),
      ];
      expect(averageOfField(entries, 3), 15);
      expect(latestOfField(entries, 3), 20);
      expect(averageOfField(entries, 1), isNull);
    });
  });
}
