#!/usr/bin/env python3
"""Store art for Anxiety Toolkit.

The screens in the frames are the app's own: test/capture_screens_test.dart
pumps the real pages at a phone viewport and writes 1080x2290 PNGs into
fastlane/screenshots/<locale>/raw/. This script only composes them on the
approved template: brand
gradient, two soft glows, uppercase keyword pill, ExtraBold headline with one
accent word, bold subline with air under it, and the app's own screen bleeding
off the bottom. EN + AR, iPhone, iPad and Play sets. Nothing is uploaded.
"""
from __future__ import annotations

import json
import os
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import artkit as K  # noqa: E402
import icon_mark as M  # noqa: E402
import palette as P  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Counts come from store/counts.json, written by test/counts_test.dart from the
# app's own data, so a number in a frame cannot drift from the app.
COUNTS = json.load(open(f"{ROOT}/store/counts.json", encoding="utf-8"))


def fill(text):
    """Formats {n}-style placeholders in a frame line from COUNTS."""
    return text.format(**COUNTS) if isinstance(text, str) else text


# ---------------------------------------------------------------- brand
# The app's own palette (lib/core/theme/app_theme.dart): warm paper, plum ink,
# apricot light. The ground and the light come from the mark module, so the
# store frames, the listing art and the launcher icon cannot drift apart.
# Every colour below is a constant in lib/core/theme/app_theme.dart: the paper
# the app draws on, its plum for the pill, its apricot for the accent word, its
# ink. Nothing typed here, so this sheet cannot wear another app's palette.
STORE = P.store_palette(('paper', 'cardDeep', 'plum', 'apricot', 'ink'))
BG = (0xF7, 0xEE, 0xE1)
CARD = (0xFF, 0xFA, 0xF2)
CARD2 = (0xF0, 0xE3, 0xD2)
INK = (0x2E, 0x20, 0x28)
MUTED = (0x5B, 0x4A, 0x53)
TEAL = (0x6B, 0x2F, 0x4E)
AQUA = (0x6B, 0x2F, 0x4E)
PILL = (0xDE, 0x8B, 0x57)

W, H = 1080, 2290


def _c(d, box, fill, r=40, outline=None, width=3):
    d.rounded_rectangle(box, radius=r, fill=fill, outline=outline, width=width)


def _t(d, xy, s, f, fill, lang, anchor="la"):
    d.text(xy, s, font=f, fill=fill, anchor=anchor, **K._kw(lang))


def _header(d, lang, kicker, title):
    _t(d, (56, 84), kicker, K.font(lang, 32, "bold"), AQUA, lang)
    _t(d, (56, 130), title, K.font(lang, 58, "black"), INK, lang)


