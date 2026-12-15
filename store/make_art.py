#!/usr/bin/env python3
"""Store art for Anxiety Toolkit.

Ten in-app screens at 1080x2290, composed on the approved template: brand
gradient, two soft glows, uppercase keyword pill, ExtraBold headline with one
accent word, bold subline with air under it, and the app's own screen bleeding
off the bottom. EN + AR, iPhone, iPad and Play sets. Nothing is uploaded.
"""
from __future__ import annotations

import os
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import artkit as K  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# ---------------------------------------------------------------- brand
STORE = ((0x0B, 0x2F, 0x31), (0x1D, 0x5C, 0x59), (0x7F, 0xD8, 0xC8),
         (0xF4, 0xFB, 0xF8))
BG = (0xFA, 0xF7, 0xF0)
CARD = (0xFF, 0xFF, 0xFF)
CARD2 = (0xE3, 0xEE, 0xE9)
INK = (0x12, 0x29, 0x2A)
MUTED = (0x5E, 0x77, 0x76)
TEAL = (0x0F, 0x3D, 0x3E)
AQUA = (0x2C, 0x8C, 0x84)
PILL = (0x2C, 0x6E, 0x6B)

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


# ---------------------------------------------------------------- screens
def scr_now(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["nowKicker"], T[lang]["nowTitle"])
    y = 250
    for title, sub, tone in T[lang]["needs"]:
        _c(d, [40, y, W - 40, y + 200], CARD if tone == 0 else CARD2, r=32)
        d.ellipse([88, y + 60, 168, y + 140], fill=TEAL)
        _t(d, (128, y + 100), "•", K.font(lang, 40, "black"), (255, 255, 255),
           lang, anchor="mm")
        _t(d, (200, y + 48), title, K.font(lang, 36, "black"), INK, lang)
        yy = y + 104
        for line in K.wrap(d, sub, K.font(lang, 28), lang, W - 320):
            _t(d, (200, yy), line, K.font(lang, 28), MUTED, lang)
            yy += 40
        y += 220

    _c(d, [40, y + 10, W - 40, y + 470], CARD)
    _t(d, (96, y + 56), T[lang]["checkInTitle"], K.font(lang, 34, "bold"), INK,
       lang)
    _t(d, (96, y + 104), T[lang]["checkInBody"], K.font(lang, 26), MUTED, lang)
    for i, label in enumerate(T[lang]["checkButtons"]):
        x = 96 + i * 420
        d.rounded_rectangle([x, y + 160, x + 390, y + 260], radius=50,
                            fill=TEAL if i == 0 else CARD2)
        _t(d, (x + 195, y + 210), label, K.font(lang, 28, "bold"),
           (255, 255, 255) if i == 0 else MUTED, lang, anchor="mm")
    _t(d, (96, y + 320), T[lang]["panicFreeDays"], K.font(lang, 28), MUTED, lang)
    _t(d, (W - 96, y + 306), "14", K.font(lang, 52, "black"), TEAL, lang,
       anchor="ra")
    _nav(d, lang, 0)
    return img


def scr_breathe(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["breatheKicker"], T[lang]["breatheTitle"])
    for i, chip in enumerate(T[lang]["chips"]):
        x = 56 + i * 250
        d.rounded_rectangle([x, 220, x + 230, 300], radius=40,
                            fill=TEAL if i == 0 else CARD2)
        _t(d, (x + 115, 260), chip, K.font(lang, 26, "bold"),
           (255, 255, 255) if i == 0 else MUTED, lang, anchor="mm")
    cx, cy = W / 2, 900
    d.ellipse([cx - 300, cy - 300, cx + 300, cy + 300], fill=(0xE3, 0xEE, 0xE9))
    d.ellipse([cx - 230, cy - 230, cx + 230, cy + 230], fill=(0xC2, 0xE2, 0xDB))
    d.ellipse([cx - 150, cy - 150, cx + 150, cy + 150], fill=AQUA)
    _t(d, (cx, cy - 30), T[lang]["exhale"], K.font(lang, 44, "black"),
       (255, 255, 255), lang, anchor="mm")
    _t(d, (cx, cy + 40), "6", K.font(lang, 64, "black"), (255, 255, 255), lang,
       anchor="mm")
    _t(d, (cx, cy + 300), T[lang]["cycles"], K.font(lang, 28), MUTED, lang,
       anchor="mm")
    yy = 1290
    for line in K.wrap(d, T[lang]["breatheNote"], K.font(lang, 32), lang,
                       W - 112):
        _t(d, (56, yy), line, K.font(lang, 32), INK, lang)
        yy += 46
    _button(d, 56, 1520, W - 112, 104, T[lang]["stop"], K.font(lang, 36, "black"),
            lang)
    _c(d, [40, 1680, W - 40, 1900], CARD)
    _t(d, (96, 1726), T[lang]["freeLabel"], K.font(lang, 30, "bold"), TEAL, lang)
    _t(d, (96, 1786), T[lang]["freeBody"], K.font(lang, 26), MUTED, lang)
    return img


