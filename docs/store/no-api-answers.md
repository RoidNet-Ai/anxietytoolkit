# anxietytoolkit — no-API store answers (prepared 2026-12-18, NOT API-filled)

App: Anxiety Toolkit: Panic & Worry
Package/bundle: com.roidnet.anxietytoolkit (suffix: anxietytoolkit)
Privacy: https://roidnet.com/links/app-privacy.html
Terms: https://roidnet.com/links/app-terms.html

These fields have no usable API (Apple App Privacy questionnaire, Google
Play Data Safety / App content declarations, Play category/tags). The
answers below are copy-ready only; they were not filled by API.

## Apple App Privacy (matches ios/Runner/PrivacyInfo.xcprivacy + AdMob/ATT)

Tracking: Yes

Data used to track you (Not linked to you):
1. Device ID — Purposes: Third-Party Advertising — Linked: No — Tracking: Yes
2. Advertising Data — Purposes: Third-Party Advertising — Linked: No — Tracking: Yes
3. Product Interaction — Purposes: Third-Party Advertising — Linked: No — Tracking: Yes

Data linked to you: None (no account, no login, anonymous RevenueCat ID)

Data not linked to you:
1. Purchase — Purposes: App Functionality — Linked: No — Tracking: No

Note: dashboard wording is "Purchase" only. In App Store Connect the
checkbox itself is labelled "Purchase History"; tick that one box.
ATT prompt is requested before tracking; declining gives
non-personalized ads. UMP consent where required.

## Google Play — store settings (no API)

- App type: App
- Category: Health & Fitness
- Tags (verbatim from RoidNet skills official list, English):
  Health & fitness, Self-help, Meditation, Notebook, Sleep
  (Do not use "Medical": the app makes no diagnosis/treatment claim.)
- Privacy policy URL: https://roidnet.com/links/app-privacy.html
- Contact email: info@roidnet.com
- Contact phone: +905510185488
- Contact website: https://roidnet.com/

## Google Play — App content declarations (no API)

- Ads: Yes (once the AdMob IDs are wired in code; the AdMob record and
  5 formats per platform exist. If a build ships with empty AdConfig IDs,
  this must be No for that build — verify the shipped build.)
- In-app purchases / Purchases: Yes
- App access: All functionality is available without restrictions
  (no sign-in, no account, no demo credentials)
- Target audience: 18+
- Content rating: Everyone / PEGI 3 expected (no violence, gambling,
  user content, or unrestricted web; health/wellness topics only)
- Financial features: No — my app doesn't provide any financial features
- Health apps declaration (exact Play Console menu choice):
  Stress management, relaxation, mental acuity
  (Not a Medical choice: no diagnosis, treatment, or medical device.
  Self-help CBT skills only, with disclaimer and crisis guidance.)
- Government apps: No
- News app: No
- COVID-19 / contact tracing: No

## Google Play — Data Safety (no API)

With ads wired (intended release state):
- Collects/shares data: Yes
- Encrypted in transit: Yes
- Account creation: My app does not allow users to create an account
- Data deletion: No (no account; on-device entries are deletable in-app)
- Financial info / Purchase history: Collected, not shared —
  App functionality — Required
- Device or other IDs: Collected and shared — Advertising or marketing
- App activity / App interactions: Collected and shared —
  Advertising or marketing
- Nothing else: no name, email, location, health data, messages, or
  user content leaves the device. Thought records, panic log and ladder
  entries stay on the device only.

The dashboard Data Safety CSV currently declares Purchase only (written
when AdConfig had no IDs). Regenerate it with Device or other IDs + App
interactions before submission if the shipped build serves ads.

## Apple fields filled by API in this preparation (for reference)

Copyright, MANUAL release, categories (Health & Fitness / Education),
age-rating answers (advertising Yes, health/wellness topics Yes, medical
information infrequent/mild, all else None/No), content rights
(does not use third-party content), availability (175 territories),
free app price, IAPs pro_lifetime + pro_lifetime_discount with prices,
localizations, availability and review screenshots, review notes,
screenshots and header/search placements. No build was uploaded and
nothing was submitted for review.
