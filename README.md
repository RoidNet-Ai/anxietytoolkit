# Anxiety Toolkit: Panic & Worry

CBT skills for panic and worry. Flutter, Riverpod, GoRouter, English and
Arabic (RTL, Latin digits in both).

## What it does
- Moment-of-panic practices: seven breathing patterns with real timings
  (`lib/core/data/tools.dart`), 5-4-3-2-1 grounding, and a panic log.
- Structured CBT work: eleven written tools (thought record, worry window, panic
  log, exposure ladder, body scan, safety-behavior audit, values compass,
  uncertainty experiment, small plan, support request and appointment note), each a fixed form with saved entries.
- 88 lessons in eight stages (`lib/core/data/lessons*.dart`), and a one-tap
  daily check-in that counts days without panic (a count, not a streak).

## Look
One identity of its own, not a shared template: warm paper, plum ink, apricot
light and olive calm (`lib/core/theme/app_theme.dart`); Amiri for headings in
both languages (a book serif in English, a Naskh in Arabic) over Almarai or Noto
Sans for reading; and a drawing on every screen, all of it painted in code in
one style (`lib/core/art/illustration.dart`).

## Run it
```
flutter pub get
flutter test
flutter run
```

## Verified
`flutter analyze` clean and `flutter test` passing: lesson content in both
languages and every stage full, exercise fields, breathing timings, the
free-tier gate, the rule that practices are never paywalled, the store copy
stating the real lesson count, and the saved panic log staying bidi-safe.

## What is not wired yet (nothing here is published)
1. **AdMob**: `lib/core/ads/ad_config.dart` has empty ids, so
   `AdConfig.isConfigured` is false and the app runs with ads off. When the app
   has its own AdMob record, put the app id in `android/gradle.properties`
   (`ADMOB_APP_ID_ANDROID`) and the five unit ids in `ad_config.dart`.
2. **RevenueCat**: `BillingConfig` reads `RC_ANDROID_KEY` / `RC_IOS_KEY` from
   `--dart-define`; without them billing fails closed. Products:
   `pro_lifetime`, discount `pro_lifetime_discount` on Play / `pro_lifetime_offer` on Apple (the plain discount id is burned on App Store Connect), entitlement `pro`.
3. **Signing secrets** are the owner's to upload; this repo has none.

## Store art
`python3 store/make_art.py` writes every frame in both locales with the shared
sheet kit in RoidNet-Ai/roidnet-workflows under `store-sheet` (set
`STORE_SHEET_PATH` if it is not checked out beside this repo). This repo supplies
only its palette names, copy and captures, in `store/sheet_config.py`.
Copy and keywords: `store/listing.md`.
Research numbers: `docs/store/research.md`.
