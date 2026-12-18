# AdMob records for anxietytoolkit (verified 2026-12-18)

Account `accounts/pub-1953373847953177`. There are FOUR manual, unlinked
app records named `anxietytoolkit` (audit run 50307883309), each with 5 ad
units (20 total), all `ACTION_REQUIRED`. The app itself is not duplicated;
only the AdMob records are. Exactly one pair is wired in this app (the
chosen pair below, pinned in code). The extra pair is NOT this app's: on
2026-12-18 Muhammad reassigned it to be renamed for `asvabprep`. It must
never be wired into anxietytoolkit, and it must not be deleted as a
duplicate of this app.

## Chosen pair (wired in AdConfig / gradle.properties / AdMob.xcconfig)
Chosen because it is the first complete set returned by the provision state
check (run 50307644509) and matches the earlier audit's 10 live units; both
platforms have all 5 formats.

Android app `ca-app-pub-1953373847953177~2140091790`
- banner `ca-app-pub-1953373847953177/5066541994`
- interstitial `ca-app-pub-1953373847953177/9894207740`
- rewarded `ca-app-pub-1953373847953177/8661017129`
- native `ca-app-pub-1953373847953177/5644292348`
- app-open `ca-app-pub-1953373847953177/8393423819`

iOS app `ca-app-pub-1953373847953177~1510335164`
- banner `ca-app-pub-1953373847953177/1722088157`
- interstitial `ca-app-pub-1953373847953177/6782843144`
- rewarded `ca-app-pub-1953373847953177/5495655518`
- native `ca-app-pub-1953373847953177/5683036971`
- app-open `ca-app-pub-1953373847953177/2843598135`

## Extra pair (NOT this app; reassigned to asvabprep, to be renamed)
Android app `ca-app-pub-1953373847953177~6758792411`
- app-open `ca-app-pub-1953373847953177/9813853671`
- banner `ca-app-pub-1953373847953177/4404091818`
- interstitial `ca-app-pub-1953373847953177/6954233538`
- native `ca-app-pub-1953373847953177/7790325562`
- rewarded `ca-app-pub-1953373847953177/2763707080`

iOS app `ca-app-pub-1953373847953177~5843282098`
- app-open `ca-app-pub-1953373847953177/6818607363`
- banner `ca-app-pub-1953373847953177/1757852372`
- interstitial `ca-app-pub-1953373847953177/9479274771`
- native `ca-app-pub-1953373847953177/4617976122`
- rewarded `ca-app-pub-1953373847953177/9444770708`

The chosen pair is manual/unlinked (`ACTION_REQUIRED`) until the app is
published and linked in the AdMob console; ad fill can be limited until then.
A guard test fails CI if the extra pair's app ids ever appear in this app's
code or native config.
