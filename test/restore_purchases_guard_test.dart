// Restore Purchases guard (Apple Guideline 3.1.1 rejection, 2026-12-31)
// plus the Android double-press-back-to-exit guard (owner rule
// 2026-12-29). Fails CI if the distinct Restore Purchases button
// disappears from Settings or the paywall, if restore ever becomes
// automatic at launch, or if the double-back behaviour is removed.
// Do not weaken this test to pass; fix the app instead.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('distinct Restore Purchases button exists in Settings and paywall',
      () {
    final settings = _read('lib/features/settings/settings_page.dart');
    final paywall = _read('lib/features/paywall/paywall_page.dart');
    final button = _read('lib/core/billing/restore_purchases_button.dart');
    expect(settings, contains('RestorePurchasesButton'),
        reason: 'Settings must show the Restore Purchases button');
    expect(paywall, contains('RestorePurchasesButton'),
        reason: 'paywall and discount offer must show the button');
    expect(button, contains("ValueKey('restorePurchasesButton')"));
    expect(button, contains("context.tr('restorePurchases')"));
    // Plain-words outcomes for success, none and error.
    for (final key in ['restoreSuccess', 'restoreNone', 'restoreError']) {
      expect(button, contains(key), reason: 'missing outcome $key');
    }
  });

  test('restore labels are exact in English and Arabic', () {
    final strings = _read('lib/core/l10n/strings.dart');
    expect(strings, contains("'restorePurchases': 'Restore Purchases'"));
    expect(strings, contains("'restorePurchases': 'استعادة المشتريات'"));
    expect(strings, contains("'paywallRestore': 'Restore Purchases'"));
    expect(strings, contains("'paywallRestore': 'استعادة المشتريات'"));
  });

  test('restore is tap-only, never automatic at launch', () {
    final billing = _read('lib/core/billing/billing.dart');
    // Exactly one restorePurchases() call site, inside restore().
    final calls = 'Purchases.restorePurchases()'.allMatches(billing).length;
    expect(calls, 1, reason: 'restorePurchases must have one call site');
    final restoreAt = billing.indexOf('Future<RestoreOutcome> restore()');
    final callAt = billing.indexOf('Purchases.restorePurchases()');
    expect(restoreAt, greaterThanOrEqualTo(0));
    expect(callAt, greaterThan(restoreAt),
        reason: 'the only restore call must live inside restore()');
    // No other file may call it (launch, app shell, main, paywall init).
    final libFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in libFiles) {
      if (f.path.endsWith('billing.dart')) continue;
      expect(f.readAsStringSync(), isNot(contains('restorePurchases()')),
          reason: '${f.path} must not restore automatically');
    }
    // The button is the only caller of the notifier restore().
    final button = _read('lib/core/billing/restore_purchases_button.dart');
    expect(button, contains('.restore()'));
  });

  test('Android back on home is double-press to exit', () {
    final app = _read('lib/app.dart');
    expect(app, contains('PopScope'));
    expect(app, contains("context.tr('pressBackAgain')"));
    expect(app, contains('Duration(seconds: 2)'));
    expect(app, contains('SystemNavigator.pop()'));
    expect(app, contains('shell.goBranch(0)'),
        reason: 'back from another tab returns home first');
    final strings = _read('lib/core/l10n/strings.dart');
    expect(strings, contains("'pressBackAgain': 'Press back again to exit'"));
    expect(strings, contains('اضغط رجوع مرة أخرى للخروج'));
  });

  test('no tracking usage description in any iOS locale', () {
    final iosFiles = Directory('ios')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) =>
            f.path.endsWith('.strings') || f.path.endsWith('Info.plist'));
    for (final f in iosFiles) {
      expect(f.readAsStringSync(),
          isNot(contains('NSUserTrackingUsageDescription')),
          reason: '${f.path} must not declare tracking (no ATT)');
    }
    final pubspec = _read('pubspec.yaml');
    // Dependency lines only; a comment naming the banned package is fine.
    expect(pubspec,
        isNot(contains(RegExp(r'^\s+firebase_analytics:', multiLine: true))));
    expect(
        pubspec,
        isNot(contains(
            RegExp(r'^\s+app_tracking_transparency:', multiLine: true))));
  });
}
