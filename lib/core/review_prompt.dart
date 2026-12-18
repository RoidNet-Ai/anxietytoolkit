import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'config/app_config.dart';

/// Store rating request, value-moment rule (Muhammad, 2026-12-18):
/// ask only after a real value moment (here: the user has finished at
/// least 3 lessons and has just finished another one), never at first
/// open, never at launch, never during a task or a calming practice.
/// No incentives and no satisfaction pre-screening. Official
/// Google/Apple UI first with a 3-second timeout; if it does not
/// respond, skip silently and carry on. At most once per 90 days and
/// at most 3 times ever. It must never block the app. The manual rate
/// button in Settings always opens the store page instead.
/// Reference implementation: yds lib/core/review_prompt.dart.
const int reviewPromptMinFinishedLessons = 3;
const int reviewPromptMaxShown = 3;
const int reviewPromptCooldownDays = 90;

bool reviewPromptEligible({
  required bool valueMoment,
  required int finishedLessons,
  required int shownCount,
  required int lastShownMs,
  required int nowMs,
}) {
  if (!valueMoment) return false;
  if (finishedLessons < reviewPromptMinFinishedLessons) return false;
  if (shownCount >= reviewPromptMaxShown) return false;
  const cooldownMs = reviewPromptCooldownDays * 24 * 60 * 60 * 1000;
  if (lastShownMs > 0 && nowMs - lastShownMs < cooldownMs) return false;
  return true;
}

/// True when a prompt would be attempted now. The lesson page uses
/// this to avoid stacking the rating prompt on the interstitial that
/// normally follows a finished lesson: one thing at a time.
bool reviewPromptDue(SharedPreferences prefs, {required int finishedLessons}) {
  return reviewPromptEligible(
    valueMoment: true,
    finishedLessons: finishedLessons,
    shownCount: prefs.getInt('review_prompt_count') ?? 0,
    lastShownMs: prefs.getInt('review_prompt_last_ms') ?? 0,
    nowMs: DateTime.now().millisecondsSinceEpoch,
  );
}

/// Call only from a finished-lesson value moment, after the user is
/// back on the programme list. Fail-silent in every branch.
Future<void> maybeAskReviewAfterValue(
  SharedPreferences prefs, {
  required int finishedLessons,
}) async {
  try {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final eligible = reviewPromptEligible(
      valueMoment: true,
      finishedLessons: finishedLessons,
      shownCount: prefs.getInt('review_prompt_count') ?? 0,
      lastShownMs: prefs.getInt('review_prompt_last_ms') ?? 0,
      nowMs: nowMs,
    );
    if (!eligible) return;
    await prefs.setInt(
      'review_prompt_count',
      (prefs.getInt('review_prompt_count') ?? 0) + 1,
    );
    await prefs.setInt('review_prompt_last_ms', nowMs);
    final r = InAppReview.instance;
    final available = await r.isAvailable().timeout(
      const Duration(seconds: 3),
      onTimeout: () => false,
    );
    if (!available) return;
    await r.requestReview().timeout(
      const Duration(seconds: 3),
      onTimeout: () {},
    );
  } catch (_) {
    // Rating request is best-effort only; never block the app.
  }
}

/// Manual Settings rate button: every tap opens the store page for
/// this app (Play on Android, App Store on iOS). Never the in-app
/// review sheet, which the stores may silently suppress.
Future<void> openStorePageForRating() async {
  final url = defaultTargetPlatform == TargetPlatform.iOS
      ? AppConfig.appStoreUrl
      : AppConfig.playStoreUrl;
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    // No store handler available; nothing else to do.
  }
}
