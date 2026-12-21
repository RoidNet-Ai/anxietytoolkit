// The breathing practice on a tablet: the page has to fill the screen.
//
// The screen used to open a top-aligned list with a fixed 250-point
// illustration, so on a 1024x1366 tablet the practice ended just past half the
// height and the lower half of the page was empty paper. The layout was fixed;
// this is the guard that keeps it fixed, because the phone layout and the
// tablet layout share one file and a tidy-up of the phone list can quietly put
// the tablet back on it. Nothing here reads pixels: the page is laid out at a
// tablet's own size and the bottom of the last row is compared with the screen
// height, which is the same measurement a person makes looking at it.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anxietytoolkit/core/state/app_state.dart';
import 'package:anxietytoolkit/core/theme/app_theme.dart';
import 'package:anxietytoolkit/features/breathe/breathe_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A 12.9" iPad in points: the surface the practice was reported short on.
const Size _tablet = Size(1024, 1366);
const double _dpr = 2.0;

/// The last row of the page is the free-practice line, whose lock is the one
/// icon that appears nowhere else on this screen.
final _lastRow = find.byIcon(Icons.lock_open_rounded);

Future<void> _pump(WidgetTester tester,
    {required bool arabic, Size size = _tablet}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size * _dpr;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light, arabic: arabic),
      locale: Locale(arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const BreathePage(),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 300));
}

/// How far down the screen the page's content reaches, as a fraction of the
/// height: 1.0 is the bottom edge, 0.51 is where it stopped on a tablet.
double _reached(WidgetTester tester, Size size) {
  final bottom = tester.getBottomLeft(_lastRow).dy;
  return bottom / size.height;
}

void main() {
  for (final arabic in [false, true]) {
    final loc = arabic ? 'ar' : 'en';

    testWidgets('tablet, idle: the practice fills the height ($loc)',
        (tester) async {
      await _pump(tester, arabic: arabic);
      expect(tester.takeException(), isNull);
      expect(_reached(tester, _tablet), greaterThan(0.85),
          reason: 'the idle page stopped at '
              '${(_reached(tester, _tablet) * 100).toStringAsFixed(0)}% of the '
              'tablet height, so the practice sits in the top half with empty '
              'paper under it');
    });

    testWidgets('tablet, running: the practice fills the height ($loc)',
        (tester) async {
      await _pump(tester, arabic: arabic);
      await tester.tap(find.byType(FilledButton).first);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(tester.takeException(), isNull);
      expect(_reached(tester, _tablet), greaterThan(0.85),
          reason: 'a running session stopped at '
              '${(_reached(tester, _tablet) * 100).toStringAsFixed(0)}% of the '
              'tablet height');
    });

    testWidgets('tablet, landscape: the practice fills the height ($loc)',
        (tester) async {
      const landscape = Size(1366, 1024);
      await _pump(tester, arabic: arabic, size: landscape);
      expect(tester.takeException(), isNull);
      expect(_reached(tester, landscape), greaterThan(0.85),
          reason: 'the landscape page stopped at '
              '${(_reached(tester, landscape) * 100).toStringAsFixed(0)}% of '
              'the height');
    });
  }

  testWidgets('phone keeps its own page, and it still fits', (tester) async {
    // A phone is the size the page shipped at. The tablet arrangement must not
    // reach down to it: this one scrolls, and a phone that quietly switched to
    // the tablet arrangement would push the controls off the screen instead.
    const phone = Size(390, 844);
    await _pump(tester, arabic: false, size: phone);
    expect(tester.takeException(), isNull);
    expect(find.byType(ListView), findsOneWidget,
        reason: 'the phone lost its scrolling list');
    // The whole page is reachable: the last row is there once the list is
    // scrolled to the end.
    await tester.scrollUntilVisible(_lastRow, 200,
        scrollable: find.byType(Scrollable).first);
    expect(_lastRow, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
