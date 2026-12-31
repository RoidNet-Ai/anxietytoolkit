#!/usr/bin/env bash
# Fresh-install RELEASE proof on the booted emulator, exact APK that ships:
# launcher icon, cold launch, onboarding, disclaimer, first paywall -> close
# -> discount offer -> close -> home, banner above the bottom bar, Learn
# rewarded entry + rewarded ad, native ad in the programme list (labelled),
# locked lesson, settings, Arabic UI with Latin digits, free lesson finished
# -> interstitial, background -> return -> app-open. Screenshots + logcat are
# the evidence; ADPROOF lines state each format from the log, never assumed.
# A format with no fill is reported with its load error code and fails the
# run honestly instead of being claimed as shown.
# Usage: release_emulator.sh <apk> <outdir>
set -uo pipefail
APK="$1"; OUT="${2:-release-out}"
PKG=com.roidnet.anxietytoolkit
mkdir -p "$OUT"
adb shell settings put global anr_show_background 0 || true
adb shell am force-stop com.google.android.apps.nexuslauncher || true
adb uninstall "$PKG" >/dev/null 2>&1 || true
echo "== install $APK =="
adb install -r "$APK" 2>&1 | tee "$OUT/install.txt"
adb shell dumpsys package "$PKG" | grep -E 'versionCode|versionName' | head -4 || true
sha256sum "$APK" | tee "$OUT/apk-sha256.txt" || true
read W H <<EOF2
$(adb shell wm size | sed 's/.*: //' | tr 'x' ' ')
EOF2
echo "screen ${W}x${H}"
shot() { local f="$OUT/$1.png"; for i in 1 2; do adb exec-out screencap -p > "$f" 2>/dev/null; [ -s "$f" ] && break; sleep 2; done; [ -s "$f" ] || { echo "::error::screencap wrote nothing for $1 after two attempts; this lane's evidence would be missing that frame"; exit 1; }; echo "captured $1"; }
dump() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true; adb pull /sdcard/ui.xml "$OUT/ui-$1.xml" >/dev/null 2>&1 || true; }
tap_text() {
  local needle="$1"
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1 || true
  python3 - "$needle" > /tmp/tap.txt <<'PYEOF'
import re,sys
needle=sys.argv[1]
try: xml=open('/tmp/ui.xml',encoding='utf-8',errors='ignore').read()
except OSError: sys.exit(0)
for m in re.finditer(r'<node[^>]*>',xml):
    tag=m.group(0)
    labels=re.findall(r'(?:text|content-desc)="([^"]*)"',tag)
    b=re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',tag)
    if b and any(needle.lower() in l.lower() for l in labels if l):
        print((int(b.group(1))+int(b.group(3)))//2,(int(b.group(2))+int(b.group(4)))//2); break
PYEOF
  local x y; read -r x y < /tmp/tap.txt || true
  if [ -z "${x:-}" ]; then echo "tap not found: $needle"; return 1; fi
  echo "tap $needle at $x $y"; adb shell input tap "$x" "$y"; sleep 4
}
wait_log() {
  local pat="$1" secs="$2" label="$3" i=0
  while [ "$i" -lt "$secs" ]; do
    if adb logcat -d 2>/dev/null | grep -q "$pat"; then echo "ADPROOF $label OK"; return 0; fi
    sleep 3; i=$((i+3))
  done
  echo "ADPROOF $label MISSING (no '$pat' in ${secs}s)"; return 1
}
close_ad() {
  for i in 1 2 3 4 5 6; do
    adb shell input tap $((W*94/100)) $((H*4/100)); sleep 2
    adb shell input tap $((W*6/100)) $((H*4/100)); sleep 2
    adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
    adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1 || true
    if grep -qE 'Settings|الإعدادات' /tmp/ui.xml && ! grep -q 'Test Ad' /tmp/ui.xml; then echo "ad closed"; return 0; fi
    adb shell input keyevent KEYCODE_BACK; sleep 2
  done
  echo "close_ad: could not confirm return to app"; return 1
}

# Poll the UI dump for a restore outcome message (the SnackBar lives
# 5s, so a fixed sleep misses it). Copies the winning dump to ui-$1.xml.
wait_restore_result() {
  local name="$1" i=0
  while [ "$i" -lt 50 ]; do
    adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
    adb pull /sdcard/ui.xml "$OUT/ui-$name.xml" >/dev/null 2>&1 || true
    if grep -qE "No previous purchase|Your purchase is back|Restore did not finish" "$OUT/ui-$name.xml"; then
      echo "RESTOREPROOF $name result found after ${i}s"
      cp "$OUT/ui-$name.xml" "$OUT/ui-${name%%_*}.xml" || true
      shot "$name"
      tap_text "OK" || true
      sleep 2
      return 0
    fi
    # A leftover SnackBar can swallow the first tap; tap once more.
    if [ "$i" = "12" ] || [ "$i" = "30" ]; then tap_text "Restore Purchases" || true; fi
    sleep 2; i=$((i+2))
  done
  echo "RESTOREPROOF $name result MISSING after 50s"
  shot "$name"
  return 1
}
focus_is_app() {
  local i=0
  while [ "$i" -lt 3 ]; do
    if adb shell dumpsys activity activities 2>/dev/null | grep -E 'topResumedActivity|mResumedActivity' | grep -q "$PKG"; then
      return 0
    fi
    sleep 2; i=$((i+1))
  done
  return 1
}

# --- Launcher icon proof ---
adb shell input keyevent KEYCODE_HOME; sleep 3
adb shell input swipe $((W/2)) $((H*95/100)) $((W/2)) $((H*40/100)) 300; sleep 3
# Back to the top of the drawer, where Anxiety Toolkit sorts first.
adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*85/100)) 300; sleep 2
adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*85/100)) 300; sleep 2
shot 00_launcher_drawer; dump 00
grep -o 'Anxiety Toolkit' "$OUT/ui-00.xml" | head -2 || echo "icon label not in drawer dump (see screenshot)"
adb shell input keyevent KEYCODE_HOME; sleep 2

