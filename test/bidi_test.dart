import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:anxietytoolkit/core/l10n/bidi.dart';
import 'package:anxietytoolkit/core/state/app_state.dart';
import 'package:anxietytoolkit/features/tools/exercise_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child, {required bool arabic}) => MaterialApp(
      locale: Locale(arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: child,
    );

Future<void> _pump(WidgetTester tester, {required bool arabic}) async {
  tester.view.physicalSize = const Size(1080, 2290);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(
          await SharedPreferences.getInstance())],
      child: _host(const ExercisePage(exerciseId: 'panic_log'), arabic: arabic),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'anxietytoolkit_state_v1':
          '{"themeCode":"system","localeCode":"system","onboarded":true,'
          '"disclaimerAccepted":true,"paywallShown":true,"readLessons":[],'
          '"seenGuides":["exercise"],'
          '"rewardedExtra":0,"breathingSessions":0,"breathingSeconds":0,'
          '"panicFreeDays":0,"lastCheckIn":"","entries":['
          '{"exerciseId":"panic_log","date":"2026-12-06","values":["Bus home, '
          'on the 14.32 from the high street with the windows shut and the '
          'heating on","tight chest, hands shaking","here it comes again",'
          '"5 minutes","long exhale, stayed on the bus"]}]}',
    });
  });

  testWidgets('an English answer inside an Arabic row is isolated', (tester) async {
    await _pump(tester, arabic: true);
    expect(tester.takeException(), isNull);
    expect(find.text(bidiIsolated('tight chest, hands shaking')), findsOneWidget);
  });

  testWidgets('an Arabic answer inside an English row is isolated', (tester) async {
    SharedPreferences.setMockInitialValues({
      'anxietytoolkit_state_v1':
          '{"themeCode":"system","localeCode":"system","onboarded":true,'
          '"disclaimerAccepted":true,"paywallShown":true,"readLessons":[],'
          '"seenGuides":["exercise"],'
          '"rewardedExtra":0,"breathingSessions":0,"breathingSeconds":0,'
          '"panicFreeDays":0,"lastCheckIn":"","entries":['
          '{"exerciseId":"panic_log","date":"2026-12-06","values":["في الباص '
          'عائدًا إلى البيت مع ازدحام الطريق وإغلاق النوافذ","ضيق في الصدر '
          'ورجفة في اليدين","ها هي تأتي مرة أخرى","5 دقائق","تنفّس طويل '
          'والبقاء في الباص"]}]}',
    });
    await _pump(tester, arabic: false);
    expect(tester.takeException(), isNull);
  });

  test('the isolate wraps both directions', () {
    expect(bidiIsolated('Bus home'), '\u2068Bus home\u2069');
    expect(bidiIsolated('في الباص'), '\u2068في الباص\u2069');
    expect(bidiIsolated(''), '');
  });
}
