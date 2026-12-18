import 'package:anxietytoolkit/core/review_prompt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const day = 24 * 60 * 60 * 1000;
  bool eligible({
    bool valueMoment = true,
    int finishedLessons = 3,
    int shownCount = 0,
    int lastShownMs = 0,
    int nowMs = 1000 * day,
  }) =>
      reviewPromptEligible(
        valueMoment: valueMoment,
        finishedLessons: finishedLessons,
        shownCount: shownCount,
        lastShownMs: lastShownMs,
        nowMs: nowMs,
      );

  test('only after a real value moment with enough finished lessons', () {
    expect(eligible(), isTrue);
    expect(eligible(valueMoment: false), isFalse);
    expect(eligible(finishedLessons: 0), isFalse);
    expect(eligible(finishedLessons: 2), isFalse);
    expect(eligible(finishedLessons: 10), isTrue);
  });

  test('at most once per 90 days', () {
    const now = 1000 * day;
    expect(eligible(lastShownMs: now - 89 * day, nowMs: now), isFalse);
    expect(eligible(lastShownMs: now - 90 * day, nowMs: now), isTrue);
    expect(eligible(lastShownMs: now - 200 * day, nowMs: now), isTrue);
  });

  test('at most 3 times ever', () {
    expect(eligible(shownCount: 2), isTrue);
    expect(eligible(shownCount: 3), isFalse);
    expect(eligible(shownCount: 9), isFalse);
  });
}