def scr_thought(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["toolKicker"], T[lang]["thoughtTitle"])
    _t(d, (56, 220), T[lang]["thoughtSub"], K.font(lang, 28), MUTED, lang)
    y = 290
    for label, value in T[lang]["thoughtFields"]:
        _field(d, lang, 56, y, W - 112, label, value, h=150)
        y += 230
    _button(d, 56, 1900, W - 112, 100, T[lang]["save"], K.font(lang, 36, "black"),
            lang)
    return img


def scr_ground(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["groundKicker"], T[lang]["groundTitle"])
    _t(d, (56, 220), T[lang]["groundSub"], K.font(lang, 28), MUTED, lang)
    _t(d, (56, 300), "4", K.font(lang, 120, "black"), AQUA, lang)
    _t(d, (56, 440), T[lang]["groundStep"], K.font(lang, 44, "black"), INK, lang)
    y = 540
    for i in range(4):
        _c(d, [56, y, W - 56, y + 110], CARD, r=26)
        _t(d, (100, y + 40), T[lang]["groundPlaceholder"], K.font(lang, 28),
           MUTED, lang)
        y += 130
    _button(d, 56, 1120, W - 112, 100, T[lang]["next"], K.font(lang, 36, "black"),
            lang)
    _t(d, (W / 2, 1270), "2 / 5", K.font(lang, 28), MUTED, lang, anchor="mm")
    _c(d, [40, 1340, W - 40, 1700], CARD)
    _t(d, (96, 1390), T[lang]["groundWhy"], K.font(lang, 32, "bold"), INK, lang)
    yy = 1446
    for line in K.wrap(d, T[lang]["groundWhyBody"], K.font(lang, 28), lang,
                       W - 192):
        _t(d, (96, yy), line, K.font(lang, 28), MUTED, lang)
        yy += 42
    return img


def scr_learn(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["learnKicker"], T[lang]["learnTitle"])
    _t(d, (56, 220), T[lang]["learnSub"], K.font(lang, 28), MUTED, lang)
    y = 290
    for stage, rows in T[lang]["stages"]:
        _t(d, (56, y), stage, K.font(lang, 34, "black"), INK, lang)
        y += 64
        for idx, name, done in rows:
            _c(d, [40, y, W - 40, y + 128], CARD, r=28)
            d.ellipse([88, y + 34, 148, y + 94],
                      fill=TEAL if done else CARD2)
            _t(d, (118, y + 64), idx, K.font(lang, 30, "black"),
               (255, 255, 255) if done else MUTED, lang, anchor="mm")
            _t(d, (176, y + 36), name, K.font(lang, 32, "bold"), INK, lang)
            _t(d, (176, y + 84), T[lang]["lesson"], K.font(lang, 24), MUTED, lang)
            y += 144
        y += 14
    return img


