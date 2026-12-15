import 'package:flutter_test/flutter_test.dart';
import 'package:anxietytoolkit/core/billing/gating.dart';
import 'package:anxietytoolkit/core/data/lessons.dart';
import 'package:anxietytoolkit/core/data/tools.dart';

void main() {
  test('the programme is 18 lessons in four stages', () {
    expect(lessons.length, lessonCount);
    expect(lessons.length, 18);
    expect(stages.length, 4);
    final stageNumbers = lessons.map((l) => l.stage).toSet();
    expect(stageNumbers, {1, 2, 3, 4});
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

  test('35% of 18 lessons is 7 free', () {
    expect(freeStepsFor(18), 7);
    expect(unlockedLessonsFor(18, pro: false, rewardedExtra: 0), 7);
    expect(unlockedLessonsFor(18, pro: true, rewardedExtra: 0), 18);
    expect(isLessonUnlocked(6, 18, pro: false, rewardedExtra: 0), true);
    expect(isLessonUnlocked(7, 18, pro: false, rewardedExtra: 0), false);
  });

  test('practices are never behind the paywall', () {
    for (final exercise in writtenExercises) {
      expect(practiceAlwaysFree(exercise.id), true);
    }
    expect(practiceAlwaysFree('breathing'), true);
  });
}