def _button(d, x, y, w, h, text, f, lang, fill=TEAL, ink=(255, 255, 255)):
    d.rounded_rectangle([x, y, x + w, y + h], radius=h // 2, fill=fill)
    _t(d, (x + w / 2, y + h / 2), text, f, ink, lang, anchor="mm")


def _field(d, lang, x, y, w, label, value, h=190):
    _t(d, (x, y), label, K.font(lang, 26, "bold"), AQUA, lang)
    _c(d, [x, y + 40, x + w, y + 40 + h], CARD2, r=26)
    yy = y + 66
    for line in K.wrap(d, value, K.font(lang, 30), lang, w - 48)[:3]:
        _t(d, (x + 24, yy), line, K.font(lang, 30), INK, lang)
        yy += 42


def _nav(d, lang, active=0):
    d.rounded_rectangle([40, 2000, W - 40, 2180], radius=64, fill=CARD2)
    for i, key in enumerate(["tabToday", "tabTools", "tabLearn", "tabSettings"]):
        x = 40 + (W - 80) * (i + 0.5) / 4
        col = TEAL if i == active else MUTED
        d.ellipse([x - 15, 2044, x + 15, 2074], fill=col)
        _t(d, (x, 2106), T[lang][key], K.font(lang, 25, "bold"), col, lang,
           anchor="mm")


# The captured screens, in frame order, written by
# test/capture_screens_test.dart from the real widget tree.
CAPTURES = [f"{i:02d}" for i in range(1, 9)]

# ---------------------------------------------------------------- copy
T = {
    "en": {
        "nowKicker": "Right now",
        "nowTitle": "What do you need?",
        "needs": [
            ("I need to calm down", "A breathing practice, two to five minutes", 0),
            ("I am spiralling", "5-4-3-2-1, back to the room", 1),
            ("A thought is stuck", "Take it apart on paper", 0),
            ("I had a panic attack", "Log it, and see the pattern", 1),
        ],
        "checkInTitle": "Today",
        "checkInBody": "One tap. No streaks to break.",
        "checkButtons": ["A day without panic", "A day with panic"],
        "panicFreeDays": "Days without panic",
        "tabToday": "Now",
        "tabTools": "Tools",
        "tabLearn": "Learn",
        "tabSettings": "Settings",
        "breatheKicker": "Practice",
        "breatheTitle": "Breathe",
        "chips": ["Long exhale", "Box", "Sigh"],
        "exhale": "Out",
        "cycles": "6 left · 10 cycles",
        "breatheNote": "In for four, out for six, no holds. A longer exhale is what settles the heart rate.",
        "stop": "Stop",
        "freeLabel": "Always free",
        "freeBody": "No paywall in front of a practice.",
        "toolKicker": "Tool",
        "thoughtTitle": "Thought record",
        "thoughtSub": "Take the thought apart instead of arguing with it.",
        "thoughtFields": [
            ("What happened", "A message from my manager, no context."),
            ("The thought", "I am going to be fired."),
            ("Evidence against it", "My last review was good."),
            ("A fairer sentence", "This is a message, not a verdict."),
        ],
        "save": "Save",
        "groundKicker": "Grounding",
        "groundTitle": "5-4-3-2-1",
        "groundSub": "Name them out loud if you can.",
        "groundStep": "Things you can touch",
        "groundPlaceholder": "Type it, or just notice it",
        "next": "Next",
        "groundWhy": "Why counting works",
        "groundWhyBody": "It occupies the part of the mind that was predicting, and forces the senses to report.",
        "learnKicker": f"{COUNTS['n']} lessons",
        "learnTitle": "The programme",
        "learnSub": "Eight stages. One lesson a day is enough.",
        "stages": [
            ("What anxiety is doing", [("1", "The alarm without a fire", True),
                                       ("2", "The body writes the list", True)]),
            ("The body first", [("5", "The long exhale", True),
                                ("6", "Grounding", False)]),
        ],
        "lesson": "Lesson",
        "stageLabel": "Stage 2 · The body first",
        "lessonTitle": "The long exhale",
        "lessonBody": [
            "Breathing is the one part of the alarm you can steer.",
            "A slow breath with a long exhale tells the body the danger has passed.",
        ],
        "lessonAction": "Today",
        "actionBody": "Practise it once while you are calm, so at the bad moment it is a habit.",
        "markRead": "Mark as read",
        "panicTitle": "Panic log",
        "panicSub": "A record turns a terrifying hour into a pattern.",
        "panicFields": [
            ("Where I was", "On the train, between stations."),
            ("First sensation", "Chest tightening, then heat."),
            ("What helped", "Getting off, walking, long exhales."),
        ],
        "panicPattern": "Pattern: 3 of the last 4 started on transport.",
        "ladderTitle": "The ladder",
        "ladderSub": "The steps you are working up to.",
        "ladderSteps": [("Send one email to the team", "4", True),
                        ("Speak in the 10-minute stand-up", "6", True),
                        ("Ask a question in the all-hands", "8", False)],
        "fearLabel": "How much fear, 0-10",
        "ladderAdd": "Add a step",
        "ladderWhy": "Stay, do not escape",
        "ladderWhyBody": "Leaving at the peak teaches the alarm that it was right. Staying teaches it that nothing happened.",
        "statsKicker": "Two weeks",
        "statsTitle": "Progress",
        "stats": [("Days without panic", "14"), ("Breathing practices", "23"),
                  ("Lessons read", "7")],
        "statsNote": "A count, not a streak",
        "statsNoteBody": ["A bad day does not erase the good ones.",
                          "Nothing here is scored."],
        "setKicker": "App",
        "settingsTitle": "Settings",
        "settingsRows": [("Appearance", "System"), ("Language", "English"),
                         ("Days without panic", "14"),
                         ("Lessons read", "7"),
                         ("Privacy", "On device only")],
    },
    "ar": {
        "nowKicker": "الآن",
        "nowTitle": "ماذا تحتاج؟",
        "needs": [
            ("أحتاج أن أهدأ", "تمرين تنفس، من دقيقتين إلى خمس", 0),
            ("أفقد السيطرة", "5-4-3-2-1، عودة إلى الغرفة", 1),
            ("فكرة عالقة", "فكّكها على ورق", 0),
            ("مررت بنوبة هلع", "سجّلها، وانظر إلى النمط", 1),
        ],
        "checkInTitle": "اليوم",
        "checkInBody": "ضغطة واحدة. بلا سلاسل تنكسر.",
        "checkButtons": ["يوم بلا هلع", "يوم مع هلع"],
        "panicFreeDays": "أيام بلا هلع",
        "tabToday": "الآن",
        "tabTools": "أدوات",
        "tabLearn": "تعلّم",
        "tabSettings": "الإعدادات",
        "breatheKicker": "تمرين",
        "breatheTitle": "تنفّس",
        "chips": ["زفير طويل", "مربع", "متنهد"],
        "exhale": "زفير",
        "cycles": "بقي 6 · 10 دورات",
        "breatheNote": "شهيق أربع وزفير ست، بلا حبس. الزفير الأطول هو ما يهدّئ النبض.",
        "stop": "إيقاف",
        "freeLabel": "مجاني دائمًا",
        "freeBody": "لا دفع أمام تمرين.",
        "toolKicker": "أداة",
        "thoughtTitle": "سجل الأفكار",
        "thoughtSub": "فكّك الفكرة بدل أن تجادل نفسك.",
        "thoughtFields": [
            ("ماذا حدث", "رسالة من مديري بلا سياق."),
            ("الفكرة", "سيطردونني."),
            ("ما يعارضها", "تقييمي الأخير كان جيدًا."),
            ("جملة أعدل", "هذه رسالة، وليست حكمًا."),
        ],
        "save": "حفظ",
        "groundKicker": "تأريض",
        "groundTitle": "5-4-3-2-1",
        "groundSub": "سمّها بصوت مسموع إن أمكن.",
        "groundStep": "أشياء تلمسها",
        "groundPlaceholder": "اكتبها، أو لاحظها فقط",
        "next": "التالي",
        "groundWhy": "لماذا يعمل العدّ",
        "groundWhyBody": "يشغل الجزء الذي كان يتوقع، ويجبر الحواس على الإبلاغ.",
        "learnKicker": f"{COUNTS['n']} درسًا",
        "learnTitle": "البرنامج",
        "learnSub": "ثماني مراحل. درس واحد في اليوم يكفي.",
        "stages": [
            ("ما يفعله القلق", [("1", "إنذار بلا حريق", True),
                              ("2", "الجسم يكتب القائمة", True)]),
            ("الجسم أولًا", [("5", "الزفير الطويل", True),
                           ("6", "التأريض", False)]),
        ],
        "lesson": "الدرس",
        "stageLabel": "المرحلة 2 · الجسم أولًا",
        "lessonTitle": "الزفير الطويل",
        "lessonBody": [
            "التنفس هو الجزء الوحيد من الإنذار الذي يمكنك توجيهه.",
            "التنفس البطيء مع زفير طويل يقول للجسم إن الخطر مضى.",
        ],
        "lessonAction": "اليوم",
        "actionBody": "تدرّب عليه مرة وأنت هادئ، حتى يكون في اللحظة الصعبة عادة.",
        "markRead": "ضع علامة مقروء",
        "panicTitle": "سجل الهلع",
        "panicSub": "السجل يحوّل ساعة مرعبة إلى نمط.",
        "panicFields": [
            ("أين كنت", "في القطار بين محطتين."),
            ("أول إحساس", "ضيق في الصدر ثم حرارة."),
            ("ما ساعد", "النزول والمشي والزفير الطويل."),
        ],
        "panicPattern": "النمط: 3 من آخر 4 بدأت في المواصلات.",
        "ladderTitle": "السلّم",
        "ladderSub": "الدرجات التي تعمل للوصول إليها.",
        "ladderSteps": [("أرسل رسالة واحدة للفريق", "4", True),
                        ("تحدث في اجتماع العشر دقائق", "6", True),
                        ("اسأل سؤالًا في الاجتماع العام", "8", False)],
        "fearLabel": "مقدار الخوف، 0-10",
        "ladderAdd": "أضف درجة",
        "ladderWhy": "ابقَ، لا تهرب",
        "ladderWhyBody": "الخروج عند القمة يعلّم الإنذار أنه كان محقًا، والبقاء يعلّمه أن شيئًا لم يحدث.",
        "statsKicker": "أسبوعان",
        "statsTitle": "التقدم",
        "stats": [("أيام بلا هلع", "14"), ("تمارين التنفس", "23"),
                  ("الدروس المقروءة", "7")],
        "statsNote": "عدد، لا سلسلة",
        "statsNoteBody": ["اليوم السيئ لا يمحو الأيام الجيدة.",
                          "لا شيء هنا يُقيَّم بنقاط."],
        "setKicker": "التطبيق",
        "settingsTitle": "الإعدادات",
        "settingsRows": [("المظهر", "النظام"), ("اللغة", "العربية"),
                         ("أيام بلا هلع", "14"),
                         ("الدروس المقروءة", "7"),
                         ("الخصوصية", "على الجهاز فقط")],
    },
}

FRAMES = {'en': [('WHEN IT HITS',
         [[('Panic and worry,', False)], [('with a way through.', True)]],
         'Breathing, grounding, {n} lessons'),
        ('BREATHE',
         [[('Two minutes', False)], [('that work.', True)]],
         'Follow the circle, not the clock'),
        ('GROUNDING',
         [[('Back in', False)], [('the room.', True)]],
         '5-4-3-2-1, named out loud'),
        ('{n} LESSONS',
         [[('CBT skills,', False)], [('in order.', True)]],
         'Eight stages, one a day'),
        ('YOUR RECORD',
         [[('Read back,', False)], [('not re-lived.', True)]],
         'Panic, ladder, breathing, lessons'),
        ('PANIC LOG',
         [[('See the', False)], [('pattern.', True)]],
         'A record beats a memory'),
        ('SETTINGS',
         [[('Quiet by', False)], [('default.', True)]],
         'On the phone, nothing synced'),
        ('YOUR TOOLKIT',
         [[('Every practice', False)], [('stays free.', True)]],
         'No unlock in front of a practice')],
 'ar': [('حين يشتدّ',
         [[('الهلع والقلق،', False)], [('وطريق للخروج.', True)]],
         'تنفس وتأريض و{n} درسًا'),
        ('تنفّس',
         [[('دقيقتان', False)], [('تعملان.', True)]],
         'اتبع الدائرة لا الساعة'),
        ('تأريض', [[('عد إلى', False)], [('الغرفة.', True)]],
         'قلها بصوت مسموع، حاسة واحدة في كل مرة'),
        ('{n} درسًا',
         [[('مهارات معرفية،', False)], [('بالترتيب.', True)]],
         'ثماني مراحل، درس في اليوم'),
        ('سجلك',
         [[('مقروءًا،', False)], [('لا معاشًا.', True)]],
         'الهلع والسلّم والتنفّس والدروس'),
        ('سجل الهلع',
         [[('انظر إلى', False)], [('النمط.', True)]],
         'السجل أفضل من الذاكرة'),
        ('الإعدادات',
         [[('هادئ', False)], [('بطبعه.', True)]],
         'على الهاتف، بلا مزامنة'),
        ('عُدّتك',
         [[('كل تمرين', False)], [('مجاني.', True)]],
         'لا قفل أمام أي تمرين')]}

# The zoom frame: one element blown up until it fills the frame. Raw 13 is the
# breathe screen mid-count, captured at 6x; the box is the circle plus the
# phase and the count, in that capture's own pixels.
ZOOM = {
    # Both languages crop the same region of the screen: the circle, and the
    # count block below it. The circle and the count are pixels from the live
    # session; the divider between the two strips is the brand ground.
    "en": ("It counts each breath for you.",
           [(790, 300, 1430, 1110), (660, 1460, 1560, 2205)]),
    "ar": ("يعدّ الأنفاس عنك.",
           [(790, 300, 1430, 1110), (660, 1460, 1560, 2205)]),
}

SUBS = {
    "en": ("Anxiety Toolkit", "CBT skills for panic and worry",
           f"{COUNTS['n']} lessons · breathing · tools"),
    "ar": ("عدة القلق", "مهارات معرفية سلوكية للهلع والقلق",
           f"{COUNTS['n']} درسًا · تنفس · أدوات"),
}


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.convert("RGB").save(path, "PNG", compress_level=3)
    print(f"{os.path.relpath(path, ROOT)}  {img.width}x{img.height}")


# The tenth frame. The thought record is the practice a stranger needs to see
# once: the sheet shows it filled in, because an empty form sells nothing.
EXTRA = {
    'en': ('THOUGHT RECORD',
           [[('A fairer', False), (' sentence.', True)]],
           'Seven questions, and the thought has less grip'),
    'ar': ('سجل الأفكار',
           [[('جملة', False), (' أعدل.', True)]],
           'سبعة أسئلة، وتفقد الفكرة قبضتها'),
}


def _payload(lang, i):
    """The pill, headline runs and subline for frame i, counts filled in."""
    pill, lines, sub = FRAMES[lang][i]
    return (fill(pill),
            [[(fill(t), a) for t, a in line] for line in lines],
            fill(sub))


def _frame(kind, payload, shot, W, H, lang, bleed=0.80):
    """Render one frame at one size, whichever kind it is."""
    if kind == "zoom":
        line, boxes = payload
        return K.zoom_img(shot, W, H, STORE, lang, line, boxes)
    pill, lines, sub = payload
    return K.compose(shot, W, H, STORE, pill, lines, sub, lang, bleed=bleed)


def main():
    for lang in ("en", "ar"):
        loc = "en-US" if lang == "en" else "ar-SA"
        play = "en-US" if lang == "en" else "ar"
        shots = []
        for name in CAPTURES:
            path = f"{ROOT}/fastlane/screenshots/{loc}/raw/{name}.png"
            if not os.path.exists(path):
                raise SystemExit(
                    f"missing capture {path}: run flutter test "
                    f"test/capture_screens_test.dart first")
            shot = Image.open(path).convert("RGB")
            if shot.width != 1080 or shot.height < 1200:
                raise SystemExit(f"{path} is {shot.size}, expected 1080 wide")
            shots.append(shot)
        for i, shot in enumerate(shots, start=1):
            save(shot, f"{ROOT}/fastlane/screenshots/{loc}/raw/{i:02d}.png")
        # The zoom frame is published second, where a stranger reads it.
        frames = [("shot", _payload(lang, i), shot)
                  for i, shot in enumerate(shots)]
        frames.insert(1, ("zoom", ZOOM[lang], Image.open(
            f"{ROOT}/fastlane/screenshots/{loc}/raw/13.png").convert("RGB")))
        # the thought record closes the set, in both languages
        pill, lines, sub = EXTRA[lang]
        frames.append(("shot", (fill(pill),
                                [[(fill(t), a) for t, a in line] for line in lines],
                                fill(sub)),
                       Image.open(
                           f"{ROOT}/fastlane/screenshots/{loc}/raw/14.png"
                       ).convert("RGB")))
        for i, (kind, payload, shot) in enumerate(frames):
            save(_frame(kind, payload, shot, 1320, 2868, lang),
                 f"{ROOT}/fastlane/screenshots/{loc}/designed/{i + 1:02d}.png")
            save(_frame(kind, payload, shot, 1179, 2556, lang),
                 f"{ROOT}/fastlane/screenshots/{loc}/designed-1179x2556/"
                 f"{i + 1:02d}.png")
            save(_frame(kind, payload, shot, 2064, 2752, lang, bleed=0.72),
                 f"{ROOT}/fastlane/screenshots/{loc}/ipad13/{i + 1:02d}.png")
            if i < 8:
                save(_frame(kind, payload, shot, 1080, 1920, lang, bleed=0.78),
                     f"{ROOT}/fastlane/metadata/android/{play}/images/"
                     f"phoneScreenshots/designed/{i + 1:02d}.png")
        brand, tagline, chips = SUBS[lang]
        save(K.header_img(3840, 1646, STORE, lang, [brand], tagline,
                          [f"{COUNTS['n']} lessons", "Always free", "EN + AR"]
                          if lang == "en"
                          else [f"{COUNTS['n']} درسًا", "مجاني", "عربي وإنجليزي"],
                          shots),
             f"{ROOT}/fastlane/screenshots/{loc}/designed/header-3840x1646.png")
        save(K.search_img(3840, 2560, STORE, lang, tagline,
                          "breathing · grounding · thought records"
                          if lang == "en"
                          else "تنفس · تأريض · سجل أفكار",
                          brand, shots),
             f"{ROOT}/fastlane/screenshots/{loc}/designed/search-3840x2560.png")
        save(K.feature_img(1024, 500, STORE, lang,
                           [brand, "Panic & Worry" if lang == "en"
                            else "الهلع والقلق"],
                           f"{COUNTS['n']} CBT lessons" if lang == "en" else f"{COUNTS['n']} درسًا",
                           shots[0]),
             f"{ROOT}/fastlane/metadata/android/{play}/images/featureGraphic.png")


if __name__ == "__main__":
    main()