def scr_lesson(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _t(d, (56, 84), T[lang]["stageLabel"], K.font(lang, 30, "bold"), AQUA, lang)
    _t(d, (56, 130), T[lang]["lessonTitle"], K.font(lang, 60, "black"), INK, lang)
    y = 250
    for para in T[lang]["lessonBody"]:
        for line in K.wrap(d, para, K.font(lang, 32), lang, W - 112):
            _t(d, (56, y), line, K.font(lang, 32), INK, lang)
            y += 46
        y += 24
    _c(d, [40, y + 10, W - 40, y + 400], CARD2)
    _t(d, (96, y + 56), T[lang]["lessonAction"], K.font(lang, 30, "bold"), TEAL,
       lang)
    yy = y + 116
    for line in K.wrap(d, T[lang]["actionBody"], K.font(lang, 34), lang,
                       W - 192):
        _t(d, (96, yy), line, K.font(lang, 34), INK, lang)
        yy += 48
    _button(d, 56, y + 440, W - 112, 100, T[lang]["markRead"],
            K.font(lang, 34, "black"), lang)
    return img


def scr_panic(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["toolKicker"], T[lang]["panicTitle"])
    _t(d, (56, 220), T[lang]["panicSub"], K.font(lang, 28), MUTED, lang)
    y = 300
    for label, value in T[lang]["panicFields"]:
        _field(d, lang, 56, y, W - 112, label, value, h=140)
        y += 220
    _button(d, 56, 1740, W - 112, 100, T[lang]["save"], K.font(lang, 36, "black"),
            lang)
    _c(d, [40, 1880, W - 40, 2000], CARD)
    _t(d, (96, 1920), T[lang]["panicPattern"], K.font(lang, 28), MUTED, lang)
    return img


def scr_ladder(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["toolKicker"], T[lang]["ladderTitle"])
    _t(d, (56, 220), T[lang]["ladderSub"], K.font(lang, 28), MUTED, lang)
    y = 300
    for step, fear, done in T[lang]["ladderSteps"]:
        _c(d, [40, y, W - 40, y + 170], CARD, r=30)
        d.rounded_rectangle([96, y + 40, 176, y + 120], radius=24,
                            fill=TEAL if done else CARD2)
        _t(d, (136, y + 80), fear, K.font(lang, 32, "black"),
           (255, 255, 255) if done else MUTED, lang, anchor="mm")
        _t(d, (204, y + 46), step, K.font(lang, 32, "bold"), INK, lang)
        _t(d, (204, y + 100), T[lang]["fearLabel"], K.font(lang, 24), MUTED, lang)
        y += 190
    _button(d, 56, 1560, W - 112, 100, T[lang]["ladderAdd"],
            K.font(lang, 34, "black"), lang)
    _c(d, [40, 1700, W - 40, 2000], CARD2)
    _t(d, (96, 1750), T[lang]["ladderWhy"], K.font(lang, 30, "bold"), TEAL, lang)
    yy = 1806
    for line in K.wrap(d, T[lang]["ladderWhyBody"], K.font(lang, 28), lang,
                       W - 192):
        _t(d, (96, yy), line, K.font(lang, 28), MUTED, lang)
        yy += 42
    return img


def scr_stats(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["statsKicker"], T[lang]["statsTitle"])
    y = 260
    for label, value in T[lang]["stats"]:
        _c(d, [40, y, W - 40, y + 190], CARD, r=32)
        _t(d, (96, y + 44), label, K.font(lang, 30), MUTED, lang)
        _t(d, (96, y + 96), value, K.font(lang, 64, "black"), TEAL, lang)
        y += 210
    _c(d, [40, y, W - 40, y + 380], CARD2)
    _t(d, (96, y + 50), T[lang]["statsNote"], K.font(lang, 30, "bold"), TEAL,
       lang)
    yy = y + 110
    for line in T[lang]["statsNoteBody"]:
        _t(d, (96, yy), line, K.font(lang, 28), MUTED, lang)
        yy += 56
    return img


def scr_settings(lang):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["setKicker"], T[lang]["settingsTitle"])
    y = 250
    for row, value in T[lang]["settingsRows"]:
        _c(d, [40, y, W - 40, y + 128], CARD, r=28)
        _t(d, (96, y + 46), row, K.font(lang, 32, "bold"), INK, lang)
        _t(d, (W - 96, y + 46), value, K.font(lang, 30), MUTED, lang,
           anchor="ra")
        y += 144
    return img


SCREENS = [scr_now, scr_breathe, scr_thought, scr_ground, scr_learn,
           scr_lesson, scr_panic, scr_ladder, scr_stats, scr_settings]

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
        "learnKicker": "18 lessons",
        "learnTitle": "The programme",
        "learnSub": "Four stages. One lesson a day is enough.",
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
        "learnKicker": "18 درسًا",
        "learnTitle": "البرنامج",
        "learnSub": "أربع مراحل. درس واحد في اليوم يكفي.",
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