adb logcat -c || true
echo "== cold launch =="
adb shell am start -S -W -n "$PKG/.MainActivity" 2>&1 | tee "$OUT/launch.txt" || true
sleep 12
tap_text "Wait" || true
tap_text "Consent" || tap_text "Do not consent" || true
shot 01_onboarding; dump 01
tap_text "Start" || true
sleep 4
shot 02_disclaimer; dump 02
# The accept button is below the fold: scroll the disclaimer to its end.
for i in 1 2 3; do adb shell input swipe $((W/2)) $((H*80/100)) $((W/2)) $((H*25/100)) 400; sleep 2; done
shot 02b_disclaimer_end; dump 02b
tap_text "I understand" || true
sleep 6
shot 03_paywall_once; dump 03
adb shell input swipe $((W/2)) $((H*80/100)) $((W/2)) $((H*35/100)) 400; sleep 2
shot 03b_paywall_buttons; dump 03b
# Restore Purchases button on the paywall (Guideline 3.1.1): visible,
# tap-only, plain-words result. No purchase exists on this emulator
# account, so "no previous purchase" (or a retryable error) is the
# honest expected answer; success would also pass.
grep -q "Restore Purchases" "$OUT/ui-03b.xml" && echo "RESTOREPROOF paywall-button OK" || echo "RESTOREPROOF paywall-button MISSING"
tap_text "Restore Purchases" || true
wait_restore_result 03c_paywall_restore_result && echo "RESTOREPROOF paywall-tap-responded OK" || echo "RESTOREPROOF paywall-tap-responded MISSING"
sleep 6
tap_text "Not now" || tap_text "Close" || true
sleep 5
shot 04_discount_offer; dump 04
adb shell input swipe $((W/2)) $((H*80/100)) $((W/2)) $((H*35/100)) 400; sleep 2
shot 04b_discount_buttons; dump 04b
grep -q "Restore Purchases" "$OUT/ui-04b.xml" && echo "RESTOREPROOF discount-button OK" || echo "RESTOREPROOF discount-button MISSING"
tap_text "Restore Purchases" || true
wait_restore_result 04c_discount_restore_result && echo "RESTOREPROOF discount-tap-responded OK" || echo "RESTOREPROOF discount-tap-responded MISSING"
sleep 6
tap_text "Continue with the free lessons" || tap_text "Close" || true
sleep 4
shot 05_home_free; dump 05

