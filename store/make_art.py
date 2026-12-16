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
import math
import os
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import artkit as K  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Counts come from store/counts.json, written by test/counts_test.dart from the
# app's own data, so a number in a frame cannot drift from the app.
COUNTS = json.load(open(f"{ROOT}/store/counts.json", encoding="utf-8"))


def fill(text):
    """Formats {n}-style placeholders in a frame line from COUNTS."""
    return text.format(**COUNTS) if isinstance(text, str) else text


# ---------------------------------------------------------------- brand
# The app's own palette (lib/core/theme/app_theme.dart): warm paper, plum ink,
# apricot light. The store frames use the same colours as the screens inside
# them, so a frame can never look like a different app.
STORE = ((0x2A, 0x18, 0x22), (0x4A, 0x25, 0x38), (0xDE, 0x8B, 0x57),
         (0xF7, 0xEE, 0xE1))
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

FRAMES = {'en': [('RIGHT NOW',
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
         'No paywall in front of help')],
 'ar': [('الآن',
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
         'لا دفع أمام المساعدة')]}

SUBS = {
    "en": ("Anxiety Toolkit", "CBT skills for panic and worry",
           f"{COUNTS['n']} lessons · breathing · tools"),
    "ar": ("عدة القلق", "مهارات معرفية سلوكية للهلع والقلق",
           f"{COUNTS['n']} درسًا · تنفس · أدوات"),
}


def icon_glyph(d, size, accent):
    """A bell, drawn as one flat mass: loop, cut-paper seam, clapper on the rim.

    Every edge is a filled shape, never a stroke: the mark this replaced was
    three arcs, and at 48 px the gaps between them closed up and it read as a
    WiFi fan. The loop and the seam are holes punched in the mask, so the
    tile's own gradient shows through them instead of a flat patch.
    """
    S = 4                                   # supersample, then downsample
    n = size * S
    G = n * 0.93                            # glyph height as a share of the tile
    body_v, w0, w1, ry = 0.64, 0.076, 0.300, 0.060
    lip_h, seam, band = 0.036, 0.098, 0.017
    cr = 0.052                              # clapper radius
    lip_bot = body_v + lip_h * 0.55
    cly = lip_bot + cr - 0.006              # clapper rests on the rim, no droplet
    top, bot = -0.175, cly + cr             # loop top to clapper bottom

    def w(t):
        return w0 + (w1 - w0) * (math.sin(t * math.pi / 2) ** 0.85)

    mask = Image.new("L", (n, n), 0)
    m = ImageDraw.Draw(mask)
    cx = cy = n * 0.5
    vc = (top + bot) / 2

    def X(u):
        return cx + G * u

    def Y(v):
        return cy + G * (v - vc)

    pts = []
    for i in range(201):                    # left side, bottom to top
        t = 1 - i / 200
        pts.append((X(-w(t)), Y(body_v * t)))
    for i in range(1, 80):                  # dome
        a = math.pi + math.pi * i / 80
        pts.append((X(w0 * math.cos(a)), Y(ry * math.sin(a))))
    for i in range(201):                    # right side, top to bottom
        t = i / 200
        pts.append((X(w(t)), Y(body_v * t)))
    m.polygon(pts, fill=255)
    ro, ri, rcy = 0.062, 0.030, -0.075      # loop: crown wide enough to read at 48
    m.ellipse([X(-ro), Y(rcy - ro), X(ro), Y(rcy + ro)], fill=255)
    m.ellipse([X(-ri), Y(rcy - ri), X(ri), Y(rcy + ri)], fill=0)
    m.rounded_rectangle(
        [X(-0.336), Y(body_v - lip_h * 0.45), X(0.336), Y(lip_bot)],
        radius=G * 0.013, fill=255)
    m.ellipse([X(-cr), Y(cly - cr), X(cr), Y(cly + cr)], fill=255)
    m.rectangle([0, Y(seam - band / 2), n, Y(seam + band / 2)], fill=0)

    mask = mask.rotate(-5.0, resample=Image.BICUBIC, center=(cx, cy))
    x0, y0, x1, y1 = mask.getbbox()         # centre the tilted mark on its own box
    mask = mask.transform(
        mask.size, Image.AFFINE,
        (1, 0, -((n - 1 - x1) - x0) / 2, 0, 1, -((n - 1 - y1) - y0) / 2),
        resample=Image.BICUBIC)
    mask = mask.resize((size, size), Image.LANCZOS)
    base = getattr(d, "_image", None) or d.im
    base.paste(Image.new("RGBA", (size, size), tuple(accent) + (255,)),
               (0, 0), mask)


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.convert("RGB").save(path, "PNG", compress_level=3)
    print(f"{os.path.relpath(path, ROOT)}  {img.width}x{img.height}")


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
        for i, shot in enumerate(shots):
            pill, lines, sub = FRAMES[lang][i]
            pill, sub = fill(pill), fill(sub)
            lines = [[(fill(t), a) for t, a in line] for line in lines]
            save(K.compose(shot, 1320, 2868, STORE, pill, lines, sub, lang),
                 f"{ROOT}/fastlane/screenshots/{loc}/designed/{i + 1:02d}.png")
            save(K.compose(shot, 1179, 2556, STORE, pill, lines, sub, lang),
                 f"{ROOT}/fastlane/screenshots/{loc}/designed-1179x2556/{i + 1:02d}.png")
            save(K.compose(shot, 2064, 2752, STORE, pill, lines, sub, lang,
                           bleed=0.72),
                 f"{ROOT}/fastlane/screenshots/{loc}/ipad13/{i + 1:02d}.png")
            if i < 8:
                save(K.compose(shot, 1080, 1920, STORE, pill, lines, sub, lang,
                               bleed=0.78),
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
        save(K.icon_img(1024, STORE, icon_glyph),
             f"{ROOT}/fastlane/metadata/android/{play}/images/icon.png")


if __name__ == "__main__":
    main()
