// Owner-rules guard test (Muhammad, 2026-12-15) — copy to
// test/owner_rules_guard_test.dart in every RoidNet app and keep green
// in CI. Do not weaken it to pass; fix the app instead.
// Fails on: Arabic-Indic digits in lib/ (incl. ARB), a Turkish (+90)
// number in lib/, a phone number rendered as text, an Arabic-locale
// NumberFormat (digit conversion), a WhatsApp prefilled message
// that is not the approved app-development text, a fat bottom bar
// (height literal >= 80 in a file with a bottom navigation bar),
// icon-only delete/edit with no text label in the same file, a
// reserved banner placeholder height, or (when ARB files exist)
// no first-entry explanation strings, or a multi-digit hyphen range
// ("0-10") inside an Arabic string, which bidi renders reversed as
// "10-0". Store-image freshness after a redesign cannot be
// unit-tested; it is a flutter-review visual checklist item — never
// fake a test for it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  final libDir = Directory('lib');
  final files = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) =>
          f.path.endsWith('.dart') ||
          f.path.endsWith('.arb') ||
          f.path.endsWith('.json'))
      .toList();
  String read(File f) => f.readAsStringSync();
  bool isConfig(File f) => f.path.endsWith('app_config.dart');

  test('no multi-digit hyphen range inside an Arabic string', () {
    // "0-10" renders as "10-0" in an RTL paragraph: the digits of a
    // multi-digit number on one side of the hyphen break the run apart
    // and the hyphen carries the paragraph direction. Write the range
    // in words instead ("من 0 إلى 10"). Single-digit runs such as the
    // 5-4-3-2-1 grounding name are unaffected and allowed.
    final range = RegExp(r'(?<!\d)(\d+)\s*-\s*(\d+)(?!\d)');
    final arabic = RegExp(r'[\u0600-\u06FF]');
    for (final f in files) {
      var lineNo = 0;
      for (final line in read(f).split('\n')) {
        lineNo++;
        if (!arabic.hasMatch(line)) continue;
        for (final m in range.allMatches(line)) {
          final wide = m.group(1)!.length > 1 || m.group(2)!.length > 1;
          expect(wide, isFalse,
              reason: '${f.path}:$lineNo has the range "${m.group(0)}" in an '
                  'Arabic line; it renders reversed. Use words: من 0 إلى 10');
        }
      }
    }
  });

  test('no Arabic-Indic digits in lib (Latin 0-9 only)', () {
    for (final f in files) {
      for (final rune in read(f).runes) {
        final eastern = (rune >= 0x0660 && rune <= 0x0669) ||
            (rune >= 0x06F0 && rune <= 0x06F9);
        expect(eastern, isFalse,
            reason: '${f.path} contains Arabic-Indic digits; use 0-9');
      }
    }
  });

  test('no Turkish number and no number rendered as text', () {
    final turkish = RegExp(r'\+90[\s\-]?5|9055\d|0090');
    final rendered = RegExp(r'Text\([^)]*(whatsappNumber|contactPhone)');
    for (final f in files) {
      final src = read(f);
      expect(turkish.hasMatch(src), isFalse,
          reason: '${f.path} contains a Turkish (+90) number');
      expect(rendered.hasMatch(src), isFalse,
          reason: '${f.path} renders a phone number as text');
      if (!isConfig(f)) {
        expect(src.contains('+963') || src.contains('963933'), isFalse,
            reason:
                '${f.path} hardcodes the WhatsApp number outside AppConfig');
      }
    }
  });

  test('no Arabic-locale NumberFormat (digit conversion)', () {
    final arabicFormat = RegExp(r"NumberFormat[^;]*'ar");
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      expect(arabicFormat.hasMatch(read(f)), isFalse,
          reason:
              "${f.path} formats numbers with an Arabic locale; use 'en'");
    }
  });

  test('contact by market: Arabic WhatsApp dev text, English email first',
      () {
    final all = files.map(read).join('\n');
    // Arabic keeps the approved app-development WhatsApp message.
    expect(all.contains('أرغب في الاستفسار عن خدمات تطوير التطبيقات'),
        isTrue,
        reason: 'approved Arabic WhatsApp message missing');
    // English/US must never sell development services on WhatsApp.
    expect(all.contains('inquire about custom app development'), isFalse,
        reason: 'English WhatsApp must be app support, not dev services');
    expect(all.contains('ملاحظات تطبيق'), isFalse,
        reason: 'app-notes WhatsApp message is forbidden');
    expect(all.contains('info@roidnet.com'), isTrue,
        reason: 'support email missing');
    expect(all.contains('I need help with the'), isTrue,
        reason: 'English WhatsApp support message missing');
  });

  test('RoidNet branding stays out of home, onboarding and paywall', () {
    for (final path in [
      'lib/features/home/home_page.dart',
      'lib/features/onboarding/onboarding_page.dart',
      'lib/features/paywall/paywall_page.dart',
      'lib/features/panic/panic_page.dart',
      'lib/features/tools/grounding_page.dart',
    ]) {
      final text = _read(path);
      expect(text.contains('RoidNet'), isFalse,
          reason: '$path must lead with the app identity, not RoidNet');
    }
  });

  test('no ad interrupts or follows the panic moment', () {
    for (final path in [
      'lib/features/tools/grounding_page.dart',
      'lib/features/panic/panic_page.dart',
      'lib/features/breathe/breathe_page.dart',
    ]) {
      final text = _read(path);
      expect(text.contains('maybeShowInterstitial'), isFalse,
          reason: '$path must not show an interstitial after calming');
      expect(text.contains('markCalmMoment'), isTrue,
          reason: '$path must keep fullscreen ads away afterwards');
    }
    final ads = _read('lib/core/ads/fullscreen_ads.dart');
    expect(ads, contains('Duration(seconds: 30)'),
        reason: 'no app-open on a quick return');
    // Interstitial still exists at a safe break: a finished lesson.
    expect(_read('lib/features/learn/lesson_page.dart'),
        contains('maybeShowInterstitial'));
  });

  test('grounding is tap-to-choose with a skip, never forced typing', () {
    final page = _read('lib/features/tools/grounding_page.dart');
    expect(page, contains('groundSkip'));
    expect(page, contains('groundWriteOwn'));
    expect(page, contains('_canContinue'));
    final tools = _read('lib/core/data/tools.dart');
    // Order 5 see, 4 hear, 3 touch, 2 smell, 1 taste.
    final see = tools.indexOf('Choose 5 things you can see');
    final hear = tools.indexOf('Choose 4 things you can hear');
    final touch = tools.indexOf('Choose 3 things you can touch');
    final smell = tools.indexOf('Choose 2 things you can smell');
    final taste = tools.indexOf('Choose 1 thing you can taste');
    expect(see >= 0 && see < hear && hear < touch && touch < smell && smell < taste,
        isTrue,
        reason: 'grounding senses must run 5-4-3-2-1 see/hear/touch/smell/taste');
    expect(tools, contains('اختر 4 أشياء تسمعها الآن'));
  });

  test('slim bottom bar (no fat height literal)', () {
    final fat = RegExp(r'height:\s*(8\d|9\d|1\d\d)(\.0)?\b');
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      final src = read(f);
      final hasBar = src.contains('NavigationBar') ||
          src.contains('BottomNavigationBar') ||
          src.contains('bottomNavigationBar');
      if (hasBar) {
        expect(fat.hasMatch(src), isFalse,
            reason:
                '${f.path} sets a fat bottom-bar height; keep it slim '
                '(~56-64dp incl. safe area)');
      }
    }
  });

  test('edit/delete are clear text actions, not icon-only', () {
    // A per-file regex cannot see the widget tree. It catches an obvious
    // icon-only action, and it cannot prove that a file which passes has a label
    // on the widget that matters: it reads green on the strength of any 'delete'
    // or 'edit' anywhere in the file, including the icon's own name, which is why
    // settings_page.dart passes on Icons.delete_forever alone. Treat a pass as
    // "nothing obvious", never as proof.
    //
    // Exact identifiers, not substrings: 'Icons.edit' matched Icons.edit_note (a
    // category glyph) and 'Icons.remove_circle' matched a stepper's minus, so two
    // apps failed on pictures rather than on actions.
    final actionIcon = RegExp(
        r'Icons\.(edit|edit_outlined|delete|delete_outline|delete_forever|'
        r'remove_circle|remove_circle_outline)\b');
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      final src = read(f);
      final hasIcon = actionIcon.hasMatch(src);
      if (hasIcon) {
        final hasText = src.contains('Text(') &&
            (src.contains('delete') ||
                src.contains('edit') ||
                src.contains('حذف') ||
                src.contains('تعديل'));
        expect(hasText, isTrue,
            reason:
                '${f.path} has icon-only edit/delete; add clear text '
                'buttons (Edit/Delete, تعديل/حذف)');
      }
    }
  });

  test('no reserved banner placeholder height', () {
    final reserved = RegExp(
        r'(banner|BannerAd|adWidget)[^;]{0,200}SizedBox\(\s*height:\s*[4-9]\d',
        dotAll: true);
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      expect(reserved.hasMatch(read(f)), isFalse,
          reason:
              '${f.path} reserves empty banner space; collapse to '
              'SizedBox.shrink() while loading/no-fill/Pro');
    }
  });

  test('first-entry explanation strings exist (when ARB present)', () {
    final arb = files.where((f) => f.path.endsWith('.arb')).toList();
    if (arb.isEmpty) return;
    final all = arb.map(read).join('\n').toLowerCase();
    final explained = all.contains('howitworks') ||
        all.contains('how_it_works') ||
        all.contains('explain') ||
        all.contains('firsttime') ||
        all.contains('first_time') ||
        all.contains('onboarding');
    expect(explained, isTrue,
        reason:
            'no first-entry explanation/onboarding strings in ARB; '
            'non-obvious features must explain themselves on first '
            'entry with a simple example');
  });

  test('AdMob ids are real, wired, and never Google test ids', () {
    final config = _read('lib/core/ads/ad_config.dart');
    expect(config, contains('ca-app-pub-1953373847953177~2140091790'));
    expect(config, contains('ca-app-pub-1953373847953177~1510335164'));
    expect(config, isNot(contains('ca-app-pub-3940256099942544/')));
    final gradle = _read('android/gradle.properties');
    expect(gradle,
        contains('ADMOB_APP_ID_ANDROID=ca-app-pub-1953373847953177~2140091790'));
    final xcconfig = _read('ios/Flutter/AdMob.xcconfig');
    expect(xcconfig, contains('ca-app-pub-1953373847953177~1510335164'));
    expect(xcconfig, isNot(contains('walkingplan')));
    // The extra pair was reassigned to asvabprep (2026-12-18): it must
    // never appear in this app's code or native config.
    for (final path in [
      'lib/core/ads/ad_config.dart',
      'android/gradle.properties',
      'ios/Flutter/AdMob.xcconfig',
    ]) {
      final text = _read(path);
      expect(text, isNot(contains('6758792411')), reason: path);
      expect(text, isNot(contains('5843282098')), reason: path);
    }
  });

  test('native ads use a real MediaView factory on both platforms', () {
    final kt = _read(
        'android/app/src/main/kotlin/com/roidnet/anxietytoolkit/ListTileNativeAdFactory.kt');
    expect(kt, contains('MediaView'));
    expect(kt, contains('mediaContent'));
    final layout =
        _read('android/app/src/main/res/layout/native_ad_list_tile.xml');
    expect(layout, contains('MediaView'));
    expect(layout, contains('Ad'));
    final swift = _read('ios/Runner/AppDelegate.swift');
    expect(swift, contains('MediaView'));
    expect(swift, contains('listTile'));
    final card = _read('lib/core/ads/native_ad_card.dart');
    expect(card, contains("factoryId: 'listTile'"));
    expect(card, isNot(contains('NativeTemplateStyle')));
    // Placed in real lists, not defined and forgotten.
    expect(_read('lib/features/learn/learn_page.dart'),
        contains('NativeAdCard'));
    expect(_read('lib/features/tools/tools_page.dart'),
        contains('NativeAdCard'));
    // Interstitial is called only at a safe break (finished lesson),
    // never after grounding/breathing/panic help.
    expect(_read('lib/features/learn/lesson_page.dart'),
        contains('maybeShowInterstitial'));
    expect(_read('lib/features/tools/grounding_page.dart'),
        isNot(contains('maybeShowInterstitial')));
  });

  test('no therapeutic claim in keywords or listing docs', () {
    for (final path in [
      'fastlane/metadata/ios/ar-SA/keywords.txt',
      'fastlane/metadata/ios/en-US/keywords.txt',
      'store/listing.md',
      'store/listing-packet.md',
      'docs/store/research.md',
    ]) {
      final text = _read(path);
      expect(text, isNot(contains('علاج القلق')), reason: path);
      expect(text.toLowerCase(), isNot(contains('cure anxiety')),
          reason: path);
      expect(text.toLowerCase(), isNot(contains('treat anxiety')),
          reason: path);
    }
  });

  test('the discount is never the main paywall offer', () {
    final paywall = _read('lib/features/paywall/paywall_page.dart');
    expect(paywall, contains('paywall-discount'));
    expect(paywall, isNot(contains('lifetime ??')));
    expect(paywall, isNot(contains('?? billing.lifetimeDiscount')));
  });

  test('entries are editable and deletable with clear text', () {
    for (final path in [
      'lib/features/tools/tools_page.dart',
      'lib/features/tools/exercise_page.dart',
    ]) {
      final text = _read(path);
      expect(text, contains("tr('edit')"), reason: path);
      expect(text, contains("tr('delete')"), reason: path);
      expect(text, contains('confirmDeleteEntry'), reason: path);
    }
  });

  test('rating only after a value moment, never at launch (2026-12-18)', () {
    final main = _read('lib/main.dart');
    expect(main, isNot(contains('requestReview')),
        reason: 'no rating request at launch');
    expect(main, isNot(contains('open_count')),
        reason: 'no second-open rating counter');
    expect(main, isNot(contains('opens == 2')));
    final prompt = _read('lib/core/review_prompt.dart');
    expect(prompt, contains('reviewPromptCooldownDays = 90'));
    expect(prompt, contains('reviewPromptMaxShown = 3'));
    expect(prompt, contains('Duration(seconds: 3)'));
    expect(prompt, contains('openStorePageForRating'));
    // The only automatic call site is a finished lesson.
    final lesson = _read('lib/features/learn/lesson_page.dart');
    expect(lesson, contains('maybeAskReviewAfterValue'));
    expect(lesson, contains('markLessonRead'));
    // Manual Settings rate opens the store page, not the in-app sheet.
    final settings = _read('lib/features/settings/settings_page.dart');
    expect(settings, contains('openStorePageForRating'));
    expect(settings, isNot(contains('requestReview')));
    expect(settings, isNot(contains("appStoreId: ''")));
    final section = _read('lib/core/widgets/roidnet_settings_section.dart');
    expect(section, isNot(contains('requestReview')));
  });

  test('store copy states 32 free lessons, 4 per stage, never 31', () {
    for (final path in [
      'store/app_review_notes.txt',
      'store/listing.md',
      'store/listing-packet.md',
      'docs/store/no-api-answers.md',
      'fastlane/metadata/android/en-US/full_description.txt',
      'fastlane/metadata/android/ar/full_description.txt',
      'fastlane/metadata/android/en-US/changelogs/default.txt',
      'fastlane/metadata/android/ar/changelogs/default.txt',
      'fastlane/metadata/ios/en-US/description.txt',
      'fastlane/metadata/ios/ar-SA/description.txt',
      'fastlane/metadata/ios/en-US/promotional_text.txt',
      'fastlane/metadata/ios/ar-SA/promotional_text.txt',
      'fastlane/metadata/ios/en-US/release_notes.txt',
      'fastlane/metadata/ios/ar-SA/release_notes.txt',
    ]) {
      final text = _read(path);
      expect(text, isNot(contains('first 31')), reason: path);
      expect(text, isNot(contains('31 lessons')), reason: path);
      expect(text, isNot(contains('31 of')), reason: path);
      expect(text, isNot(contains('lessons 32 to 88')), reason: path);
      expect(text, isNot(contains('57 remaining')), reason: path);
      expect(text, isNot(contains('أول 31')), reason: path);
      expect(text, isNot(contains('31 درس')), reason: path);
      expect(text, isNot(contains('31 منها')), reason: path);
      expect(text, isNot(contains('من 32 إلى 88')), reason: path);
    }
    final notes = _read('docs/store/no-api-answers.md');
    for (final tag in [
      'Health & fitness',
      'Self-help',
      'Meditation',
      'Notebook',
      'Sleep',
    ]) {
      expect(notes, contains(tag), reason: 'official tag $tag');
    }
    // Release notes stay within the Play 500-character limit.
    for (final path in [
      'fastlane/metadata/android/en-US/changelogs/default.txt',
      'fastlane/metadata/android/ar/changelogs/default.txt',
    ]) {
      expect(_read(path).trim().length, lessThanOrEqualTo(500),
          reason: path);
    }
  });
}