# --- Banner above the bottom bar ---
wait_log "AdsInit: banner loaded" 90 "banner" || wait_log "AdsInit: banner loaded" 90 "banner-retry" || true
sleep 3
shot 06_home_banner_above_nav; dump 06

# --- Learn: rewarded entry before exhaustion, native, locked ---
tap_text "Learn" || true; sleep 4
# First-entry explanation dialog sits over the programme list.
tap_text "Got it" || true; sleep 2
shot 07_learn_rewarded_entry; dump 07
wait_log "AdsInit: native loaded" 90 "native" || true
adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*30/100)) 400; sleep 2
shot 08_learn_native_locked; dump 08
adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*80/100)) 400; sleep 2
# Real entry button text (lessonUnlockAd); the sheet button repeats it.
tap_text "Watch ad, open lesson" || true
sleep 3
shot 09_rewarded_sheet; dump 09
tap_text "Watch ad, open lesson" || true
sleep 15
if ! adb logcat -d 2>/dev/null | grep -q "AdsInit: rewarded loaded"; then
  # No-fill is explicit in the sheet with a Retry button: use it once.
  tap_text "Retry" || true
  sleep 5
fi
wait_log "AdsInit: rewarded loaded" 90 "rewarded-loaded" || true
sleep 4
shot 10_rewarded_ad; dump 10
sleep 20
shot 11_rewarded_ad_late
close_ad || true
sleep 3
shot 12_after_rewarded; dump 12
wait_log "AdsInit: rewarded earned" 10 "rewarded-earned" || true

# --- Free lesson finished -> interstitial at the natural break ---
tap_text "Learn" || true; sleep 3
for i in 1 2 3; do adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*80/100)) 400; sleep 2; done
shot 13_learn_top; dump 13
# Open the first free lesson by tapping its row area below the header cards.
adb shell input swipe $((W/2)) $((H*80/100)) $((W/2)) $((H*45/100)) 400; sleep 2
shot 14_learn_stage1; dump 14
tap_text "The alarm that fires without a fire" || true
sleep 4
shot 15_lesson_free; dump 15
for i in 1 2 3 4 5 6 7 8; do adb shell input swipe $((W/2)) $((H*80/100)) $((W/2)) $((H*25/100)) 400; sleep 2; done
shot 15b_lesson_end; dump 15b
tap_text "Mark as read" || tap_text "Done" || true
sleep 3
wait_log "AdsInit: interstitial showing" 60 "interstitial" || true
shot 16_interstitial; dump 16
close_ad || true
sleep 3
shot 17_after_interstitial; dump 17

# --- Settings + Arabic UI (Latin digits) ---
tap_text "Settings" || true; sleep 3
shot 18_settings; dump 18
# Restore Purchases is the first card in Settings: visible and tappable.
grep -q "Restore Purchases" "$OUT/ui-18.xml" && echo "RESTOREPROOF settings-button OK" || echo "RESTOREPROOF settings-button MISSING"
tap_text "Restore Purchases" || true
wait_restore_result 18b_settings_restore_result && echo "RESTOREPROOF settings-tap-responded OK" || echo "RESTOREPROOF settings-tap-responded MISSING"
sleep 6
tap_text "العربية" || true; sleep 4
tap_text "الآن" || true; sleep 3
shot 19_home_arabic; dump 19
tap_text "تعلّم" || true; sleep 3
shot 20_learn_arabic; dump 20
tap_text "الإعدادات" || true; sleep 2
tap_text "العربية" || true; sleep 2
tap_text "English" || true; sleep 4
tap_text "Now" || true; sleep 3
shot 21_home_english_again; dump 21

