// Arabic hamza guard.
//
// A hamza on an alef is invisible to anyone who does not read Arabic, and a
// missing one turns a word into a different word. Two checks over every Arabic
// string the app ships, in code and in store text:
//
// 1. One spelling per word. Two surfaces of the same word differing only in
//    their hamza carriers are almost always a slip, so a second spelling of a
//    word that already appears is a failure unless the pair is listed below
//    with its reason.
// 2. A list of words that must carry a hamza, so a word that is spelled
//    without one everywhere is still caught.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Words that legitimately differ only in their hamza, with the reason.
const Map<String, Set<String>> _homographs = {
  'ان': {'أن', 'إن'}, // that / indeed
  'انه': {'أنه', 'إنه'},
  'انها': {'أنها', 'إنها'},
  'انك': {'أنك', 'إنك'},
  'وان': {'وأن', 'وإن'},
  'كان': {'كان', 'كأن'}, // was / as if
  'الا': {'ألا', 'إلا'}, // lest / except
  'افعل': {'أفعل', 'افعل'}, // I do / do (imperative)
  'افحص': {'أفحص', 'افحص'},
  'اهدا': {'أهدأ', 'اهدأ'}, // calmer / calm down
  'احتاج': {'أحتاج', 'احتاج'}, // I need / he needed
};

/// Words that must carry a hamza wherever they appear.
const List<String> _mustHaveHamza = [
  'الآن', 'أيضًا', 'إلى', 'إلا', 'إذا', 'أنا', 'أنت', 'أنتم', 'أي', 'أين',
  'أكثر', 'أقل', 'أفضل', 'أسوأ', 'أهم', 'أول', 'أخرى', 'آخر', 'أحد', 'أيام',
  'أكبر', 'أصغر', 'أطول', 'أعلى', 'أقوى', 'أسرع', 'أمام', 'أثناء', 'أساس',
  'إعلان', 'إعلانات', 'إعلانًا', 'الإعلانات', 'إحساس', 'إشارة', 'الإشارات',
  'إعداد', 'الإعدادات', 'إرسال', 'الإرسال', 'إنذار', 'الإنذار', 'إيقاع',
  'مسؤول', 'رؤية', 'مئتان', 'مسألة', 'الأسئلة', 'أشياء', 'الأشياء',
];

/// Spellings that are always wrong, whatever else appears: the imperative of
/// قرأ takes a bare alef, the form the academy writes its own name with
/// (roidnet.com/links/iqra.html reads «أكاديمية اقرأ وارتق»).
const Map<String, String> _neverSpellings = {
  'إقرأ': 'اقرأ',
};

String _key(String word) => word
    .replaceAll('أ', 'ا')
    .replaceAll('إ', 'ا')
    .replaceAll('آ', 'ا')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي');

/// The same word with its hamza carriers taken off. A standalone hamza (ء) is
/// left alone: «ما» and «ماء» are different words, not a spelling slip.
String _bare(String word) => _key(word);

final RegExp _arabic = RegExp(r'[\u0600-\u06FF]+');

/// Every Arabic string the app ships: the Dart sources, the store art script
/// and its copy, and the Arabic store listing.
Map<String, Set<String>> _tokensByFile() {
  final files = <File>[
    for (final entity in Directory('lib').listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart')) entity,
    for (final entity in Directory('store').listSync())
      if (entity is File &&
          (entity.path.endsWith('.py') || entity.path.endsWith('.md')))
        entity,
    for (final dir in ['fastlane/metadata/android/ar'])
      if (Directory(dir).existsSync())
        for (final entity in Directory(dir).listSync(recursive: true))
          if (entity is File &&
              (entity.path.endsWith('.txt') || entity.path.endsWith('.md')))
            entity,
  ];
  final out = <String, Set<String>>{};
  for (final file in files) {
    final tokens = _arabic
        .allMatches(file.readAsStringSync())
        .map((m) => m.group(0)!)
        .toSet();
    if (tokens.isNotEmpty) out[file.path] = tokens;
  }
  return out;
}

void main() {
  final byFile = _tokensByFile();
  final all = <String>{for (final tokens in byFile.values) ...tokens};

  test('the sweep is looking at real Arabic text', () {
    expect(all.length, greaterThan(1000));
    expect(all, contains('الإعلانات'));
  });

  test('no Arabic word is spelled two ways', () {
    final groups = <String, Set<String>>{};
    for (final word in all) {
      groups.putIfAbsent(_key(word), () => <String>{}).add(word);
    }
    final failures = <String>[];
    for (final entry in groups.entries) {
      if (entry.value.length < 2) continue;
      final allowed = _homographs[entry.key];
      if (allowed != null && entry.value.every(allowed.contains)) continue;
      failures.add('${entry.value.toSet()} '
          '(${_where(byFile, entry.value)})');
    }
    expect(failures, isEmpty,
        reason: 'same word spelled more than one way: ${failures.join('; ')}');
  });

  test('no word carries a hamza it should not', () {
    final failures = <String>[];
    for (final entry in _neverSpellings.entries) {
      if (all.contains(entry.key)) {
        failures.add('«${entry.key}» should be «${entry.value}» '
            '(${_where(byFile, {entry.key})})');
      }
    }
    expect(failures, isEmpty, reason: failures.join('; '));
  });

  test('a word that needs a hamza never loses it', () {
    final failures = <String>[];
    for (final word in _mustHaveHamza) {
      final bare = _bare(word);
      for (final candidate in all) {
        if (candidate == word) continue;
        // A listed homograph is its own word, not a misspelling of this one.
        if (_mustHaveHamza.contains(candidate)) continue;
        if (_homographs.values.any((set) => set.contains(candidate))) continue;
        if (_bare(candidate) == bare) {
          failures.add('«$candidate» should be «$word» '
              '(${_where(byFile, {candidate})})');
        }
      }
    }
    expect(failures, isEmpty, reason: failures.join('; '));
  });
}

String _where(Map<String, Set<String>> byFile, Set<String> words) {
  final paths = <String>[
    for (final entry in byFile.entries)
      if (entry.value.any(words.contains)) entry.key,
  ];
  return paths.take(3).join(', ');
}
