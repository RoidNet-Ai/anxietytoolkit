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

  String name(bool ar) => ar ? nameAr : nameEn;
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
        'The one to use in the middle of it: in for four, out for six, no holds. A longer exhale is what settles the heart rate.',
    noteAr:
        'التمرين الذي تستخدمه في وسط الأمر: شهيق أربع، وزفير ست، بلا حبس. الزفير الأطول هو ما يهدّئ النبض.',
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
    id: 'sigh',
    nameEn: 'Physiological sigh',
    nameAr: 'التنفس المتنهد',
    noteEn:
        'Two inhales through the nose, one long exhale through the mouth. The fastest way down from a spike.',
    noteAr:
        'شهيقان من الأنف وزفير طويل من الفم. أسرع طريق للنزول من ذروة القلق.',
    inhale: 3,
    holdIn: 1,
    exhale: 7,
    holdOut: 0,
    cycles: 6,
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
class GroundingStep {
  const GroundingStep(this.count, this.en, this.ar);
  final int count;
  final String en;
  final String ar;
}

const List<GroundingStep> groundingSteps = [
  GroundingStep(5, 'Things you can see', 'أشياء تراها'),
  GroundingStep(4, 'Things you can touch', 'أشياء تلمسها'),
  GroundingStep(3, 'Things you can hear', 'أصوات تسمعها'),
  GroundingStep(2, 'Things you can smell', 'روائح تشمّها'),
  GroundingStep(1, 'Thing you can taste', 'طعم تتذوقه'),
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
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String subEn;
  final String subAr;
  final List<String> fieldsEn;
  final List<String> fieldsAr;

  String title(bool ar) => ar ? titleAr : titleEn;
  String sub(bool ar) => ar ? subAr : subEn;
  List<String> fields(bool ar) => ar ? fieldsAr : fieldsEn;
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
      'الشعور، وشدته (0-10)',
      'ما يدعم الفكرة',
      'ما يعارضها',
      'جملة أعدل',
      'ما شدة الشعور الآن (0-10)',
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
      'ما أتوقع أن يحدث (0-10 مدى السوء)',
      'ما حدث فعلًا',
      'ما تعلمته للخطوة التالية',
    ],
  ),
];
