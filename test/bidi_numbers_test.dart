// Bidi guard: a number run inside Arabic text must read in the order it was
// written. After an Arabic word the digits take the Arabic-number direction,
// so without an isolate `4-8` is drawn as `8-4` and a countdown reads
// backwards. This test lays the real app strings out right to left and asks
// where the digits land.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anxietytoolkit/core/data/lessons.dart';
import 'package:anxietytoolkit/core/data/tools.dart';
import 'package:anxietytoolkit/core/l10n/bidi.dart';

final _numberRun = RegExp(r'\d+(?:\s*[-\u2013\u2014/]\s*\d+)+');
final _arabic = RegExp(r'[\u0600-\u06FF]');

/// True when the run's first digit is drawn to the left of its last digit in
/// a right-to-left line, which is the order the string was written in.
bool _readsLeftToRight(String display, String run) {
  final painter = TextPainter(
    text: TextSpan(text: display, style: const TextStyle(fontSize: 20)),
    textDirection: TextDirection.rtl,
  )..layout();
  final start = display.indexOf(run);
  final first = painter
      .getOffsetForCaret(TextPosition(offset: start), Rect.zero)
      .dx;
  final last = painter
      .getOffsetForCaret(TextPosition(offset: start + run.length - 1), Rect.zero)
      .dx;
  painter.dispose();
  return first < last;
}

void _expectRunsReadForward(String display, String label) {
  for (final match in _numberRun.allMatches(display)) {
    expect(_readsLeftToRight(display, match[0]!), isTrue,
        reason: '$label: "${match[0]}" is drawn backwards in $display');
  }
}

void main() {
  test('bidiNumbers keeps the visible text and isolates number runs', () {
    expect(bidiNumbers('زفير طويل 4-8'), 'زفير طويل \u20664-8\u2069');
    expect(bidiNumbers('18'), '18');
    expect(bidiNumbers('ماذا تحتاج؟'), 'ماذا تحتاج؟');
    expect(bidiNumbers(''), '');
  });

  test('every Arabic breathing pattern name reads forward', () {
    for (final pattern in breathingPatterns) {
      _expectRunsReadForward(pattern.name(true), 'pattern ${pattern.id}');
    }
  });

  test('every Arabic lesson body and action reads forward', () {
    for (final lesson in lessons) {
      _expectRunsReadForward(lesson.body(true), 'lesson ${lesson.index} body');
      _expectRunsReadForward(
          lesson.action(true), 'lesson ${lesson.index} action');
    }
  });

  test('every Arabic string in the string table reads forward', () {
    final source = File('lib/core/l10n/strings.dart').readAsStringSync();
    final literals = RegExp(r"'([^'\\]|\\.)*'")
        .allMatches(source)
        .map((m) => m[0]!.substring(1, m[0]!.length - 1))
        .where((s) => _arabic.hasMatch(s) && _numberRun.hasMatch(s));
    var checked = 0;
    for (final literal in literals) {
      _expectRunsReadForward(bidiNumbers(literal), 'string table');
      checked++;
    }
    expect(checked, greaterThan(0),
        reason: 'the scan should find the Arabic strings with number runs');
  });
}