# --- App-open on return from background (30s fullscreen cooldown first) ---
echo "waiting out the 30s app-open cooldown"
sleep 35
# App-open only after a real absence (>=30s), never a quick return.
adb shell input keyevent KEYCODE_HOME; sleep 35
adb shell am start -W -n "$PKG/.MainActivity" || true
wait_log "AdsInit: appOpen showing" 60 "appOpen" || true
sleep 3
shot 22_app_open; dump 22
close_ad || true
sleep 3
shot 23_home_final; dump 23

# --- Large text, panic sequence, grounding by tap, contact (EN + AR) ---
# Runs after the app-open proof: calming screens suppress fullscreen ads
# for 5 minutes by design, and this walk proves no ad interrupts them.
adb shell settings put system font_scale 1.3 || true
sleep 3
shot 24_home_en_largefont; dump 24
adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*30/100)) 400; sleep 2
shot 24b_home_en_largefont_scroll; dump 24b
adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*80/100)) 400; sleep 2
adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*80/100)) 400; sleep 2

INTER_BEFORE=$(adb logcat -d 2>/dev/null | grep -c "AdsInit: interstitial showing" || true)
APPOPEN_BEFORE=$(adb logcat -d 2>/dev/null | grep -c "AdsInit: appOpen showing" || true)
echo "fullscreen counts before panic walk: interstitial=$INTER_BEFORE appOpen=$APPOPEN_BEFORE"

tap_text "Panic now" || true; sleep 3
shot 25_panic_breathe_en; dump 25
tap_text "Skip breathing" || true; sleep 3
shot 26_ground_see_en; dump 26
tap_text "The floor" || true; tap_text "My hands" || true; sleep 2
shot 26b_ground_see_chosen_en; dump 26b
tap_text "Next" || true; sleep 2
shot 27_ground_hear_en; dump 27
tap_text "Birds" || true; tap_text "Footsteps" || true
tap_text "Next" || true; sleep 2
shot 28_ground_touch_en; dump 28
tap_text "My clothes" || true
tap_text "Next" || true; sleep 2
shot 29_ground_smell_en; dump 29
tap_text "Food" || true
tap_text "Next" || true; sleep 2
shot 30_ground_taste_en; dump 30
tap_text "Something I ate" || true
tap_text "Done" || true; sleep 3
shot 31_ground_finished_en; dump 31
tap_text "Done" || true; sleep 3
shot 32_panic_done_en; dump 32
tap_text "Done" || true; sleep 3
shot 33_home_after_panic_en; dump 33

# Quick return right after the panic flow: no app-open may appear.
adb shell input keyevent KEYCODE_HOME; sleep 5
adb shell am start -W -n "$PKG/.MainActivity" || true
sleep 6
shot 34_quick_return_no_appopen; dump 34
INTER_AFTER=$(adb logcat -d 2>/dev/null | grep -c "AdsInit: interstitial showing" || true)
APPOPEN_AFTER=$(adb logcat -d 2>/dev/null | grep -c "AdsInit: appOpen showing" || true)
echo "fullscreen counts after panic walk: interstitial=$INTER_AFTER appOpen=$APPOPEN_AFTER"
if [ "$INTER_AFTER" = "$INTER_BEFORE" ] && [ "$APPOPEN_AFTER" = "$APPOPEN_BEFORE" ]; then
  echo "ADPROOF panic-path-no-fullscreen OK"
else
  echo "ADPROOF panic-path-no-fullscreen FAILED"
fi

