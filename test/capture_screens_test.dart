// Capture test: renders the app's own screens with the real widget tree and
// writes them to fastlane/screenshots/<locale>/raw/. The store frames in
// store/make_art.py paste these PNGs, so the art can never drift from the UI.
//
//   flutter test test/capture_screens_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anxietytoolkit/core/billing/billing.dart';
import 'package:anxietytoolkit/core/state/app_state.dart';
import 'package:anxietytoolkit/core/theme/app_theme.dart';
import 'package:anxietytoolkit/features/breathe/breathe_page.dart';
import 'package:anxietytoolkit/features/home/home_page.dart';
import 'package:anxietytoolkit/features/learn/learn_page.dart';
import 'package:anxietytoolkit/features/learn/lesson_page.dart';
import 'package:anxietytoolkit/features/onboarding/onboarding_page.dart';
import 'package:anxietytoolkit/features/panic/panic_page.dart';
import 'package:anxietytoolkit/features/paywall/paywall_page.dart';
import 'package:anxietytoolkit/features/pattern/pattern_page.dart';
import 'package:anxietytoolkit/features/settings/settings_page.dart';
import 'package:anxietytoolkit/features/tools/exercise_page.dart';
import 'package:anxietytoolkit/features/tools/grounding_page.dart';
import 'package:anxietytoolkit/features/tools/tools_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:anxietytoolkit/core/widgets/plate.dart';

import 'support/store_fixture.dart';

const double _width = 1080;
const double _height = 2290;

/// A used app, so the screens show real content instead of empty states.
String _seed() => jsonEncode({"themeCode": "system", "localeCode": "system", "onboarded": true, "disclaimerAccepted": true, "paywallShown": true, "entries": [{"exerciseId": "panic_log", "date": "2026-08-14", "values": ["On the tram", "heart racing", "I am going to collapse", "18 minutes", "counted backwards from 100"]}, {"exerciseId": "panic_log", "date": "2026-09-09", "values": ["Supermarket queue", "tight chest", "they will see me", "12 minutes", "left and walked outside"]}, {"exerciseId": "panic_log", "date": "2026-10-21", "values": ["At my desk", "dizzy", "something is wrong with me", "9 minutes", "slow exhale, told my manager"]}, {"exerciseId": "panic_log", "date": "2026-11-18", "values": ["Cinema, before the film", "hot face", "I will have to run out", "7 minutes", "stayed, long exhale"]}, {"exerciseId": "panic_log", "date": "2026-12-06", "values": ["Bus home", "tight chest", "here it comes again", "5 minutes", "long exhale, stayed on the bus"]}, {"exerciseId": "ladder_step", "date": "2026-11-02", "values": ["Supermarket", "Go in for one item at a quiet hour", "7", "Queued, no panic", "The queue was fine"]}, {"exerciseId": "ladder_step", "date": "2026-11-30", "values": ["Supermarket", "Full weekly shop at 6pm", "6", "Shaky but stayed", "Shaky passes"]}, {"exerciseId": "ladder_step", "date": "2026-12-13", "values": ["Cinema", "Sit at the aisle for a whole film", "5", "Stayed to the end", "Aisle seat is enough"]}, {"exerciseId": "thought_record", "date": "2026-12-14", "values": ["Waiting for the biopsy result", "If it is bad, I will not cope", "dread 8", "My father was diagnosed at my age", "I coped then, and I asked for help", "I do not know yet, and I can wait with someone", "5"]}], "readLessons": [1, 2, 3, 4, 5, 6, 7, 8], "rewardedExtra": 0, "breathingSessions": 23, "breathingSeconds": 3450, "panicFreeDays": 14, "lastCheckIn": "2026-12-15", "seenGuides": ["tools", "exercise", "learn", "pattern"]});