FRAMES = {
    "en": [
        ("RIGHT NOW", [[("Something to", False)], [("do with it.", True)]],
         "Four things, one tap each"),
        ("BREATHE", [[("Two minutes", False)], [("that work.", True)]],
         "Follow the circle, not the clock"),
        ("THOUGHT RECORD", [[("Take the", False)], [("sentence apart.", True)]],
         "Evidence for, evidence against"),
        ("GROUNDING", [[("Back in", False)], [("the room.", True)]],
         "5-4-3-2-1, out loud"),
        ("18 LESSONS", [[("CBT skills,", False)], [("in order.", True)]],
         "Four stages, one a day"),
        ("THE BODY FIRST", [[("The long", False)], [("exhale.", True)]],
         "The one part of the alarm you steer"),
        ("PANIC LOG", [[("See the", False)], [("pattern.", True)]],
         "A record beats a memory"),
        ("EXPOSURE", [[("Small steps,", False)], [("repeated.", True)]],
         "Stay until the fear falls"),
        ("PROGRESS", [[("Counted,", False)], [("not scored.", True)]],
         "No streaks to break"),
        ("YOUR TOOLKIT", [[("Every practice", False)], [("stays free.", True)]],
         "No paywall in front of help"),
    ],
    "ar": [
        ("الآن", [[("شيء تفعله", False)], [("به الآن.", True)]],
         "أربعة أشياء، ضغطة واحدة"),
        ("تنفّس", [[("دقيقتان", False)], [("تعملان.", True)]],
         "اتبع الدائرة لا الساعة"),
        ("سجل الأفكار", [[("فكّك", False)], [("الجملة.", True)]],
         "ما يدعمها وما يعارضها"),
        ("تأريض", [[("عد إلى", False)], [("الغرفة.", True)]],
         "5-4-3-2-1 بصوت مسموع"),
        ("18 درسًا", [[("مهارات معرفية،", False)], [("بالترتيب.", True)]],
         "أربع مراحل، درس في اليوم"),
        ("الجسم أولًا", [[("الزفير", False)], [("الطويل.", True)]],
         "الجزء الوحيد الذي توجّهه"),
        ("سجل الهلع", [[("انظر إلى", False)], [("النمط.", True)]],
         "السجل أفضل من الذاكرة"),
        ("التعرّض", [[("خطوات صغيرة،", False)], [("متكررة.", True)]],
         "ابقَ حتى يهبط الخوف"),
        ("التقدم", [[("عدد،", False)], [("لا نقاط.", True)]],
         "بلا سلاسل تنكسر"),
        ("عُدّتك", [[("كل تمرين", False)], [("مجاني.", True)]],
         "لا دفع أمام المساعدة"),
    ],
}

SUBS = {
    "en": ("Anxiety Toolkit", "Something to do with it",
           "18 lessons · breathing · tools"),
    "ar": ("عدة القلق", "شيء تفعله به",
           "18 درسًا · تنفس · أدوات"),
}


def icon_glyph(d, size, accent):
    # a slow breath: three concentric arcs opening upward
    cx, cy = size * 0.5, size * 0.58
    for i, r in enumerate([0.16, 0.26, 0.36]):
        rr = size * r
        d.arc([cx - rr, cy - rr, cx + rr, cy + rr], 200, 340,
              fill=accent if i != 1 else (255, 255, 255), width=int(size * 0.055))


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.convert("RGB").save(path, "PNG", compress_level=3)
    print(f"{os.path.relpath(path, ROOT)}  {img.width}x{img.height}")


def main():
    for lang in ("en", "ar"):
        shots = [fn(lang) for fn in SCREENS]
        loc = "en-US" if lang == "en" else "ar-SA"
        play = "en-US" if lang == "en" else "ar"
        for i, shot in enumerate(shots, start=1):
            save(shot, f"{ROOT}/fastlane/screenshots/{loc}/raw/{i:02d}.png")
        for i, shot in enumerate(shots):
            pill, lines, sub = FRAMES[lang][i]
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
                          ["18 lessons", "Always free", "EN + AR"]
                          if lang == "en"
                          else ["18 درسًا", "مجاني", "عربي وإنجليزي"],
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
                           "18 CBT lessons" if lang == "en" else "18 درسًا",
                           shots[0]),
             f"{ROOT}/fastlane/metadata/android/{play}/images/featureGraphic.png")
        save(K.icon_img(1024, STORE, icon_glyph),
             f"{ROOT}/fastlane/metadata/android/{play}/images/icon.png")


if __name__ == "__main__":
    main()
