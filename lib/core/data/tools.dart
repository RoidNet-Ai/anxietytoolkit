import '../l10n/bidi.dart';
/// The practices the app runs: breathing patterns with real timings, a
/// grounding sequence, and the short exercises that fit in a pocket.
class BreathingPattern {
  const BreathingPattern({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.noteEn,
    required this.noteAr,
    required this.inhale,
    required this.holdIn,
    required this.exhale,
    required this.holdOut,
    required this.cycles,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String noteEn;
  final String noteAr;

  /// Seconds per phase. A zero phase is skipped.
  final int inhale;
  final int holdIn;
  final int exhale;
  final int holdOut;
  final int cycles;

  String name(bool ar) => ar ? bidiNumbers(nameAr) : nameEn;
  String note(bool ar) => ar ? noteAr : noteEn;

  int get cycleSeconds => inhale + holdIn + exhale + holdOut;
  int get totalSeconds => cycleSeconds * cycles;
}

const List<BreathingPattern> breathingPatterns = [
  BreathingPattern(
    id: 'long_exhale',
    nameEn: 'Long exhale',
    nameAr: 'زفير طويل',
    noteEn:
        'In for four, out for six, no holds. Follow the count only if it feels comfortable.',
    noteAr:
        'شهيق لأربع عدّات وزفير لست، بلا حبس للنفس. اتبع العدّ فقط إذا كان مريحًا.',
    inhale: 4,
    holdIn: 0,
    exhale: 6,
    holdOut: 0,
    cycles: 10,
  ),
  BreathingPattern(
    id: 'box',
    nameEn: 'Box breathing',
    nameAr: 'تنفس المربع',
    noteEn:
        'Four in, four hold, four out, four hold. Steady and easy to count when your mind is loud.',
    noteAr:
        'أربع شهيق، وأربع حبس، وأربع زفير، وأربع حبس. منتظم وسهل العدّ حين يكون ذهنك صاخبًا.',
    inhale: 4,
    holdIn: 4,
    exhale: 4,
    holdOut: 4,
    cycles: 8,
  ),
  BreathingPattern(
    id: 'gentle_equal',
    nameEn: 'Gentle 3-3',
    nameAr: 'تنفّس هادئ 3-3',
    noteEn:
        'Three in and three out, at an easy pace. Let the air move without forcing it.',
    noteAr:
        'ثلاث عدّات للشهيق وثلاث للزفير على مهل. دع الهواء يتحرّك من دون إجبار.',
    inhale: 3,
    holdIn: 0,
    exhale: 3,
    holdOut: 0,
    cycles: 20,
  ),
  BreathingPattern(
    id: 'four_seven_eight',
    nameEn: '4-7-8',
    nameAr: '4-7-8',
    noteEn:
        'In for four, hold for seven, out for eight. A long hold and a longer out; use it at the end of the day, not in the middle of a crisis.',
    noteAr:
        'شهيق أربع، وحبس سبع، وزفير ثماني. حبس طويل وزفير أطول؛ استخدمه في نهاية اليوم، لا في وسط الأزمة.',
    inhale: 4,
    holdIn: 7,
    exhale: 8,
    holdOut: 0,
    cycles: 6,
  ),
  BreathingPattern(
    id: 'long_out',
    nameEn: 'Long out 4-8',
    nameAr: 'زفير طويل 4-8',
    noteEn:
        'Four in, eight out, no holds. Try a shorter pattern if eight feels too long.',
    noteAr:
        'أربع عدّات للشهيق وثمانٍ للزفير، بلا حبس. جرّب نمطًا أقصر إذا كانت ثماني عدّات طويلة عليك.',
    inhale: 4,
    holdIn: 0,
    exhale: 8,
    holdOut: 0,
    cycles: 12,
  ),
  BreathingPattern(
    id: 'hum',
    nameEn: 'Humming out',
    nameAr: 'همهمة مع الزفير',
    noteEn:
        'In through the nose for four, then hum the whole way out. The hum forces a long exhale and puts the vibration in your chest, which is easier to follow than counting.',
    noteAr:
        'شهيق من الأنف أربعًا، ثم همهمة طوال الزفير. الهمهمة تفرض زفيرًا طويلًا وتضع الاهتزاز في صدرك، وهو أسهل متابعة من العد.',
    inhale: 4,
    holdIn: 0,
    exhale: 8,
    holdOut: 0,
    cycles: 8,
  ),
  BreathingPattern(
    id: 'coherent',
    nameEn: 'Coherent 5-5',
    nameAr: 'تنفس متناسق 5-5',
    noteEn:
        'Five in, five out, for five minutes. The daily practice, not the emergency one.',
    noteAr:
        'خمس شهيق وخمس زفير، لخمس دقائق. تمرين يومي، لا تمرين الطوارئ.',
    inhale: 5,
    holdIn: 0,
    exhale: 5,
    holdOut: 0,
    cycles: 30,
  ),
];

/// One step of the 5-4-3-2-1 grounding sequence.
///
/// Grounding is not a test and has no right answer (owner note 2026-12-18):
/// the person taps ready-made things they notice, so nothing has to be
/// typed while panicking. Writing their own is optional.
class GroundingStep {
  const GroundingStep({
    required this.count,
    required this.titleEn,
    required this.titleAr,
    required this.helpEn,
    required this.helpAr,
    required this.optionsEn,
    required this.optionsAr,
    required this.hintEn,
    required this.hintAr,
  });
  final int count;
  final String titleEn;
  final String titleAr;
  final String helpEn;
  final String helpAr;
  final List<String> optionsEn;
  final List<String> optionsAr;

  /// Placeholder for the optional write-your-own field, with an example.
  final String hintEn;
  final String hintAr;

  String title(bool ar) => ar ? titleAr : titleEn;
  String help(bool ar) => ar ? helpAr : helpEn;
  List<String> options(bool ar) => ar ? optionsAr : optionsEn;
  String hint(bool ar) => ar ? hintAr : hintEn;
}

const List<GroundingStep> groundingSteps = [
  GroundingStep(
    count: 5,
    titleEn: 'Choose 5 things you can see now',
    titleAr: 'اختر 5 أشياء تراها الآن',
    helpEn:
        'Look around slowly and tap what you notice. Example: a door, a window, the light. There is no wrong answer.',
    helpAr:
        'انظر حولك على مهل واضغط ما تلاحظه. مثال: باب، نافذة، ضوء. لا توجد إجابة خاطئة.',
    optionsEn: [
      'A door',
      'A window',
      'The light',
      'A wall',
      'The floor',
      'My hands',
      'A chair',
      'A colour I like',
    ],
    optionsAr: [
      'باب',
      'نافذة',
      'الضوء',
      'جدار',
      'الأرضية',
      'يداي',
      'كرسي',
      'لون أحبه',
    ],
    hintEn: 'Example: the blue cup on the table',
    hintAr: 'مثال: الكوب الأزرق على الطاولة',
  ),
  GroundingStep(
    count: 4,
    titleEn: 'Choose 4 things you can hear now',
    titleAr: 'اختر 4 أشياء تسمعها الآن',
    helpEn:
        'Listen for a few seconds and tap what you hear. Example: your breathing, a voice, cars outside.',
    helpAr:
        'أنصت بضع ثوانٍ واضغط ما تسمعه. مثال: صوت تنفسك، صوت شخص، سيارات في الخارج.',
    optionsEn: [
      'My breathing',
      'A voice',
      'Cars outside',
      'Birds',
      'A clock',
      'A fan or air conditioner',
      'Footsteps',
      'Quiet between sounds',
    ],
    optionsAr: [
      'صوت تنفسي',
      'صوت شخص',
      'سيارات في الخارج',
      'صوت طيور',
      'صوت ساعة',
      'مروحة أو مكيف',
      'صوت خطوات',
      'الهدوء بين الأصوات',
    ],
    hintEn: 'Example: rain on the window',
    hintAr: 'مثال: صوت المطر على النافذة',
  ),
  GroundingStep(
    count: 3,
    titleEn: 'Choose 3 things you can touch now',
    titleAr: 'اختر 3 أشياء تلمسها الآن',
    helpEn:
        'Notice what your body is touching. Example: the chair under you, the floor under your feet.',
    helpAr:
        'لاحظ ما يلمسه جسمك الآن. مثال: الكرسي تحتك، الأرضية تحت قدميك.',
    optionsEn: [
      'The chair under me',
      'The floor under my feet',
      'My clothes',
      'My hands together',
      'A wall',
      'Something cold',
      'Something soft',
      'My phone',
    ],
    optionsAr: [
      'الكرسي تحتي',
      'الأرضية تحت قدمي',
      'ملابسي',
      'يداي معًا',
      'جدار',
      'شيء بارد',
      'شيء ناعم',
      'هاتفي',
    ],
    hintEn: 'Example: the cold table under my hand',
    hintAr: 'مثال: الطاولة الباردة تحت يدي',
  ),
  GroundingStep(
    count: 2,
    titleEn: 'Choose 2 things you can smell now',
    titleAr: 'اختر شيئين تشمهما الآن',
    helpEn:
        'Breathe in slowly through your nose. Example: fresh air, coffee, soap. No strong smell is fine too.',
    helpAr:
        'خذ نفسًا بطيئًا من أنفك. مثال: هواء نقي، قهوة، صابون. وإن لم توجد رائحة قوية، فهذا عادي أيضًا.',
    optionsEn: [
      'Fresh air',
      'Coffee or tea',
      'Soap',
      'Food',
      'Perfume',
      'Rain or earth',
      'Paper or a book',
      'No strong smell',
    ],
    optionsAr: [
      'هواء نقي',
      'قهوة أو شاي',
      'صابون',
      'طعام',
      'عطر',
      'مطر أو تراب',
      'ورق أو كتاب',
      'لا رائحة قوية',
    ],
    hintEn: 'Example: the smell of tea',
    hintAr: 'مثال: رائحة الشاي',
  ),
  GroundingStep(
    count: 1,
    titleEn: 'Choose 1 thing you can taste now',
    titleAr: 'اختر شيئًا واحدًا تتذوقه الآن',
    helpEn:
        'Notice the taste in your mouth. Example: water, tea, toothpaste. Nothing right now is fine too.',
    helpAr:
        'لاحظ الطعم في فمك. مثال: ماء، شاي، معجون أسنان. وإن لم يوجد طعم الآن، فهذا عادي أيضًا.',
    optionsEn: [
      'A sip of water',
      'Tea or coffee',
      'Toothpaste',
      'Something I ate',
      'Nothing right now',
    ],
    optionsAr: [
      'رشفة ماء',
      'شاي أو قهوة',
      'معجون أسنان',
      'شيء أكلته',
      'لا شيء الآن',
    ],
    hintEn: 'Example: a mint taste',
    hintAr: 'مثال: طعم النعناع',
  ),
];

/// The short written exercises. Each one is a small form with fixed fields,
/// so nothing has to be invented at the moment it is needed.
class WrittenExercise {
  const WrittenExercise({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.subEn,
    required this.subAr,
    required this.fieldsEn,
    required this.fieldsAr,
    this.examplesEn = const [],
    this.examplesAr = const [],
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String subEn;
  final String subAr;
  final List<String> fieldsEn;
  final List<String> fieldsAr;

  /// One short example per field, shown above the field so the person
  /// always knows what to write (owner note 2026-12-18).
  final List<String> examplesEn;
  final List<String> examplesAr;

  String title(bool ar) => ar ? titleAr : titleEn;
  String sub(bool ar) => ar ? subAr : subEn;
  List<String> fields(bool ar) => ar ? fieldsAr : fieldsEn;

  String? example(bool ar, int i) {
    final list = ar ? examplesAr : examplesEn;
    return i < list.length && list[i].isNotEmpty ? list[i] : null;
  }
}

const List<WrittenExercise> writtenExercises = [
  WrittenExercise(
    id: 'thought_record',
    titleEn: 'Thought record',
    titleAr: 'سجل الأفكار',
    subEn: 'Take the thought apart instead of arguing with it at 2 a.m.',
    subAr: 'فكّك الفكرة بدل أن تجادل نفسك في الثانية فجرًا.',
    fieldsEn: [
      'What happened, or what was I doing?',
      'The thought, in one sentence',
      'The feeling, and how strong (0-10)',
      'Evidence for the thought',
      'Evidence against it',
      'A fairer sentence',
      'How strong is the feeling now (0-10)',
    ],
    fieldsAr: [
      'ماذا حدث، أو ماذا كنت أفعل؟',
      'الفكرة، في جملة واحدة',
      'الشعور، وشدته (من 0 إلى 10)',
      'ما يدعم الفكرة',
      'ما يعارضها',
      'جملة أعدل',
      'ما شدة الشعور الآن (من 0 إلى 10)',
    ],
    examplesEn: [
      'I was in the supermarket queue.',
      'Something bad will happen to me here.',
      'Fear — tap a number below, like 7.',
      'My heart is fast and I feel dizzy.',
      'I felt this before and I was safe.',
      'This is uncomfortable, and it will pass.',
      'Fear — tap a number below, like 4.',
    ],
    examplesAr: [
      'كنت في طابور السوق.',
      'سيحدث لي شيء سيئ هنا.',
      'خوف — اضغط رقمًا في الأسفل، مثل 7.',
      'قلبي سريع وأشعر بدوار.',
      'شعرت بهذا من قبل وكنت بخير.',
      'هذا مزعج، وسيمر.',
      'خوف — اضغط رقمًا في الأسفل، مثل 4.',
    ],
  ),
  WrittenExercise(
    id: 'worry_window',
    titleEn: 'Worry window',
    titleAr: 'نافذة القلق',
    subEn: 'Fifteen minutes, once a day, for everything you are carrying.',
    subAr: 'خمس عشرة دقيقة، مرة في اليوم، لكل ما تحمله.',
    fieldsEn: [
      'What I am worried about',
      'Is it a problem I can act on today?',
      'If yes, the one next step',
      'If no, what I will do instead of carrying it',
    ],
    fieldsAr: [
      'ما أقلق منه',
      'هل هي مشكلة أستطيع التصرف فيها اليوم؟',
      'إن كان نعم، الخطوة التالية الواحدة',
      'إن كان لا، ماذا سأفعل بدل أن أحملها',
    ],
    examplesEn: [
      'I keep thinking about the bill.',
      'Tap Yes or No below.',
      'I will call the office tomorrow morning.',
      'I will make tea and walk for 10 minutes.',
    ],
    examplesAr: [
      'أفكر في الفاتورة طوال الوقت.',
      'اضغط نعم أو لا في الأسفل.',
      'سأتصل بالمكتب غدًا صباحًا.',
      'سأصنع شايًا وأمشي 10 دقائق.',
    ],
  ),
  WrittenExercise(
    id: 'panic_log',
    titleEn: 'Panic log',
    titleAr: 'سجل الهلع',
    subEn: 'A record turns a terrifying hour into a pattern you can read.',
    subAr: 'السجل يحوّل ساعة مرعبة إلى نمط يمكنك قراءته.',
    fieldsEn: [
      'Where I was and what I was doing',
      'The first body sensation I noticed',
      'The thought that came with it',
      'How long it lasted, in minutes',
      'What I did that helped',
    ],
    fieldsAr: [
      'أين كنت وماذا كنت أفعل',
      'أول إحساس جسدي لاحظته',
      'الفكرة التي جاءت معه',
      'كم استمر، بالدقائق',
      'ما فعلته وساعد',
    ],
    examplesEn: [
      'At my desk at work.',
      'My chest felt tight.',
      'I thought I would faint.',
      'About 7 minutes.',
      'Slow breathing and staying seated.',
    ],
    examplesAr: [
      'على مكتبي في العمل.',
      'شعرت بضيق في صدري.',
      'ظننت أنني سأغمى عليّ.',
      'حوالي 7 دقائق.',
      'تنفس بطيء والبقاء جالسًا.',
    ],
  ),
  WrittenExercise(
    id: 'ladder_step',
    titleEn: 'One step on the ladder',
    titleAr: 'خطوة على السلّم',
    subEn: 'The thing you avoid, broken into the smallest step you can take.',
    subAr: 'الشيء الذي تتجنبه، مقسّمًا إلى أصغر خطوة تستطيع أخذها.',
    fieldsEn: [
      'The situation I avoid',
      'The smallest version of it',
      'What I predict will happen (0-10 how bad)',
      'What actually happened',
      'What I learned for the next step',
    ],
    fieldsAr: [
      'الموقف الذي أتجنبه',
      'أصغر نسخة منه',
      'ما أتوقع أن يحدث (مدى السوء من 0 إلى 10)',
      'ما حدث فعلًا',
      'ما تعلمته للخطوة التالية',
    ],
    examplesEn: [
      'Going to a busy market.',
      'Walk to the market door and back.',
      'Tap a number below, like 6.',
      'I felt tense, but I stayed 5 minutes.',
      'The door step is easier than I feared.',
    ],
    examplesAr: [
      'الذهاب إلى سوق مزدحم.',
      'المشي إلى باب السوق والعودة.',
      'اضغط رقمًا في الأسفل، مثل 6.',
      'شعرت بتوتر، لكنني بقيت 5 دقائق.',
      'خطوة الباب أسهل مما خفت.',
    ],
  ),
  WrittenExercise(
    id: 'body_scan',
    titleEn: 'Body scan',
    titleAr: 'مسح الجسم',
    subEn: 'Five minutes down the body, from the head to the feet.',
    subAr: 'خمس دقائق تنزل في الجسم، من الرأس إلى القدمين.',
    fieldsEn: [
      'Where the tension starts',
      'What it feels like there',
      'What changed when you breathed out longer',
      'What it is like at the end',
    ],
    fieldsAr: [
      'من أين يبدأ الشد',
      'كيف يحس هناك',
      'ما تغير حين أطلت الزفير',
      'كيف هو في النهاية',
    ],
    examplesEn: [
      'My shoulders.',
      'Tight and heavy.',
      'They dropped a little.',
      'Softer than at the start.',
    ],
    examplesAr: [
      'كتفاي.',
      'مشدودان وثقيلان.',
      'نزلا قليلًا.',
      'أخف مما كانا في البداية.',
    ],
  ),
  WrittenExercise(
    id: 'safety_audit',
    titleEn: 'Safety behaviors',
    titleAr: 'سلوكيات الأمان',
    subEn: 'Notice habits you use for reassurance. Keep medication and any needed safety or accessibility support.',
    subAr: 'لاحظ العادات التي تلجأ إليها كي تطمئن. لا تتخلَّ عن دوائك أو أي وسيلة أمان أو مساعدة تحتاج إليها.',
    fieldsEn: [
      'The situation I avoid',
      'What I do to feel safe in it',
      'What I would do without that',
      'One optional habit I could set aside in a safe situation',
      'What happened when I dropped it',
    ],
    fieldsAr: [
      'الموقف الذي أتجنبه',
      'ما أفعله لأشعر بالأمان فيه',
      'ما سأفعله بدونه',
      'عادة اختيارية واحدة يمكنني تركها في موقف آمن',
      'ما حدث حين تركته',
    ],
    examplesEn: [
      'Riding the bus.',
      'I keep checking my pulse.',
      'I would look out of the window.',
      'Checking my pulse only once.',
      'Nothing bad happened.',
    ],
    examplesAr: [
      'ركوب الباص.',
      'أتحقق من نبضي باستمرار.',
      'سأنظر من النافذة.',
      'التحقق من نبضي مرة واحدة فقط.',
      'لم يحدث شيء سيئ.',
    ],
  ),
  WrittenExercise(
    id: 'values_compass',
    titleEn: 'Values compass',
    titleAr: 'بوصلة القيم',
    subEn: 'The direction you would walk in if the fear did not vote.',
    subAr: 'الاتجاه الذي تمشي فيه لو لم يكن للخوف صوت.',
    fieldsEn: [
      'The direction I care about',
      'What I did last month that went that way',
      'What I avoided',
      'One act this week, in that direction',
    ],
    fieldsAr: [
      'الاتجاه الذي يهمني',
      'ما فعلته الشهر الماضي وسار في ذلك الاتجاه',
      'ما تجنبته',
      'فعل واحد هذا الأسبوع في ذلك الاتجاه',
    ],
    examplesEn: [
      'Being close to my family.',
      'I called my brother twice.',
      'I avoided the family dinner.',
      'Visit my mother on Friday.',
    ],
    examplesAr: [
      'القرب من عائلتي.',
      'اتصلت بأخي مرتين.',
      'تجنبت عشاء العائلة.',
      'زيارة أمي يوم الجمعة.',
    ],
  ),
  WrittenExercise(
    id: 'worry_experiment',
    titleEn: 'Uncertainty experiment',
    titleAr: 'تجربة اللايقين',
    subEn: 'Try leaving a low-stakes question unanswered. Do not skip real safety checks.',
    subAr: 'جرّب ترك سؤال بسيط بلا جواب. لا تتجاوز أي إجراء ضروري للسلامة.',
    fieldsEn: [
      'The thing I want to know for sure',
      'What I usually do to find out',
      'What I left unknown instead',
      'What actually happened',
      'What I learned about the not knowing',
    ],
    fieldsAr: [
      'الشيء الذي أريد معرفته بيقين',
      'ما أفعله عادة لأعرفه',
      'ما تركته مجهولًا بدلًا من ذلك',
      'ما حدث فعلًا',
      'ما تعلمته عن عدم المعرفة',
    ],
    examplesEn: [
      'Whether my friend is upset with me.',
      'I send many messages asking.',
      'I waited until the next day.',
      'She replied normally.',
      'Waiting was hard, and it was fine.',
    ],
    examplesAr: [
      'هل صديقتي غاضبة مني؟',
      'أرسل رسائل كثيرة للاطمئنان.',
      'انتظرت حتى اليوم التالي.',
      'ردّت بشكل عادي.',
      'الانتظار كان صعبًا، وكان كل شيء بخير.',
    ],
  ),
  WrittenExercise(
    id: 'problem_plan',
    titleEn: 'Make a small plan',
    titleAr: 'ضع خطة بسيطة',
    subEn: 'Take one concern you can act on and give it a next step.',
    subAr: 'اختر أمرًا يقلقك وتستطيع التصرف فيه، وحدّد خطوتك التالية.',
    fieldsEn: [
      'One fact I can check',
      'One action I can take',
      'When I will do it',
      'What I will leave until I know more',
    ],
    fieldsAr: [
      'معلومة واحدة أستطيع التحقق منها',
      'خطوة واحدة أستطيع اتخاذها',
      'متى سأتخذها؟',
      'ما الذي سأتركه إلى أن أعرف المزيد؟',
    ],
    examplesEn: [
      'The appointment date on the letter.',
      'Call to confirm the date.',
      'Tomorrow at 9 in the morning.',
      'The cost, until they tell me.',
    ],
    examplesAr: [
      'تاريخ الموعد في الرسالة.',
      'الاتصال لتأكيد التاريخ.',
      'غدًا في الساعة 9 صباحًا.',
      'التكلفة، حتى يخبروني بها.',
    ],
  ),
  WrittenExercise(
    id: 'support_message',
    titleEn: 'Ask for support',
    titleAr: 'اطلب الدعم',
    subEn: 'Plan what to say to someone you trust. Nothing is sent.',
    subAr: 'حضّر ما تريد قوله لشخص تثق به. لن يرسل التطبيق شيئًا.',
    fieldsEn: [
      'Who I trust with this',
      'One sentence about what has been hard',
      'One specific thing I could ask them for',
      'When and how I want to reach out',
    ],
    fieldsAr: [
      'مع من أرتاح إلى الحديث عن هذا؟',
      'جملة واحدة عمّا كان صعبًا',
      'طلب واحد واضح يمكنني أن أطلبه منه',
      'متى وكيف أريد التواصل معه؟',
    ],
    examplesEn: [
      'My sister.',
      'Nights have been hard for me.',
      'Please sit with me on Friday evening.',
      'I will message her tonight.',
    ],
    examplesAr: [
      'أختي.',
      'الليالي صارت صعبة عليّ.',
      'اجلسي معي مساء الجمعة من فضلك.',
      'سأراسلها الليلة.',
    ],
  ),
  WrittenExercise(
    id: 'appointment_note',
    titleEn: 'Prepare for an appointment',
    titleAr: 'استعدّ لموعدك مع المختص',
    subEn: 'Make a note for a routine visit. Seek urgent help when needed.',
    subAr: 'اكتب ملاحظة لموعد عادي. اطلب مساعدة عاجلة عند الحاجة.',
    fieldsEn: [
      'One recent example, and when it happened',
      'How often it has happened',
      'One thing in daily life it has made harder',
      'One question I want to ask',
    ],
    fieldsAr: [
      'مثال حديث واحد، ومتى حدث؟',
      'كم مرة حدث ذلك؟',
      'أمر يومي واحد صار أصعب بسببه',
      'سؤال واحد أريد أن أطرحه',
    ],
    examplesEn: [
      'Panic at the market last Tuesday.',
      'About 2 times a week.',
      'Shopping alone is harder now.',
      'What can help me sleep better?',
    ],
    examplesAr: [
      'نوبة هلع في السوق يوم الثلاثاء الماضي.',
      'حوالي مرتين في الأسبوع.',
      'التسوق وحدي صار أصعب الآن.',
      'ما الذي يساعدني على النوم أفضل؟',
    ],
  ),
];
