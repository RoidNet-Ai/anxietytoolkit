import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:anxietytoolkit/core/data/lessons.dart';
import 'package:anxietytoolkit/core/billing/gating.dart';
import 'package:anxietytoolkit/core/data/counts.dart';

/// Writes store/counts.json, which the art script reads, so a count in a frame
/// or a store chip comes from the data instead of being typed a second time.
void main() {
  test('store counts are written from the data', () {
    final file = File('store/counts.json');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(copyCounts),
    );
    expect(file.existsSync(), isTrue);
  });

  test('store copy states the real lesson count', () {
    const files = [
      'fastlane/metadata/android/en-US/full_description.txt',
      'fastlane/metadata/android/ar/full_description.txt',
      'fastlane/metadata/ios/en-US/description.txt',
      'fastlane/metadata/ios/ar-SA/description.txt',
    ];
    final re = RegExp(r'(\d+)\s*(?:lessons|lesson|درسًا|دروس)');
    var stated = 0;
    for (final path in files) {
      final text = File(path).readAsStringSync();
      if (!text.contains('$lessonCount')) continue;
      stated++;
      // Every stated count is a real one: 88 total, 32 free, 4 free a stage.
      for (final m in re.allMatches(text)) {
        expect({lessonCount, freeLessonCount, 4, 11},
            contains(int.parse(m.group(1)!)),
            reason: '$path says ${m.group(0)}');
      }
    }
    expect(stated, greaterThan(0));
  });

  test(
    'the listing docs state the real lesson count and the real free split',
    () {
      final free = freeLessonCount;
      final allowed = {lessonCount, free, 4, 11};
      for (final path in ['store/listing.md', 'store/listing-packet.md']) {
        final text = File(path).readAsStringSync();
        for (final m in RegExp(
          r'(\d+)\s*(?:lessons|درسًا|دروس)',
        ).allMatches(text)) {
          expect(
            allowed,
            contains(int.parse(m.group(1)!)),
            reason:
                '$path says ${m.group(0)}; the programme has '
                '$lessonCount lessons, $free of them free',
          );
        }
        expect(text.contains('four stages'), isFalse, reason: path);
        expect(text.contains('أربع مراحل'), isFalse, reason: path);
        expect(text, contains('$lessonCount'), reason: path);
      }
      expect(free, 32);
    },
  );
  test('App Store promotional text states the free count', () {
    final free = freeLessonCount;
    final en = File('fastlane/metadata/ios/en-US/promotional_text.txt')
        .readAsStringSync();
    final ar = File('fastlane/metadata/ios/ar-SA/promotional_text.txt')
        .readAsStringSync();
    expect(en, contains('$free free CBT lessons'));
    expect(ar, contains('$free درسًا'));
    expect(en.trim().length, lessThanOrEqualTo(170));
    expect(ar.trim().length, lessThanOrEqualTo(170));
  });
}