# Settings contact EN (email first, WhatsApp secondary)
tap_text "Settings" || true; sleep 3
for i in 1 2; do adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*30/100)) 400; sleep 2; done
shot 35_settings_contact_en; dump 35
for i in 1 2 3; do adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*80/100)) 400; sleep 2; done
tap_text "Language" || true; sleep 2
tap_text "العربية" || true; sleep 4
tap_text "الآن" || true; sleep 3
shot 36_home_ar_largefont; dump 36
adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*30/100)) 400; sleep 2
shot 36b_home_ar_largefont_scroll; dump 36b
adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*80/100)) 400; sleep 2
adb shell input swipe $((W/2)) $((H*30/100)) $((W/2)) $((H*80/100)) 400; sleep 2
tap_text "هلع الآن" || true; sleep 3
shot 37_panic_breathe_ar; dump 37
tap_text "تخطي التنفس" || true; sleep 3
shot 38_ground_see_ar; dump 38
tap_text "الأرضية" || true; tap_text "يداي" || true; sleep 2
shot 38b_ground_see_chosen_ar; dump 38b
tap_text "التالي" || true; sleep 2
shot 39_ground_hear_ar; dump 39
tap_text "صوت طيور" || true
tap_text "التالي" || true; sleep 2
shot 40_ground_touch_ar; dump 40
tap_text "ملابسي" || true
tap_text "التالي" || true; sleep 2
shot 41_ground_smell_ar; dump 41
tap_text "طعام" || true
tap_text "التالي" || true; sleep 2
shot 42_ground_taste_ar; dump 42
tap_text "شيء أكلته" || true
tap_text "تم" || true; sleep 3
shot 43_ground_finished_ar; dump 43
adb shell input keyevent KEYCODE_BACK; sleep 3
shot 44_home_after_panic_ar; dump 44
tap_text "الإعدادات" || true; sleep 3
for i in 1 2; do adb shell input swipe $((W/2)) $((H*75/100)) $((W/2)) $((H*30/100)) 400; sleep 2; done
shot 45_settings_contact_ar; dump 45
adb shell settings put system font_scale 1.0 || true

# --- Double-press back to exit on home + repeated launches ---
# Back from Settings tab returns home first.
adb shell input keyevent KEYCODE_BACK; sleep 3
shot 46_back_to_home; dump 46
# First back on home: notice shown (screenshot 47, Arabic UI here),
# app stays in the foreground.
adb shell input keyevent KEYCODE_BACK; sleep 1
shot 47_back_first_notice; dump 47
if focus_is_app; then echo "BACKPROOF first-press-stays OK"; BACK_STAYS=1; else echo "BACKPROOF first-press-stays MISSING"; BACK_STAYS=0; fi
sleep 3
# Two quick backs inside the 2s window: second one exits to launcher.
adb shell input keyevent KEYCODE_BACK; sleep 1
adb shell input keyevent KEYCODE_BACK; sleep 3
shot 48_back_second_exited; dump 48
if focus_is_app; then echo "BACKPROOF double-press-exit MISSING"; BACK_EXIT=0; else echo "BACKPROOF double-press-exit OK"; BACK_EXIT=1; fi
# Repeated launches: no crash, app comes back every time.
for i in 1 2 3; do
  adb shell am force-stop "$PKG" || true; sleep 2
  adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
  sleep 8
  PIDI=$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r' || true)
  echo "LAUNCHPROOF launch $i pid: ${PIDI:-DEAD}"
  shot "49_relaunch_$i"; dump "49_$i"
done

