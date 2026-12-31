import 'package:material_ui/material_ui.dart';

import 'bidi.dart';
import 'digits.dart';

/// String table. All user-facing text goes through here so a locale can be
/// added later by adding one more map. Arabic is written as Arabic, not as a
/// translation of English word order.
class Strings {
  Strings(this.code);
  final String code;

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode);

  String t(String key, [Map<String, String> args = const {}]) {
    var value = (_table[code] ?? _table['en']!)[key] ?? _table['en']![key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return d(value);
  }

  /// A numeral the user will read: Latin digits 0-9 in every language,
  /// Arabic included (owner rule 2026-12-15).
  String d(String value) => bidiNumbers(latinDigits(value));

  static String _arabicForm(int n) {
    if (n == 0) return 'zero';
    if (n == 1) return 'one';
    if (n == 2) return 'two';
    final rest = n % 100;
    if (rest >= 3 && rest <= 10) return 'few';
    if (rest >= 11 && rest <= 99) return 'many';
    return 'other';
  }

  String plural(String key, int n, [Map<String, String> args = const {}]) {
    final form = code == 'ar' ? _arabicForm(n) : (n == 1 ? 'one' : 'other');
    final table = _table[code] ?? _table['en']!;
    final candidate = '${key}_$form';
    return t(table.containsKey(candidate) ? candidate : key,
        {...args, 'n': '$n'});
  }

  /// "2 min" from a second count, in either language.
  String seconds(int n) {
    if (code == 'ar') return d('$n ثانية');
    return d('$n s');
  }

  String minutes(int n) => code == 'ar' ? d('$n دقيقة') : d('$n min');

  static Map<String, String> get arabicTable => _table['ar']!;

  static Iterable<String> get debugKeys =>
      _table.values.expand((m) => m.keys).toSet();

  static const Map<String, Map<String, String>> _table = {
    'en': {
      'appName': 'Anxiety Toolkit',
      'adLabel': 'Ad',
      'tabToday': 'Now',
      'tabTools': 'Tools',
      'tabLearn': 'Learn',
      'tabSettings': 'Settings',
      'pressBackAgain': 'Press back again to exit',
      'stepOf': 'Step {a} of {b}',
      'back': 'Back',
      'next': 'Next',
      'cancel': 'Cancel',
      'ok': 'OK',
      'close': 'Close',
      'save': 'Save',
      'continue': 'Continue',
      'done': 'Done',
      'delete': 'Delete',
      'edit': 'Edit',
      'gotIt': 'Got it',
      'retry': 'Try again',
      'howItWorks': 'How it works',
      'guideToolsTitle': 'How the tools work',
      'guideToolsBody':
          'Pick one tool and answer one short question at a time. Example: in the thought record you write what happened, then the thought, then a fairer sentence. You can edit or delete anything you save.',
      'guideLearnTitle': 'How the lessons work',
      'guideLearnBody':
          'There are 8 stages with 11 lessons in each. The first 4 lessons in every stage are open. Example: lessons 1 to 4 are open, and lesson 5 is locked. A short ad can open one locked lesson.',
      'guidePatternTitle': 'How this page works',
      'guidePatternBody':
          'This page only counts what you saved. Example: if you save 3 panic logs, it shows 3. It does not guess and it does not score you.',
      'guideExerciseTitle': 'One step at a time',
      'guideExerciseBody':
          'Answer one question, then tap Next. Example: first write what happened, then what you felt. Short answers are fine. You can edit or delete the saved entry later.',
      'deleteConfirmTitle': 'Delete this entry?',
      'deleteConfirmBody': 'Delete "{name}" from {date}? This cannot be undone.',
      'entryUpdated': 'Entry updated',
      'editingEntry': 'You are editing a saved entry',
      'cancelEdit': 'Cancel editing',
      'freePerStage': '{a} of {b} open in this stage',
      'watchAdOpenOne': 'Watch a short ad, open 1 more lesson',
      'watchAdOpenOneSub': 'It opens: {name}',
      'adLoading': 'Loading the ad...',
      'adFailed': 'The ad did not load. Nothing was opened. Check the internet and try again.',
      'adOpened': 'Lesson opened',
      'lessonLockedTitle': 'This lesson is locked',
      'discountTitle': 'A smaller price, once',
      'discountSub':
          'Same one-time unlock, for less. One payment, no subscription, no renewal. It removes every ad too.',
      'discountCta': 'Unlock for less',
      'discountLater': 'Continue with the free lessons',
      'paywallRetry': 'Try loading the price again',
      // onboarding
      'welcomeTitle': 'Something to do with it',
      'welcomeSub':
          'A set of CBT skills for panic and worry: breathing that works, grounding (coming back to the room through your five senses), thought records, and a ladder back to the things you avoid.',
      'welcomeB1': 'Practices that work in the moment, always free',
      'welcomeB2': '{n} lessons in {s} stages',
      'welcomeB3': 'Everything stays on this phone',
      'onboardingDone': 'Start',
      // now / home
      'nowKicker': 'Right now',
      'nowTitle': 'What do you need?',
      'careUrgent': 'For sudden chest pain that does not go away, or severe trouble breathing, call your local emergency number now. Do not assume it is panic. Ask a clinician about new, different or worsening symptoms.',
      'breatheSafety': 'Keep each breath comfortable. Stop if you feel dizzy or uncomfortable, and go back to breathing normally.',
      'careLink': 'When to get medical help',
      'groundHeroButton': 'Start grounding',
      'panicNowButton': 'Panic now? Start here',
      'panicNowSub': 'One tap. We breathe together, then grounding. No choices to make.',
      'panicTitle': 'Panic help',
      'panicBreatheTitle': 'Breathe with the circle',
      'panicBreatheSub': 'In slowly, out more slowly. You do not need to do anything else.',
      'panicNextGround': 'Now grounding: tap what you notice',
      'panicSkipBreathe': 'Skip breathing, go to grounding',
      'panicExit': 'Exit',
      'panicDoneTitle': 'You did it. Stay here a moment.',
      'panicDoneSub': 'Drink some water if you can. If this keeps happening, talk to a doctor or therapist.',
      'panicAgain': 'Do it again',
      'vibration': 'Vibration with breathing',
      'vibrationOn': 'Vibration on',
      'vibrationOff': 'Vibration off',
      'groundHeroTitle': 'Start with what you see',
      'needCalm': 'I need to calm down',
      'needCalmSub': 'A slow, steady rhythm',
      'needGroundSub': 'One sense at a time (5-4-3-2-1).',
      'needThink': 'A thought is stuck',
      'needThinkSub': 'Write it down, step by step',
      'needLog': 'I had a panic attack',
      'needLogSub': 'Write it down. See the pattern.',
      'checkInTitle': 'Today',
      'checkInBody': 'One tap. No streaks to break.',
      'checkInFree': 'No panic today',
      'checkInPanic': 'Panic today',
      'checkInDone': 'Logged for today',
      'panicFreeDays': 'Days without panic',
      'breathingSessions': 'Breathing practices',
      'lessonsRead': 'Lessons read',
      'todayLesson': 'Today\'s lesson',
      'openLesson': 'Read it',
      'progress': '{a} of {b} lessons read',
      // breathe
      'breatheTitle': 'Breathe',
      'breatheSub': 'Pick a pattern and follow the circle.',
      'start': 'Start',
      'stop': 'Stop',
      'inhale': 'In',
      'hold': 'Hold',
      'exhale': 'Out',
      'cyclesLeft': '{n} breaths left',
      'seconds': 'seconds',
      'breatheDone': 'Done. Notice what changed, even a little.',
      'practiceFree': 'No sign-in needed',
      // tools
      'toolsTitle': 'Tools',
      'toolsSub': 'Written exercises. They work better than thinking harder.',
      'history': 'Saved entries',
      'patternTitle': 'Your record, read back',
      'patternSub':
          'What the log says now that there are entries in it. Counted from what you wrote, nothing guessed.',
      'patternPanic': 'Panic log',
      'patternPanicCount': 'Entries',
      'patternLast30': 'In the last 30 days',
      'patternAverage': 'Average length, minutes',
      'patternMonths': 'Six months',
      'patternLadder': 'Exposure ladder',
      'patternSteps': 'Steps logged',
      'patternPredicted': 'Last predicted badness, 0-10',
      'patternBreathe': 'Breathing practiced',
      'patternSessions': 'Sessions',
      'patternMinutes': 'Minutes breathing',
      'patternLessons': 'Lessons read',
      'patternEmpty': 'Nothing logged yet. Fill in a tool and the counts start here.',
      'patternOpen': 'What your record says',
      'noEntries': 'Nothing saved yet',
      'entrySaved': 'Saved',
      'entryDelete': 'Delete this entry',
      'fieldRequired': 'Fill the first two fields at least',
      'groundTitle': '5-4-3-2-1 grounding',
      'groundSub': 'Tap what you notice. No typing needed, and no wrong answer.',
      'groundDone': 'Next',
      'groundFinished': 'You are back in the room.',
      'groundChosen': '{a} of {b} chosen',
      'groundEvenOne': 'Even one is a good start.',
      'groundFull': 'That is {b}. Tap one again to change it.',
      'groundSkip': 'Skip this sense',
      'groundWriteOwn': 'Want to write your own? (optional)',
      'groundYouChose': 'You noticed:',
      'exerciseExample': 'Example: {a}',
      'exerciseSkip': 'Skip this question',
      'exerciseWriteHint': 'Write a short answer here',
      'yes': 'Yes',
      'no': 'No',
      'contactEmail': 'Email support',
      'contactWhatsappSupport': 'Message us on WhatsApp',
      'ladderTitle': 'The ladder',
      'ladderSub': 'The steps you are working up to.',
      'ladderEmpty': 'No steps yet. Add the smallest one first.',
      'ladderAdd': 'Add a step',
      'ladderFear': 'How much fear (0-10)',
      'ladderDone': 'Mark as done',
      // learn
      'learnTitle': 'The program',
      'learnSub': '{n} lessons in {s} stages. One a day is enough.',
      'learnFree': '{a} of {b} lessons open',
      'lessonLocked': 'Locked',
      'lessonLockedBody':
          'This lesson is part of the paid program. Watch a short ad to open it, or unlock everything once.',
      'lessonUnlockAd': 'Watch ad, open lesson',
      'lessonUnlockPro': 'See the one-time unlock',
      'lessonNumber': 'Lesson {n}',
      'lessonAction': 'Today',
      'lessonDone': 'Mark as read',
      'lessonRead': 'Read',
      'stageNumber': 'Stage {n}',
      // settings
      'settingsTitle': 'Settings',
      'settingsTheme': 'Appearance',
      'themeSystem': 'System',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'settingsLanguage': 'Language',
      'langSystem': 'Device language',
      'settingsAbout': 'About & health note',
      'settingsPrivacy': 'Privacy',
      'settingsPrivacyBody':
          'Your entries, lessons and check-ins stay on this device. No account, no server copy. Ads (Google AdMob) and the optional one-time unlock (RevenueCat and your store) are the only network services. Unlocking removes all ads.',
      'settingsReset': 'Reset everything',
      'settingsResetConfirm':
          'This clears your entries, your lessons and your settings on this device. Continue?',
      'settingsResetYes': 'Reset',
      'developedBy': 'Developed by RoidNet',
      'website': 'Website',
      'contactWhatsapp': 'Contact us on WhatsApp',
      'share': 'Share the app',
      'rate': 'Rate the app',
      'privacyPolicy': 'Privacy policy',
      'termsOfUse': 'Terms of use',
      // paywall
      'paywallTitle': 'Unlock the whole program',
      'paywallSub':
          'One payment, no subscription, no renewal. It removes every ad too.',
      'paywallBullet1': 'All {n} lessons, including the exposure work',
      'paywallBullet2': 'Every practice and every tool stays free',
      'paywallBullet3': 'Remove all ads',
      'paywallCta': 'Unlock once',
      'paywallRestore': 'Restore Purchases',
      'restorePurchases': 'Restore Purchases',
      'restorePurchasesHint':
          'Already paid on this store account? Tap to bring your purchase back.',
      'restoreSuccess': 'Your purchase is back. Pro is open now.',
      'restoreNone':
          'No previous purchase was found for this store account.',
      'restoreError':
          'Restore did not finish. Check your connection and try again.',
      'paywallLater': 'Not now',
      'paywallLoading': 'Loading the store...',
      'paywallError':
          'The store is not reachable right now. Every practice still works.',
      // disclaimer
      'disclaimerTitle': 'Before you start',
      'disclaimerBody':
          'This app teaches self-help skills from cognitive behavioral therapy. It is not therapy, it does not diagnose anything, and it does not replace care from a doctor or a therapist.\n\nIf you have thoughts of harming yourself, are in crisis, or feel unsafe, contact your local emergency number or a crisis line now. This app cannot help with an emergency.\n\nSee a professional if anxiety stops you working or leaving the house, if your mood has been low for weeks, if you are using alcohol or drugs to cope, or if you have thoughts of ending your life. Those are not failures of effort.',
      'disclaimerAccept': 'I understand',
      // plurals
      'lessons_one': '{n} lesson',
      'lessons_other': '{n} lessons',
      'lessons_zero': 'No lessons',
      'lessons_two': 'Two lessons',
      'lessons_few': '{n} lessons',
      'lessons_many': '{n} lessons',
      'days_one': 'one day',
      'days_other': '{n} days',
      'days_two': 'two days',
      'days_few': '{n} days',
      'days_many': '{n} days',
      'entries_one': '1 entry',
      'entries_other': '{n} entries',
      'days_zero': 'no days',
    },
    'ar': {
      'appName': 'عدة القلق',
      'adLabel': 'إعلان',
      'tabToday': 'الآن',
      'tabTools': 'أدوات',
      'tabLearn': 'تعلّم',
      'tabSettings': 'الإعدادات',
      'pressBackAgain': 'اضغط رجوع مرة أخرى للخروج',
      'stepOf': 'الخطوة {a} من {b}',
      'back': 'رجوع',
      'next': 'التالي',
      'cancel': 'إلغاء',
      'ok': 'حسنًا',
      'close': 'إغلاق',
      'save': 'حفظ',
      'continue': 'متابعة',
      'done': 'تم',
      'delete': 'حذف',
      'edit': 'تعديل',
      'gotIt': 'فهمت',
      'retry': 'حاول مرة أخرى',
      'howItWorks': 'كيف يعمل التطبيق',
      'guideToolsTitle': 'كيف تعمل الأدوات',
      'guideToolsBody':
          'اختر أداة واحدة وأجب عن سؤال قصير في كل مرة. مثال: في سجل الأفكار تكتب ما حدث، ثم الفكرة، ثم جملة أعدل. ويمكنك تعديل أو حذف أي شيء تحفظه.',
      'guideLearnTitle': 'كيف تعمل الدروس',
      'guideLearnBody':
          'هناك 8 مراحل، وفي كل مرحلة 11 درسًا. أول 4 دروس في كل مرحلة مفتوحة. مثال: الدروس من 1 إلى 4 مفتوحة، والدرس 5 مقفل. ويمكن لإعلان قصير أن يفتح درسًا مقفلًا واحدًا.',
      'guidePatternTitle': 'كيف تعمل هذه الصفحة',
      'guidePatternBody':
          'هذه الصفحة تعدّ فقط ما حفظته. مثال: إذا حفظت 3 سجلات هلع، يظهر الرقم 3. لا تخمّن ولا تعطيك نقاطًا.',
      'guideExerciseTitle': 'خطوة واحدة في كل مرة',
      'guideExerciseBody':
          'أجب عن سؤال واحد، ثم اضغط التالي. مثال: اكتب أولًا ما حدث، ثم ما شعرت به. الإجابات القصيرة تكفي. ويمكنك تعديل السجل المحفوظ أو حذفه لاحقًا.',
      'deleteConfirmTitle': 'حذف هذا السجل؟',
      'deleteConfirmBody': 'هل تريد حذف «{name}» من {date}؟ لا يمكن التراجع عن هذا.',
      'entryUpdated': 'تم تحديث السجل',
      'editingEntry': 'أنت تعدّل سجلًا محفوظًا',
      'cancelEdit': 'إلغاء التعديل',
      'freePerStage': '{a} من {b} مفتوحة في هذه المرحلة',
      'watchAdOpenOne': 'شاهد إعلانًا قصيرًا وافتح درسًا إضافيًا',
      'watchAdOpenOneSub': 'سيفتح: {name}',
      'adLoading': 'جارٍ تحميل الإعلان...',
      'adFailed': 'لم يُحمّل الإعلان. لم يُفتح شيء. تحقق من الإنترنت وحاول مرة أخرى.',
      'adOpened': 'فُتح الدرس',
      'lessonLockedTitle': 'هذا الدرس مقفل',
      'discountTitle': 'سعر أصغر، مرة واحدة',
      'discountSub':
          'الفتح نفسه مرة واحدة، بسعر أقل. دفعة واحدة، بلا اشتراك ولا تجديد. ويزيل كل الإعلانات أيضًا.',
      'discountCta': 'افتح بسعر أقل',
      'discountLater': 'تابع بالدروس المجانية',
      'paywallRetry': 'حاول تحميل السعر مرة أخرى',
      'welcomeTitle': 'شيء تفعله به',
      'welcomeSub':
          'مجموعة مهارات معرفية سلوكية للهلع والقلق: تنفس يعمل، وتأريض (العودة إلى الغرفة بالحواس الخمس)، وسجل أفكار، وسلّم يعيدك إلى ما تتجنبه.',
      'welcomeB1': 'تمارين تعمل في اللحظة، ومجانية دائمًا',
      'welcomeB2': '{n} درسًا في {s} مراحل',
      'welcomeB3': 'كل شيء يبقى على هذا الهاتف',
      'onboardingDone': 'ابدأ',
      'nowKicker': 'الآن',
      'nowTitle': 'ماذا تحتاج؟',
      'careUrgent': 'إذا شعرت بألم مفاجئ في الصدر ولم يزُل، أو واجهت صعوبة شديدة في التنفس، فاتصل برقم الطوارئ المحلي الآن. لا تفترض أن السبب هو الهلع. اسأل مختصًا عن أي أعراض جديدة أو مختلفة أو متفاقمة.',
      'breatheSafety': 'تنفّس من دون إجبار. إذا شعرت بدوار أو انزعاج، فأوقف التمرين وعُد إلى تنفّسك المعتاد.',
      'careLink': 'متى تطلب المساعدة الطبية؟',
      'groundHeroButton': 'ابدأ التمرين',
      'panicNowButton': 'هلع الآن؟ ابدأ من هنا',
      'panicNowSub': 'ضغطة واحدة. نتنفس معًا، ثم تمرين التأريض. بلا اختيارات محيّرة.',
      'panicTitle': 'مساعدة الهلع',
      'panicBreatheTitle': 'تنفّس مع الدائرة',
      'panicBreatheSub': 'شهيق ببطء، وزفير أبطأ. لا تحتاج أن تفعل شيئًا آخر.',
      'panicNextGround': 'الآن التأريض: اضغط ما تلاحظه',
      'panicSkipBreathe': 'تخطي التنفس، إلى التأريض',
      'panicExit': 'خروج',
      'panicDoneTitle': 'أحسنت. ابقَ هنا لحظة.',
      'panicDoneSub': 'اشرب بعض الماء إن استطعت. وإذا تكرر هذا، تحدث مع طبيب أو معالج.',
      'panicAgain': 'كرر التمرين',
      'vibration': 'اهتزاز مع التنفس',
      'vibrationOn': 'الاهتزاز يعمل',
      'vibrationOff': 'الاهتزاز متوقف',
      'groundHeroTitle': 'ابدأ بما تراه',
      'needCalm': 'أحتاج أن أهدأ',
      'needCalmSub': 'إيقاع بطيء ومريح',
      'needGroundSub': 'حاسة واحدة في كل مرة (5-4-3-2-1).',
      'needThink': 'فكرة عالقة',
      'needThinkSub': 'فكّكها على ورق',
      'needLog': 'مررت بنوبة هلع',
      'needLogSub': 'سجّلها، وانظر إلى النمط',
      'checkInTitle': 'اليوم',
      'checkInBody': 'ضغطة واحدة. بلا سلسلة أيام.',
      'checkInFree': 'يوم بلا هلع',
      'checkInPanic': 'يوم مع هلع',
      'checkInDone': 'مسجّل لليوم',
      'panicFreeDays': 'أيام بلا هلع',
      'breathingSessions': 'تمارين التنفس',
      'lessonsRead': 'الدروس المقروءة',
      'todayLesson': 'درس اليوم',
      'openLesson': 'اقرأه',
      'progress': '{a} من {b} درسًا مقروءًا',
      'breatheTitle': 'تنفّس',
      'breatheSub': 'اختر نمطًا واتبع الدائرة.',
      'start': 'ابدأ',
      'stop': 'إيقاف',
      'inhale': 'شهيق',
      'hold': 'حبس',
      'exhale': 'زفير',
      'cyclesLeft': 'بقيت {n} أنفاس',
      'seconds': 'ثوانٍ',
      'breatheDone': 'تم. لاحظ ما تغيّر، ولو قليلًا.',
      'practiceFree': 'بدون تسجيل دخول',
      'toolsTitle': 'أدوات',
      'toolsSub': 'تمارين مكتوبة. تعمل أفضل من محاولة التفكير أكثر.',
      'history': 'السجلات المحفوظة',
      'patternTitle': 'سجلك، مقروءًا',
      'patternSub':
          'ما يقوله السجل الآن وقد امتلأ. محسوب من كلامك، ولا شيء مخمّن.',
      'patternPanic': 'سجل الهلع',
      'patternPanicCount': 'السجلات',
      'patternLast30': 'في آخر 30 يومًا',
      'patternAverage': 'متوسط المدة، بالدقائق',
      'patternMonths': 'ستة أشهر',
      'patternLadder': 'سلّم التعرّض',
      'patternSteps': 'خطوات مسجّلة',
      'patternPredicted': 'آخر تقدير لمدى السوء، من 0 إلى 10',
      'patternBreathe': 'تنفّس متدرَّب',
      'patternSessions': 'الجلسات',
      'patternMinutes': 'دقائق التنفّس',
      'patternLessons': 'دروس مقروءة',
      'patternEmpty': 'لا شيء مسجّل بعد. املأ أداة وتبدأ الأعداد هنا.',
      'patternOpen': 'ما يقوله سجلك',
      'noEntries': 'لا شيء محفوظ بعد',
      'entrySaved': 'حُفظ',
      'entryDelete': 'احذف هذا السجل',
      'fieldRequired': 'املأ الحقلين الأولين على الأقل',
      'groundTitle': 'تمرين التأريض 5-4-3-2-1',
      'groundSub': 'اضغط ما تلاحظه. لا حاجة للكتابة، ولا توجد إجابة خاطئة.',
      'groundDone': 'التالي',
      'groundFinished': 'عدت إلى الغرفة.',
      'groundChosen': 'اخترت {a} من {b}',
      'groundEvenOne': 'حتى اختيار واحد بداية جيدة.',
      'groundFull': 'هذا هو العدد {b}. اضغط واحدًا مرة أخرى لتغييره.',
      'groundSkip': 'تخطي هذه الحاسة',
      'groundWriteOwn': 'هل تريد كتابة شيء من عندك؟ (اختياري)',
      'groundYouChose': 'لاحظت:',
      'exerciseExample': 'مثال: {a}',
      'exerciseSkip': 'تخطي هذا السؤال',
      'exerciseWriteHint': 'اكتب إجابة قصيرة هنا',
      'yes': 'نعم',
      'no': 'لا',
      'contactEmail': 'راسلنا بالبريد',
      'contactWhatsappSupport': 'راسلنا على واتساب',
      'ladderTitle': 'السلّم',
      'ladderSub': 'الدرجات التي تعمل للوصول إليها.',
      'ladderEmpty': 'لا درجات بعد. أضف الأصغر أولًا.',
      'ladderAdd': 'أضف درجة',
      'ladderFear': 'مقدار الخوف (من 0 إلى 10)',
      'ladderDone': 'ضع علامة منفّذة',
      'learnTitle': 'البرنامج',
      'learnSub': '{n} درسًا في {s} مراحل. درس واحد في اليوم يكفي.',
      'learnFree': '{a} من {b} درسًا مفتوحًا',
      'lessonLocked': 'مقفل',
      'lessonLockedBody':
          'هذا الدرس جزء من البرنامج المدفوع. شاهد إعلانًا قصيرًا لفتحه، أو افتح كل شيء مرة واحدة.',
      'lessonUnlockAd': 'شاهد إعلانًا وافتح الدرس',
      'lessonUnlockPro': 'اطّلع على الفتح مرة واحدة',
      'lessonNumber': 'الدرس {n}',
      'lessonAction': 'اليوم',
      'lessonDone': 'ضع علامة مقروء',
      'lessonRead': 'مقروء',
      'stageNumber': 'المرحلة {n}',
      'settingsTitle': 'الإعدادات',
      'settingsTheme': 'المظهر',
      'themeSystem': 'النظام',
      'themeLight': 'فاتح',
      'themeDark': 'داكن',
      'settingsLanguage': 'اللغة',
      'langSystem': 'لغة الجهاز',
      'settingsAbout': 'عن التطبيق وملاحظة صحية',
      'settingsPrivacy': 'الخصوصية',
      'settingsPrivacyBody':
          'سجلاتك ودروسك وتسجيلاتك تبقى على هذا الجهاز. لا حساب ولا نسخة على خادم. الإعلانات (Google AdMob) والفتح الاختياري مرة واحدة (RevenueCat ومتجرك) هما الخدمتان الوحيدتان عبر الشبكة. الفتح يزيل كل الإعلانات.',
      'settingsReset': 'إعادة ضبط كل شيء',
      'settingsResetConfirm':
          'هذا يمسح سجلاتك ودروسك وإعداداتك على هذا الجهاز. هل تريد المتابعة؟',
      'settingsResetYes': 'إعادة الضبط',
      'developedBy': 'تطوير RoidNet',
      'website': 'الموقع',
      'contactWhatsapp': 'تواصل معنا على واتساب',
      'share': 'شارك التطبيق',
      'rate': 'قيّم التطبيق',
      'privacyPolicy': 'سياسة الخصوصية',
      'termsOfUse': 'شروط الاستخدام',
      'paywallTitle': 'افتح البرنامج كاملًا',
      'paywallSub': 'دفعة واحدة، بلا اشتراك ولا تجديد. وتزيل كل الإعلانات أيضًا.',
      'paywallBullet1': 'كل الدروس الـ{n}، بما فيها عمل التعرّض',
      'paywallBullet2': 'كل تمرين وكل أداة تبقى مجانية',
      'paywallBullet3': 'إزالة كل الإعلانات',
      'paywallCta': 'افتح مرة واحدة',
      'paywallRestore': 'استعادة المشتريات',
      'restorePurchases': 'استعادة المشتريات',
      'restorePurchasesHint':
          'هل دفعت من قبل بهذا الحساب في المتجر؟ اضغط لاسترجاع شرائك.',
      'restoreSuccess': 'تمت استعادة شرائك. النسخة الكاملة مفتوحة الآن.',
      'restoreNone': 'لم نجد أي شراء سابق لهذا الحساب في المتجر.',
      'restoreError': 'لم تكتمل الاستعادة. تحقق من الاتصال وحاول مرة أخرى.',
      'paywallLater': 'ليس الآن',
      'paywallLoading': 'جارٍ تحميل المتجر...',
      'paywallError': 'المتجر غير متاح الآن. كل التمارين تعمل كما هي.',
      'disclaimerTitle': 'قبل أن تبدأ',
      'disclaimerBody':
          'يعلّمك هذا التطبيق مهارات مساعدة ذاتية من العلاج المعرفي السلوكي. وهو ليس علاجًا نفسيًا، ولا يشخّص أي حالة، ولا يُغني عن رعاية طبيب أو معالج.\n\nإن جاءتك أفكار بإيذاء نفسك، أو كنت في أزمة، أو شعرت بأنك غير آمن، فاتصل برقم الطوارئ في بلدك أو بخط أزمات الآن. هذا التطبيق لا يستطيع المساعدة في حالة طارئة.\n\nراجع مختصًا إذا منعك القلق من العمل أو الخروج من البيت، أو كان مزاجك منخفضًا منذ أسابيع، أو كنت تستخدم الكحول أو المخدرات للتكيّف، أو جاءتك أفكار بإنهاء حياتك. هذه ليست فشلًا في الجهد.',
      'disclaimerAccept': 'أفهم ذلك',
      'lessons_one': 'درس واحد',
      'lessons_other': '{n} درسًا',
      'lessons_zero': 'لا دروس',
      'lessons_two': 'درسان',
      'lessons_few': '{n} دروس',
      'lessons_many': '{n} درسًا',
      'days_one': 'يوم واحد',
      'days_other': '{n} يومًا',
      'days_two': 'يومان',
      'days_few': '{n} أيام',
      'days_many': '{n} يومًا',
      'entries_one': 'سجل واحد',
      'entries_other': '{n} سجل',
      'entries_two': 'سجلان',
      'entries_few': '{n} سجلات',
      'entries_many': '{n} سجلًا',
      'days_zero': 'لا أيام',
    },
  };
}

extension Tr on BuildContext {
  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);

  String plural(String key, int n, [Map<String, String> args = const {}]) =>
      Strings.of(this).plural(key, n, args);

  String d(String value) => bidiNumbers(latinDigits(value));

  String seconds(int n) => Strings.of(this).seconds(n);

  String minutes(int n) => Strings.of(this).minutes(n);
}
