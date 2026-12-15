# Anxiety Toolkit: Panic & Worry

CBT skills for panic and worry. Flutter, Riverpod, GoRouter, English and
Arabic (RTL, Latin digits in both).

## What it does
- Moment-of-panic practices: four breathing patterns with real timings
  (`lib/core/data/tools.dart`), 5-4-3-2-1 grounding, and a panic log.
- Structured CBT work: thought record, worry window, exposure ladder, each a
  fixed form with saved entries.
- 18 lessons in four stages (`lib/core/data/lessons.dart`), and a one-tap
  daily check-in that counts days without panic (a count, not a streak).

## Run it
```
flutter pub get
flutter test
flutter run
```

## Verified
`flutter analyze` clean and `flutter test` passing (6 tests: lesson content in
both languages, exercise fields, breathing timings, the free-tier gate, and the
rule that practices are never paywalled).

## What is not wired yet (nothing here is published)
1. **AdMob**: `lib/core/ads/ad_config.dart` has empty ids, so
   `AdConfig.isConfigured` is false and the app runs with ads off. When the app
   has its own AdMob record, put the app id in `android/gradle.properties`
   (`ADMOB_APP_ID_ANDROID`) and the five unit ids in `ad_config.dart`.
2. **RevenueCat**: `BillingConfig` reads `RC_ANDROID_KEY` / `RC_IOS_KEY` from
   `--dart-define`; without them billing fails closed. Products:
   `pro_lifetime`, `pro_lifetime_discount`, entitlement `pro`.
3. **Signing secrets** are the owner's to upload; this repo has none.

## Store art
`python3 store/make_art.py` writes every frame in both locales with the
approved template in `store/artkit.py`. Copy and keywords: `store/listing.md`.
Research numbers: `docs/store/research.md`.
