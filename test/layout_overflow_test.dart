// Layout guard: every screen, in both languages, laid out at a raised text
// scale. Flutter reports a clipped or overflowing row as an error while the
// frame is laid out, so pumping these screens with the platform text scale up
// catches "text runs off the card" defects without a human reading pixels.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// A used app: real numbers in the counters, real answers in the log, so a
/// crowded state is what gets laid out rather than an empty one.
String _seed() => jsonEncode({
      "themeCode": "system",
      "localeCode": "system",
      "onboarded": true,
      "disclaimerAccepted": true,
      "paywallShown": true,
      "entries": [
        {
          "exerciseId": "panic_log",
          "date": "2026-11-18",
          "values": ["Cinema, before the film", "hot face", "I will have to run out", "7 minutes", "stayed, long exhale"],
        },
        {
          "exerciseId": "panic_log",
          "date": "2026-12-06",
          "values": ["Bus home", "tight chest", "here it comes again", "5 minutes", "long exhale, stayed on the bus"],
        },
        {
          "exerciseId": "ladder_step",
          "date": "2026-12-13",
          "values": ["Cinema", "Sit at the aisle for a whole film", "5", "Stayed to the end", "Aisle seat is enough"],
        },
      ],
      "readLessons": [1, 2, 3, 4, 5, 6, 7, 8],
      "rewardedExtra": 0,
      "breathingSessions": 23,
      "breathingSeconds": 3450,
      "panicFreeDays": 14,
      "lastCheckIn": "2026-12-15",
    });

void main() {
  final screens = <String, Widget Function()>{
    'home': () => const HomePage(),
    'breathe': () => const BreathePage(),
    'grounding': () => const GroundingPage(),
    'panic': () => const PanicPage(),
    'learn': () => const LearnPage(),
    'pattern': () => const PatternPage(),
    'panic log': () => const ExercisePage(exerciseId: 'panic_log'),
    'settings': () => const SettingsPage(),
    'tools': () => const ToolsPage(),
    'lesson': () => const LessonPage(index: 5),
    'paywall': () => const PaywallPage(),
    'onboarding': () => const OnboardingPage(),
  };

  for (final arabic in [false, true]) {
    final loc = arabic ? 'ar' : 'en';
    for (final entry in screens.entries) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('$loc ${entry.key} lays out at text scale $scale',
            (tester) async {
          SharedPreferences.setMockInitialValues(
              {'anxietytoolkit_state_v1': _seed()});
          final prefs = await SharedPreferences.getInstance();
          tester.view.physicalSize = const Size(1080, 2290);
          tester.view.devicePixelRatio = 3.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [prefsProvider.overrideWithValue(prefs)],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.build(Brightness.light, arabic: arabic),
                locale: Locale(arabic ? 'ar' : 'en'),
                supportedLocales: const [Locale('en'), Locale('ar')],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: entry.value(),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));
          await tester.pump(const Duration(milliseconds: 600));
          expect(tester.takeException(), isNull,
              reason: '$loc ${entry.key} overflows at text scale $scale');
        });
      }
    }
  }
}