/// The same record in Arabic, so an Arabic screenshot shows Arabic answers
/// instead of English answers inside Arabic labels.
String _seedAr() => jsonEncode({"themeCode": "system", "localeCode": "system", "onboarded": true, "disclaimerAccepted": true, "paywallShown": true, "entries": [{"exerciseId": "panic_log", "date": "2026-08-14", "values": ["في الترام", "تسارع القلب", "سأسقط", "18 دقيقة", "عدّ عكسي من 100"]}, {"exerciseId": "panic_log", "date": "2026-09-09", "values": ["طابور السوق", "ضيق في الصدر", "سيرونني", "12 دقيقة", "خرجت ومشيت في الخارج"]}, {"exerciseId": "panic_log", "date": "2026-10-21", "values": ["على مكتبي", "دوار", "شيء خطأ في جسدي", "9 دقائق", "نفس طويل، وأخبرت مديري"]}, {"exerciseId": "panic_log", "date": "2026-11-18", "values": ["السينما قبل الفيلم", "حرارة في الوجه", "سأضطر للخروج", "7 دقائق", "بقيت، ونفس طويل"]}, {"exerciseId": "panic_log", "date": "2026-12-06", "values": ["في الباص إلى البيت", "ضيق في الصدر", "ها هي تأتي مرة أخرى", "5 دقائق", "نفس طويل، وبقيت في الباص"]}, {"exerciseId": "ladder_step", "date": "2026-11-02", "values": ["السوق", "ادخل لشراء شيء واحد في ساعة هادئة", "7", "وقفت في الطابور بلا هلع", "الطابور كان عاديًا"]}, {"exerciseId": "ladder_step", "date": "2026-11-30", "values": ["السوق", "تسوّق الأسبوع كاملًا في السادسة مساءً", "6", "ارتجفت لكنني بقيت", "الارتجاف يمر"]}, {"exerciseId": "ladder_step", "date": "2026-12-13", "values": ["السينما", "اجلس عند الممر لفيلم كامل", "5", "بقيت حتى النهاية", "مقعد الممر يكفي"]}, {"exerciseId": "thought_record", "date": "2026-12-14", "values": ["أنتظر نتيجة الخزعة", "إن كانت سيئة لن أتحمل", "رهبة 8", "تشخيص أبي في عمري", "تحمّلت حينها، وطلبت المساعدة", "لا أعرف بعد، ويمكنني الانتظار مع أحد", "5"]}], "readLessons": [1, 2, 3, 4, 5, 6, 7, 8], "rewardedExtra": 0, "breathingSessions": 23, "breathingSeconds": 3450, "panicFreeDays": 14, "lastCheckIn": "2026-12-15", "seenGuides": ["tools", "exercise", "learn", "pattern"]});

/// Material icons are not in the test bundle, so a capture without this draws
/// empty squares where every icon should be. The font ships with the SDK.
Future<void> _loadIconFont() async {
  var dir = Directory(Platform.resolvedExecutable).parent;
  while (dir.path != dir.parent.path) {
    final file = File(
        '${dir.path}/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (file.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      await loader.load();
      return;
    }
    dir = dir.parent;
  }
  // Walking off the top of the tree without finding the font used to mean the
  // capture carried on and drew an empty box where every icon should be, and
  // passed. The frames are the product, so this is an error.
  throw StateError(
      'MaterialIcons font not found above ${Platform.resolvedExecutable}');
}

