# Arabic notes - Anxiety Toolkit

Read this before adding or changing an Arabic string in this app.

## What an audit found (19-20 December 2026)

Strings changed: 11 - 2 wrong word, 7 wrong name, 2 polish. A wrong word says something the English
does not. A wrong name is the same thing under two different words in one app.
Polish is grammar, agreement or case; it is not a defect and is counted apart.

## The words this app turns on

Use these, and only these, for the thing named. A second name for the same
thing teaches the reader the app does not know what it is talking about.

- entry = السجل (plural سجلات) - never مدخل
- tool = الأداة
- lesson = الدرس
- stage = المرحلة
- practice = التمرين
- ladder = السلّم, and one rung of it = الدرجة

## How the audit was done, and what it did not do

Every UI string, screen title, button, label and short body was read against
its English source. For long body text the pass was structural - numbers
present in the English and missing in the Arabic, sentence counts differing by
two or more, English negation with no Arabic negation - which catches dropped
content and inverted negatives but CANNOT catch a wrong word inside an
otherwise well-formed sentence. Do not read that pass as "the bodies were
read".

## Open items
None left open. The brand is RoidNet in Latin everywhere, never رويد نت.

## How much was looked at

315 pairs were extracted into the review set, out of 986 Arabic strings
in this repo - about 32%. The pair set was checked by rule - garbled words,
Latin letters inside Arabic, the same thing called two names - and every string
that failed a check was read against its English before it changed; those are
the ones in the sections above. The rest of the pair set, and every string
outside it, was not read by a reader.

## Second read, 24 December 2026: every lesson, both languages

The first audit (19-20 December) compared 315 of 986 Arabic strings and said so.
This pass read the app's own copy end to end instead: all 89 lessons in 12 files
(title, body and action, both languages), the 8 stage pairs, the 7 breathing
patterns, the 207 UI keys in `strings.dart`, and the walking program in
`assets/plan/plans.json`.

Strings changed: 2 - 1 meaning defect, 1 language error.

1. **lesson 42 "Build the ladder", meaning defect.** The English says "Each step
   should be uncomfortable but possible" - the criterion that tells a reader how
   to size a step, and the sentence that stops someone building a ladder of
   impossibilities. The Arabic did not have it. Added: «وكل درجة يجب أن تكون غير
   مريحة لكن ممكنة».
2. **lesson 30 "The two-minute rule", language error.** «الكوم الرابع» and «أي
   كوم» - الكوم is not a word; the app's own word two lines earlier is «أكوام».
   Now «الكومة الرابعة» and «أي كومة».

What was checked mechanically rather than by eye: every number in
`plans.json` (66 days x 4 fields, Arabic-Indic digits normalised first) against
its English twin - 0 mismatches; and the 207 UI keys pair by key with none
missing on either side.

What holds, and is worth recording so a later pass does not "improve" it: every
safety clause in the app is present and unsoftened in Arabic. The panic lessons
keep «لا تفترض أن عرضًا جديدًا هو هلع», «اتصل برقم الطوارئ المحلي» and «لا تؤخر
رعاية الطوارئ من أجل تمرين في التطبيق»; lesson 54 keeps the permission not to
follow a breathing schedule («لا يلزم أن تتنفّس وفق توقيت»); lesson 50 keeps
«لا تغيّر خطة اتفقت عليها مع مختص من أجل تمرين في تطبيق»; the alcohol lesson
keeps «التوقف المفاجئ خطر على من يشرب كثيرًا بانتظام» and sends a heavy drinker
to a doctor rather than to a rule; and the disclaimer keeps the crisis line and
"thoughts of ending your life" as «أفكار بإنهاء حياتك».

### `assets/plan/plans.json` is not used by the app

No file in `lib/` references `assets/plan/plans.json` or the plan screen: the
walking program (3 levels, 66 days) ships as an asset nothing loads. That is why
nobody noticed it is the only place in the app written with Arabic-Indic digits,
against the owner rule of 15 December that numerals are Latin digits in every
language. Left alone rather than deleted: it is a product decision, not an
Arabic one, and if the screen is ever turned on the digits need converting.
