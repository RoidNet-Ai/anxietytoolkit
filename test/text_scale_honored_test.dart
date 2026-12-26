// The reader's own text size is honored, not overridden.
//
// Two defects lived here. The breathing page's tablet branch pinned the scale
// to 1.15 with MediaQuery.withClampedTextScaling, and the plate wrapper
// (core/widgets/plate.dart) replaced the reader's scaler outright with a fixed
// 1.3 on every tablet screen. Measured at the platform scale, the page reported
// 1.15 at 1.0, 1.3 and 2.0 - a reader who raised their text was shrunk and one
// who lowered it was enlarged.
//
// The rule this test holds: the reader's scale is multiplied, never replaced.
// Phone: effective == platform. Tablet: effective == platform * 1.3.
// Nothing is ever scaled down.
//
// Run with: flutter test test/text_scale_honored_test.dart --update-goldens
// to write the renders into test/goldens/ and look at them.
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anxietytoolkit/core/state/app_state.dart';
import 'package:anxietytoolkit/core/theme/app_theme.dart';
import 'package:anxietytoolkit/core/widgets/plate.dart';
import 'package:anxietytoolkit/features/breathe/breathe_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Size _tablet = Size(1024, 1366);
const Size _phone = Size(390, 844);
const double _dpr = 2.0;

Future<void> _pump(WidgetTester tester, Size size, double platformScale,
    {bool arabic = false}) async {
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
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(platformScale)),
        // app.dart wraps the app in plateText; the test does the same so the
        // measurement is taken in the tree the app actually builds. The
        // plateText call has to sit BELOW the MediaQuery that sets the platform
        // scale, or it reads the default 1.0 and multiplies that - which is how
        // this harness first reported 1.3 at every scale and made a working fix
        // look broken.
        child: Builder(builder: (inner) => plateText(inner, child!)),
      ),
      home: const BreathePage(),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 300));
}

/// The effective scale on the page's own body copy, read off the rendered
/// paragraph: 20 design points scaled by the tree in force at that point.
/// The effective scale on the page's own body copy, read off the rendered
/// paragraph: 20 design points scaled by the tree in force at that point.
///
/// It reads the first Text inside the Scaffold body, not the last RichText in
/// the tree: the AppBar title is clamped by Material to 1.34, so "last" made
/// the printed figure depend on which widget happened to come last - at 2.0 it
/// reported the AppBar's clamp as if it were the page's.
double _effective(WidgetTester tester) {
  final body = find.descendant(
    of: find.byType(Scaffold),
    matching: find.byType(Text),
  );
  final rt = tester.widget<RichText>(find
      .descendant(
        of: body.first,
        matching: find.byType(RichText),
      )
      .first);
  return rt.textScaler.scale(20) / 20;
}

void main() {
  for (final entry in <String, Size>{'tablet': _tablet, 'phone': _phone}.entries) {
    final isTablet = entry.key == 'tablet';
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('${entry.key} at platform scale $scale keeps the reader size',
          (tester) async {
        await _pump(tester, entry.value, scale);
        expect(tester.takeException(), isNull);
        final expected = isTablet ? scale * kPlateTypeScale : scale;
        final got = _effective(tester);
        // ignore: avoid_print
        print('MEASURED ${entry.key} platform=$scale effective=$got expected=$expected');
        expect(got, closeTo(expected, 0.001),
            reason: 'the page reported $got at platform scale $scale; the '
                'reader\'s own setting must be multiplied, never replaced');
        // The largest scale the app allows is 2.0; render it and look.
        if (scale == 2.0) {
          await expectLater(find.byType(MaterialApp),
              matchesGoldenFile('goldens/breathe_${entry.key}_scale_2_0.png'));
        }
      });
    }
  }
}