Future<void> _loadFonts() async {
  const families = {
    'Noto Sans': [
      'assets/fonts/noto/NotoSans-Regular.ttf',
      'assets/fonts/noto/NotoSans-Bold.ttf',
    ],
    'Almarai': [
      'assets/fonts/almarai/Almarai-Regular.ttf',
      'assets/fonts/almarai/Almarai-Bold.ttf',
      'assets/fonts/almarai/Almarai-ExtraBold.ttf',
    ],
    'Amiri': [
      'assets/fonts/amiri/Amiri-Regular.ttf',
      'assets/fonts/amiri/Amiri-Bold.ttf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}

/// A 12.9" iPad's own surface: 1024x1366 points at 2x, the 2048x2732 that
/// App Store Connect takes for the iPad 13" set.
const Size _tablet = Size(2048, 2732);
const double _tabletDpr = 2.0;

/// The screens the iPad set shows, in frame order. The tablet pass captures
/// exactly these, so an iPad frame carries a real tablet render of the same
/// screen instead of a phone capture inside a wider bezel.
const _tabletScreens = {
  '01', '13', '02', '03', '04', '05', '06', '07', '08', '14', '09', '15', '16', '17', '18', '19', '20',
  '21',
};

/// Put every vertical scrollable back at its top.
///
/// A seed that taps a button below the fold reaches it with ensureVisible,
/// which leaves the page scrolled: the capture then starts mid-paragraph and
/// the screen's first lines are missing. The frame has to show the screen from
/// its first line, so the page goes back to the top before the shutter.
Future<void> _scrollToTop(WidgetTester tester) async {
  for (final element in find.byType(Scrollable).evaluate()) {
    final state = (element as StatefulElement).state;
    if (state is ScrollableState &&
        state.position.axis == Axis.vertical &&
        state.position.hasContentDimensions) {
      state.position.jumpTo(0);
    }
  }
  await tester.pump(const Duration(milliseconds: 300));
}

/// Put every vertical scrollable at the end of its content.
///
/// A page whose last rows at the top of its scroll are not paper cannot end a
/// tablet frame in paper: the program's two staggered columns run to the
/// bottom edge, so a 1366-point viewport taken at the top of the list stops
/// inside the "Stage 3" head and the device edge slices a heading and its
/// icon. The list's own end is the one place that page ends in its own paper,
/// so that is where the shutter goes - in both locales. Frame 05 is one slot of
/// a bilingual set and a buyer who switches language is looking at the same
/// position; showing the top of the page in one language and the end of it in
/// the other is a set assembled from two screens rather than translated.
const _tabletAtListEnd = {'04'};

Future<void> _scrollToEnd(WidgetTester tester) async {
  for (final element in find.byType(Scrollable).evaluate()) {
    final state = (element as StatefulElement).state;
    if (state is ScrollableState &&
        state.position.axis == Axis.vertical &&
        state.position.hasContentDimensions) {
      state.position.jumpTo(state.position.maxScrollExtent);
    }
  }
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _capture(
  WidgetTester tester, {
  required String path,
  required bool arabic,
  required Widget page,
  Future<void> Function(WidgetTester tester)? seed,
  double pixelRatio = 3.0,
  BillingState? billing,
  Size physical = const Size(_width, _height),
  double dpr = 3.0,
}) async {
  final key = GlobalKey();
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = physical;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        // A capture of a paid screen seeds the state that screen reads. The
        // paywall frame used to be generated with no store at all, so it
        // shipped its own "the store is not reachable" line onto a listing
        // image. Remove this override and the assertions below go red.
        if (billing != null)
          billingProvider.overrideWith(() => StubBilling(billing)),
      ],
      child: RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(Brightness.light, arabic: arabic),
          locale: Locale(arabic ? 'ar' : 'en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // the app lifts its type on a tablet through the same helper, so the
          // capture has to as well or the frames show a scale nobody ships
          builder: (ctx, child) => plateText(ctx, child!),
          home: page,
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 600));
  if (seed != null) {
    await seed(tester);
    await tester.pump(const Duration(milliseconds: 300));
  }

  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final file = File(path);
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    expect(bytes, isNotNull);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
  expect(file.lengthSync(), greaterThan(20000), reason: path);
}

/// The state a capture needs before the shutter, by screen index.
Future<void> Function(WidgetTester)? _seedFor(String index, bool arabic) {
  if (index == '13') {
    return (t) async {
      // a session mid-practice: tap Start, then let the clock run so the
      // phase, the count and the circle are all live
      final start = find.byType(FilledButton).first;
      await t.ensureVisible(start);
      await t.pump(const Duration(milliseconds: 200));
      await t.tap(start);
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      // the tap needed the page scrolled to reach the button; the frame shows
      // the screen from its first line, so the page returns to the top with
      // the session still running
      await _scrollToTop(t);
    };
  }
  if (index == '03') {
    return (t) async {
      // Grounding is tap-to-choose now: tap three ready options so the
      // capture shows a chosen state.
      final taps = arabic
          ? const ['باب', 'نافذة', 'الضوء']
          : const ['A door', 'A window', 'The light'];
      for (final label in taps) {
        final chip = find.text(label).first;
        await t.ensureVisible(chip);
        await t.pump(const Duration(milliseconds: 200));
        await t.tap(chip);
        await t.pump(const Duration(milliseconds: 200));
      }
      // reaching the chips scrolls the page; the frame has to show the
      // grounding card from its first line, so the page goes back to the top
      await _scrollToTop(t);
    };
  }
  return null;
}

void main() {
  // A plain `flutter test` must not write committed store art. This file writes
  // into fastlane/screenshots/<locale>/raw/, which is a shipped path, and until
  // now every suite run rewrote it - including runs that had nothing to do with
  // the store. The capture pass runs when a person asks for it:
  //
  //   CAPTURE_RAW=1 flutter test test/capture_screens_test.dart
  //
  // Without it the file is skipped, and says so, rather than passing quietly.
  if (Platform.environment['CAPTURE_RAW'] != '1') {
    test('capture the store raw frames', () {},
        skip: 'set CAPTURE_RAW=1 to render the raw frames into '
            'fastlane/screenshots: a plain test run does not write store art');
    return;
  }

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadIconFont();
    await _loadFonts();
  });

  for (final arabic in [false, true]) {
    final loc = arabic ? 'ar-SA' : 'en-US';
    final screens = <(String, Widget Function())>[
      ('01', () => const HomePage()),
      ('02', () => const BreathePage()),
      ('03', () => const GroundingPage()),
      ('04', () => const LearnPage()),
      ('05', () => const PatternPage()),
      ('06', () => const ExercisePage(exerciseId: 'panic_log')),
      ('07', () => const SettingsPage()),
      ('08', () => const ToolsPage()),
      ('09', () => const LessonPage(index: 5)),
      ('10', () => const PatternPage()),
      ('11', () => const PaywallPage()),
      ('12', () => const OnboardingPage()),
      ('13', () => const BreathePage()),
      // the tenth frame: the thought record, filled in rather than empty
      ('14', () => const ExercisePage(exerciseId: 'thought_record')),
      ('15', () => const PanicPage()),
      ('16', () => const ExercisePage(exerciseId: 'ladder_step')),
      ('17', () => const ExercisePage(exerciseId: 'worry_window')),
      ('18', () => const ExercisePage(exerciseId: 'body_scan')),
      ('19', () => const ExercisePage(exerciseId: 'values_compass')),
      ('20', () => const ExercisePage(exerciseId: 'safety_audit')),
      // a free lesson, open: the iPad set shows what a lesson gives you
      ('21', () => const LessonPage(index: 0)),
    ];

    for (final (index, build) in screens) {
      testWidgets('capture $loc $index', (tester) async {
        SharedPreferences.setMockInitialValues({
          'anxietytoolkit_state_v1': arabic ? _seedAr() : _seed(),
        });
        await _capture(
          tester,
          path: 'fastlane/screenshots/$loc/raw/$index.png',
          arabic: arabic,
          page: build(),
          pixelRatio: index == '13' ? 6.0 : 3.0,
          billing: index == '11'
              ? BillingState(
                  configured: true,
                  // No price: a price in a screenshot is right in one
                  // storefront and wrong in every other, so the frame shows
                  // the button and the product name and leaves the number to
                  // the store. The render test proves the price appears when
                  // the store does fill it in.
                  current: defaultOffering(lifetimePackage(price: '')),
                )
              : null,
          seed: _seedFor(index, arabic),
        );
      });
    }

    // the same ten screens at a tablet's own size, for the iPad set
    for (final (index, build) in screens.where(
        (s) => _tabletScreens.contains(s.$1))) {
      testWidgets('capture tablet $loc $index', (tester) async {
        SharedPreferences.setMockInitialValues({
          'anxietytoolkit_state_v1': arabic ? _seedAr() : _seed(),
        });
        await _capture(
          tester,
          path: 'fastlane/screenshots/$loc/raw-tablet/$index.png',
          arabic: arabic,
          page: build(),
          pixelRatio: _tabletDpr,
          physical: _tablet,
          dpr: _tabletDpr,
          seed: _seedFor(index, arabic) ??
              (_tabletAtListEnd.contains(index) ? _scrollToEnd : null),
        );

        if (index == '11') {
          // The listing image sells the paid version, so it carries the
          // store's own product and price and never the failure state.
          expect(find.textContaining('not reachable'), findsNothing,
              reason: 'the paywall frame rendered its failure state');
          // No number on the frame: a price is right in one storefront and
          // wrong in every other, and the button without one is what a person
          // sees before the store fills in their local price.
          expect(find.textContaining(r'$'), findsNothing,
              reason: 'the paywall frame must not carry a price');
          expect(find.textContaining('Pro Lifetime'), findsOneWidget,
              reason: 'the paywall frame must name what it sells');
        }
      });
    }
  }

}