PID=$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r' || true)
echo "PID after walk: ${PID:-DEAD}"
adb logcat -d > "$OUT/logcat.txt" 2>&1 || true
echo "== fatal / ads lines =="
grep -nE 'FATAL EXCEPTION|Process: com.roidnet.anxietytoolkit' "$OUT/logcat.txt" | head -20 || true
grep -iE 'AdsInit' "$OUT/logcat.txt" | tail -60 || true
ls -la "$OUT"
fail=0
grep -q "Start" "$OUT/ui-01.xml" || { echo "MISSING onboarding"; fail=1; }
grep -q "Before you start" "$OUT/ui-02.xml" || { echo "MISSING disclaimer"; fail=1; }
grep -q "Unlock the whole program" "$OUT/ui-03.xml" || { echo "MISSING paywall"; fail=1; }
grep -qiE "smaller price|Unlock for less" "$OUT/ui-04.xml" || { echo "MISSING discount offer"; fail=1; }
grep -q "Watch a short ad" "$OUT/ui-07.xml" || { echo "MISSING rewarded entry"; fail=1; }
grep -q "Settings" "$OUT/ui-18.xml" || { echo "MISSING settings"; fail=1; }
grep -qE "الآن|تعلّم" "$OUT/ui-19.xml" || { echo "MISSING arabic home"; fail=1; }
grep -q "Panic now" "$OUT/ui-24.xml" || grep -q "Panic now" "$OUT/ui-33.xml" || { echo "MISSING panic button home"; fail=1; }
grep -q "Breathe with the circle" "$OUT/ui-25.xml" || { echo "MISSING panic breathing"; fail=1; }
grep -q "Choose 5 things you can see" "$OUT/ui-26.xml" || { echo "MISSING grounding see"; fail=1; }
grep -q "Choose 4 things you can hear" "$OUT/ui-27.xml" || { echo "MISSING grounding hear"; fail=1; }
grep -q "Choose 3 things you can touch" "$OUT/ui-28.xml" || { echo "MISSING grounding touch"; fail=1; }
grep -q "Choose 2 things you can smell" "$OUT/ui-29.xml" || { echo "MISSING grounding smell"; fail=1; }
grep -q "Choose 1 thing you can taste" "$OUT/ui-30.xml" || { echo "MISSING grounding taste"; fail=1; }
grep -q "اختر 5 أشياء تراها" "$OUT/ui-38.xml" || { echo "MISSING grounding see ar"; fail=1; }
grep -q "اختر 4 أشياء تسمعها" "$OUT/ui-39.xml" || { echo "MISSING grounding hear ar"; fail=1; }
grep -q "Email support" "$OUT/ui-35.xml" || { echo "MISSING english email contact"; fail=1; }
grep -q "تواصل معنا على واتساب" "$OUT/ui-45.xml" || { echo "MISSING arabic whatsapp contact"; fail=1; }
grep -q "Restore Purchases" "$OUT/ui-03b.xml" || { echo "MISSING restore button paywall"; fail=1; }
grep -q "Restore Purchases" "$OUT/ui-04b.xml" || { echo "MISSING restore button discount"; fail=1; }
grep -q "Restore Purchases" "$OUT/ui-18.xml" || { echo "MISSING restore button settings"; fail=1; }
grep -qE "No previous purchase|Your purchase is back|Restore did not finish" "$OUT/ui-03c.xml" || { echo "MISSING restore result paywall"; fail=1; }
grep -qE "No previous purchase|Your purchase is back|Restore did not finish" "$OUT/ui-18b.xml" || { echo "MISSING restore result settings"; fail=1; }
[ "${BACK_STAYS:-0}" = "1" ] && [ "${BACK_EXIT:-0}" = "1" ] || { echo "MISSING double-back proof"; fail=1; }
for pat in "banner loaded" "native loaded" "rewarded loaded" "interstitial showing" "appOpen showing"; do
  grep -q "AdsInit: $pat" "$OUT/logcat.txt" || { echo "ADPROOF MISSING $pat"; fail=1; }
done
if [ "$fail" != "0" ]; then echo "RESULT INCOMPLETE"; exit 4; fi
if [ -z "$PID" ]; then echo "RESULT CRASH process-dead"; exit 2; fi
if grep -q 'FATAL EXCEPTION' "$OUT/logcat.txt"; then echo "RESULT CRASH fatal-exception"; exit 3; fi
echo "RESULT ALIVE pid=$PID"
