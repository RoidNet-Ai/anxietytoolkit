import '../data/lessons.dart';

/// Free-tier rule (Muhammad, 2026-12-12, generalised to all apps):
/// 35% of EACH section/stage is open, rounded up, capped at 100 per section.
/// This programme has 8 stages of 11 lessons, so the calculation is
/// ceil(11 * 35 / 100) = ceil(3.85) = 4 free lessons per stage,
/// 4 * 8 = 32 free lessons in total (not 35% of the whole 88).
/// A rewarded ad opens exactly one more named lesson; Pro opens everything.
/// Fail-closed: [pro] comes from the cached/verified entitlement only, so a
/// RevenueCat failure or a missing key keeps paid lessons locked.
int freePerStageFor(int totalInStage) {
  if (totalInStage <= 0) return 0;
  final free = (totalInStage * 35 / 100).ceil();
  final capped = free > 100 ? 100 : free;
  return capped > totalInStage ? totalInStage : capped;
}

/// Lessons of one stage, in programme order.
List<Lesson> stageLessons(int stage) =>
    lessons.where((l) => l.stage == stage).toList();

/// Position of [lesson] inside its own stage (0-based), or -1 if unknown.
int positionInStage(Lesson lesson) =>
    stageLessons(lesson.stage).indexWhere((l) => l.index == lesson.index);

/// True when [lesson] is inside the free 35% of its stage.
bool isFreeLesson(Lesson lesson) {
  final pos = positionInStage(lesson);
  if (pos < 0) return false;
  return pos < freePerStageFor(stageLessons(lesson.stage).length);
}

/// Every free lesson index, stage by stage.
List<int> get freeLessonIndices => [
      for (final stage in stages)
        for (final lesson
            in stageLessons(stage.number).take(
                freePerStageFor(stageLessons(stage.number).length)))
          lesson.index,
    ];

int get freeLessonCount => freeLessonIndices.length;

/// The single gate every entry point reads: programme list, today's lesson,
/// the lesson route itself and any restored/deep route all come through here.
bool isLessonUnlocked(
  Lesson lesson, {
  required bool pro,
  required Iterable<int> rewardedUnlocked,
}) {
  if (pro) return true;
  if (isFreeLesson(lesson)) return true;
  return rewardedUnlocked.contains(lesson.index);
}

/// Same gate by lesson index. An unknown index is locked (fail-closed).
bool isLessonIndexUnlocked(
  int index, {
  required bool pro,
  required Iterable<int> rewardedUnlocked,
}) {
  for (final lesson in lessons) {
    if (lesson.index == index) {
      return isLessonUnlocked(lesson,
          pro: pro, rewardedUnlocked: rewardedUnlocked);
    }
  }
  return false;
}

/// How many lessons are open right now (free + rewarded, or all for Pro).
int unlockedLessonCount({
  required bool pro,
  required Iterable<int> rewardedUnlocked,
}) {
  if (pro) return lessonCount;
  final free = freeLessonIndices.toSet();
  final extra = rewardedUnlocked
      .where((i) => !free.contains(i) && i >= 1 && i <= lessonCount)
      .toSet()
      .length;
  final open = free.length + extra;
  return open > lessonCount ? lessonCount : open;
}

/// The first locked lesson in programme order: the one a rewarded ad opens
/// when the entry point is not tied to a specific locked lesson.
Lesson? nextLockedLesson({
  required bool pro,
  required Iterable<int> rewardedUnlocked,
}) {
  if (pro) return null;
  for (final lesson in lessons) {
    if (!isLessonUnlocked(lesson,
        pro: pro, rewardedUnlocked: rewardedUnlocked)) {
      return lesson;
    }
  }
  return null;
}

/// Migration for the old global rewarded counter: the first [extra] locked
/// lessons in programme order stay open, nothing is taken away.
List<int> legacyRewardedLessons(int extra) {
  if (extra <= 0) return const [];
  final free = freeLessonIndices.toSet();
  return lessons
      .where((l) => !free.contains(l.index))
      .take(extra)
      .map((l) => l.index)
      .toList();
}

/// Every practice that helps in the moment stays free, whatever the gate says:
/// a paywall in front of a breathing exercise would be indefensible.
bool practiceAlwaysFree(String id) => true;

/// Lessons count is fixed here so the gate and the programme cannot drift.
int get totalLessons => lessonCount;
