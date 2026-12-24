import '../l10n/bidi.dart';
import 'lessons_applied.dart';
import 'lessons_deep.dart';
import 'lessons_deep2.dart';
import 'lessons_deep3.dart';
import 'lessons_deep4.dart';
import 'lessons_deep5.dart';
import 'lessons_deep6.dart';
import 'lessons_deep7.dart';
import 'lessons_deep8.dart';
import 'lessons_deep9.dart';
import 'lessons_extra.dart';

/// The program: Core lessons and real-life examples in eight stages.
/// Each lesson says one thing to understand and one thing to do today, because
/// understanding alone does not move anxiety.
class Lesson {
  const Lesson({
    required this.index,
    required this.stage,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.actionEn,
    required this.actionAr,
  });

  final int index;
  final int stage;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final String actionEn;
  final String actionAr;

  String title(bool ar) => ar ? titleAr : titleEn;
  String body(bool ar) => ar ? bidiNumbers(bodyAr) : bodyEn;
  String action(bool ar) => ar ? bidiNumbers(actionAr) : actionEn;
}

int get lessonCount => lessons.length;

class Stage {
  const Stage(this.number, this.titleEn, this.titleAr, this.subEn, this.subAr);
  final int number;
  final String titleEn;
  final String titleAr;
  final String subEn;
  final String subAr;
}

const List<Stage> stages = [
  Stage(1, 'What anxiety is doing', 'ما يفعله القلق',
      'The alarm, the body, and the loop', 'الإنذار والجسم والحلقة'),
  Stage(2, 'The body first', 'الجسم أولًا',
      'Breath, grounding, sleep, caffeine, movement',
      'التنفس والتأريض والنوم والكافيين والحركة'),
  Stage(3, 'The thoughts', 'الأفكار',
      'Records, predictions, worry time, attention',
      'السجلات والتوقعات وموعد القلق والانتباه'),
  Stage(4, 'The mind\'s habits', 'عادات الذهن',
      'Uncertainty, perfection, control, comparison',
      'اللايقين والكمال والسيطرة والمقارنة'),
  Stage(5, 'Doing the things', 'فعل الأشياء',
      'Avoidance, the ladder, safety behaviors',
      'التجنب والسلّم وسلوكيات الأمان'),
  Stage(6, 'Panic itself', 'الهلع نفسه',
      'Body signals, getting help, and finding your footing',
      'إشارات الجسم وطلب المساعدة واستعادة التوازن'),
  Stage(7, 'Patterns that keep it going', 'أنماط تُبقيه',
      'Sleep, work, people, health, drink, money',
      'النوم والعمل والناس والصحة والشراب والمال'),
  Stage(8, 'Living with it', 'العيش معه',
      'Values, setbacks, relapse plan, help',
      'القيم والانتكاسات وخطة الوقاية والمساعدة'),
];

const List<Lesson> lessonsCore = [
  Lesson(
    index: 1,
    stage: 1,
    titleEn: 'The alarm that fires without a fire',
    titleAr: 'إنذار يعمل بلا حريق',
    bodyEn:
        'Anxiety is an alarm system doing its job too well. It is supposed to fire when something is dangerous, and it does. The problem is that it also fires at emails, at a raised voice, at a thought about tomorrow.\n\nThe alarm does not know the difference between a tiger and a message from your boss. It responds to the same signal: a threat that might be coming. That is why anxiety feels so physical and so certain, and why arguing with it at the moment it fires does not work. You are not being irrational. You are being warned by something that cannot tell the difference.',
    bodyAr:
        'القلق نظام إنذار يؤدي عمله أكثر من اللازم. من المفروض أن يعمل عند وجود خطر، وهو يعمل. المشكلة أنه يعمل أيضًا عند رسالة بريد، أو صوت مرتفع، أو فكرة عن الغد.\n\nالإنذار لا يفرّق بين نمر ورسالة من مديرك. يستجيب للإشارة نفسها: تهديد قد يأتي. لهذا يبدو القلق جسديًا وواثقًا إلى هذا الحد، ولهذا لا ينفع مجادلته في لحظة انطلاقه. أنت لست غير عقلاني، بل ينبّهك شيء لا يستطيع التمييز.',
    actionEn:
        'Write down the last time the alarm fired and nothing was actually wrong. Just the facts of it.',
    actionAr:
        'اكتب آخر مرة عمل فيها الإنذار ولم يكن هناك خطر حقيقي. الحقائق فقط.',
  ),
  Lesson(
    index: 2,
    stage: 1,
    titleEn:
        'What you notice in your body',
    titleAr:
        'ما تلاحظه في جسمك',
    bodyEn:
        'Anxiety can come with a racing heart, tight muscles or a churning stomach. People do not all feel the same things, and the same person may notice different things on different days. A sensation alone does not tell you what caused it.\n\nIf you recognise a pattern that you have discussed with a clinician, you can describe it without guessing what it means: my hands are sweaty, or my shoulders feel tight. If the symptoms are new or changing, get medical advice rather than labelling them anxiety.',
    bodyAr:
        'قد يأتي القلق مع تسارع القلب أو شدّ العضلات أو اضطراب المعدة. لا يحس الجميع بالأشياء نفسها، وقد يلاحظ الشخص نفسه إحساسات مختلفة من يوم إلى آخر. ولا يكفي إحساس واحد لمعرفة سببه.\n\nإذا كان الإحساس مألوفًا وسبق أن ناقشته مع مختص، فصفه دون تخمين معناه: يداي متعرقتان، أو كتفاي مشدودتان. وإذا كانت الأعراض جديدة أو متغيرة، فاطلب نصيحة طبية بدل تسميتها قلقًا.',
    actionEn:
        'When you feel settled, write one sensation you have noticed and describe it without guessing the cause.',
    actionAr:
        'عندما تكون هادئًا، اكتب إحساسًا لاحظته، وصِفه من دون أن تخمّن سببه.',
  ),
  Lesson(
    index: 41,
    stage: 5,
    titleEn: 'Why avoidance makes it stronger',
    titleAr: 'لماذا يزيد التجنب',
    bodyEn:
        'Avoiding the thing brings relief within seconds, and that relief is the lesson. The brain records: that situation was dangerous, and leaving it worked. Next time the alarm fires faster.\n\nThis is the loop that turns a bad month into a smaller life. The way out is not courage in general; it is small, repeated exposure to the avoided thing without the escape, until the prediction fails. That is the whole of stage four, and it works because it gives the brain new evidence instead of new arguments.',
    bodyAr:
        'تجنّب الشيء يجلب راحة في ثوانٍ، وهذه الراحة هي الدرس. يسجّل الدماغ: ذلك الموقف كان خطرًا، والهروب منه نجح. وفي المرة القادمة يعمل الإنذار أسرع.\n\nهذه هي الحلقة التي تحوّل شهرًا سيئًا إلى حياة أضيق. والمخرج ليس شجاعة عامة، بل تعرّض صغير متكرر للشيء المتجنَّب دون هروب، حتى تفشل التوقعات. هذا هو كامل المرحلة الرابعة، وهو يعمل لأنه يعطي الدماغ أدلة جديدة بدل حجج جديدة.',
    actionEn:
        'Name one thing you have stopped doing because of anxiety. One only, honestly.',
    actionAr:
        'سمِّ شيئًا واحدًا توقفت عن فعله بسبب القلق. واحدًا فقط، بصدق.',
  ),
  Lesson(
    index: 3,
    stage: 1,
    titleEn: 'What this toolkit is',
    titleAr: 'ما هذه العُدّة',
    bodyEn:
        'This is a set of skills from cognitive behavioral therapy: breathing, grounding, thought records, worry time, and a graded return to the things you avoid. It is not therapy, and it does not replace a therapist or a doctor.\n\nWhat it can do is give you something to do at 3 a.m. and a structure to practice in daylight. Skills work by repetition, not by reading. One breathing practice a day and one written record when something is loud is enough to start, and it is more than most people do.',
    bodyAr:
        'هذه مجموعة مهارات من العلاج المعرفي السلوكي: التنفس والتأريض وسجل الأفكار وموعد القلق والعودة المتدرجة إلى ما تتجنبه. ليست علاجًا نفسيًا، ولا تُغني عن معالج أو طبيب.\n\nما تستطيع فعله هو أن تعطيك شيئًا تفعله في الثالثة فجرًا، وبنية تتدرّب عليها في النهار. المهارات تعمل بالتكرار لا بالقراءة. تمرين تنفس واحد يوميًا وسجل واحد حين يشتد شيء يكفيان للبدء، وهما أكثر مما يفعله معظم الناس.',
    actionEn:
        'Do the long-exhale practice once now, before you read anything else.',
    actionAr:
        'جرّب تمرين الزفير الطويل مرة الآن، قبل أن تقرأ أي شيء آخر.',
  ),
  Lesson(
    index: 11,
    stage: 2,
    titleEn: 'The long exhale',
    titleAr: 'الزفير الطويل',
    bodyEn:
        'Breathing is the one part of the alarm you can steer. A fast, shallow breath tells the body to stay ready; a slow breath with a long exhale tells it the danger has passed. The exhale is the brake, and it is why four in and six out works better than a deep breath held.\n\nIt will not stop a panic attack in its tracks, and it is not supposed to. What it does is lower the peak, shorten the tail, and give your hands something to do. Practice it when you are calm, so that at the bad moment it is a habit rather than a decision.',
    bodyAr:
        'التنفس هو الجزء الوحيد من الإنذار الذي يمكنك توجيهه. التنفس السريع السطحي يقول للجسم ابقَ مستعدًا، والتنفس البطيء مع زفير طويل يقول له إن الخطر مضى. الزفير هو الفرامل، ولهذا يعمل شهيق أربع وزفير ست أفضل من شهيق عميق محبوس.\n\nلن يوقف نوبة الهلع في منتصفها، وليس مطلوبًا منه ذلك. ما يفعله أنه يخفض القمة ويقصّر الذيل ويعطي يديك شيئًا لتفعله. تدرّب عليه وأنت هادئ، حتى يكون في اللحظة الصعبة عادة لا قرارًا.',
    actionEn:
        'Set the long-exhale practice for the same time tomorrow, and do it sitting down.',
    actionAr:
        'اجعل تمرين الزفير الطويل في الوقت نفسه غدًا، وأدّه وأنت جالس.',
  ),
  Lesson(
    index: 12,
    stage: 2,
    titleEn: 'Grounding when the mind is gone',
    titleAr: 'التأريض حين يغيب الذهن',
    bodyEn:
        'Grounding is not relaxation. It is a way back to the room when attention has gone inside and forward at the same time. Five things you see, four you can touch, three you hear, two you smell, one you taste.\n\nThe counting does the work: it occupies the part of the mind that was predicting, and it forces the senses to report. It works best before the peak, and it is still worth doing during it, even if it only takes the edge off. Say the things out loud if you can; the voice adds another channel.',
    bodyAr:
        'التأريض ليس استرخاءً. إنه طريق للعودة إلى الغرفة حين يذهب الانتباه إلى الداخل وإلى الأمام في الوقت نفسه. خمسة أشياء تراها، وأربعة تلمسها، وثلاثة تسمعها، واثنان تشمّهما، وواحد تتذوقه.\n\nالعدّ هو الذي يعمل: يشغل الجزء الذي كان يتوقع، ويجبر الحواس على الإبلاغ. وهو أفضل قبل الذروة، ويستحق المحاولة أثناءها حتى لو خفّف الحدّ فقط. قل الأشياء بصوت مسموع إن أمكن؛ فالصوت يضيف قناة أخرى.',
    actionEn:
        'Run the 5-4-3-2-1 once in a calm moment, out loud, so you know the words before you need them.',
    actionAr:
        'جرّب 5-4-3-2-1 مرة في لحظة هادئة، بصوت مسموع، حتى تعرف الكلمات قبل أن تحتاجها.',
  ),
  Lesson(
    index: 14,
    stage: 2,
    titleEn: 'Sleep and caffeine',
    titleAr: 'النوم والكافيين',
    bodyEn:
        'A short night lowers the threshold for the alarm the next day, and caffeine raises it further: it blocks the signal that tells you that you are tired, and it has a half-life of five to six hours. Two coffees after noon is enough to keep some people anxious at night.\n\nThis is not a lecture about giving up coffee. It is one experiment: for a week, keep caffeine before noon, and see what the evenings are like. If nothing changes, you have lost nothing. If something does, you have found a lever that costs nothing to pull.',
    bodyAr:
        'الليلة القصيرة تخفض عتبة الإنذار في اليوم التالي، والكافيين يرفعها أكثر: يحجب الإشارة التي تقول إنك متعب، وعمر النصف لديه خمس إلى ست ساعات. فنجانا قهوة بعد الظهر يكفيان لإبقاء بعض الناس قلقين ليلًا.\n\nهذه ليست محاضرة عن ترك القهوة، بل تجربة واحدة: لأسبوع، اجعل الكافيين قبل الظهر، وراقب كيف تصبح الأمسيات. إن لم يتغير شيء فلم تخسر شيئًا، وإن تغيّر شيء فقد وجدت ذراعًا لا تكلّفك شيئًا.',
    actionEn:
        'Pick your caffeine cutoff time for the next seven days and write it down.',
    actionAr:
        'حدّد وقت توقف الكافيين لسبعة أيام قادمة واكتبه.',
  ),
  Lesson(
    index: 15,
    stage: 2,
    titleEn: 'Movement is a brake',
    titleAr: 'الحركة فرامل',
    bodyEn:
        'The alarm prepares the body to move, and movement is how the preparation gets spent. That is why a walk after a tense morning works better than an hour of trying to relax.\n\nTwenty to thirty minutes of ordinary walking, most days, lowers the baseline. It does not need to be training, and it does not need to be pleasant at the start. The point is that the body finishes the cycle it started instead of carrying it into the evening.',
    bodyAr:
        'الإنذار يهيّئ الجسم للحركة، والحركة هي كيف تُصرَف التهيئة. لهذا تعمل المشية بعد صباح متوتر أفضل من ساعة محاولة استرخاء.\n\nعشرون إلى ثلاثون دقيقة من المشي العادي، في معظم الأيام، تخفض الخط الأساسي. لا يلزم أن يكون تدريبًا، ولا يلزم أن يكون ممتعًا في البداية. الهدف أن يكمل الجسم الدورة التي بدأها بدل أن يحملها إلى المساء.',
    actionEn:
        'Walk twenty minutes today, at any pace, with no phone in your hand.',
    actionAr:
        'امشِ عشرين دقيقة اليوم، بأي سرعة، دون هاتف في يدك.',
  ),
  Lesson(
    index: 21,
    stage: 3,
    titleEn: 'The thought is not the event',
    titleAr: 'الفكرة ليست الحدث',
    bodyEn:
        'An anxious mind does not report; it predicts, and it presents predictions in the grammar of facts. "I will fail the interview" arrives with the same certainty as "the interview is on Tuesday".\n\nThe first skill is to catch the sentence and write it down exactly. Not "I am anxious about the interview" but the actual words. A prediction written down can be tested. A feeling cannot. Most people find the sentence is shorter and more extreme than they expected once it is on paper.',
    bodyAr:
        'العقل القلق لا يبلّغ، بل يتوقع، ويعرض توقعاته بقواعد الحقائق. "سأفشل في المقابلة" تأتي بنفس يقين "المقابلة الثلاثاء".\n\nالمهارة الأولى أن تلتقط الجملة وتكتبها كما هي. لا "أنا قلق من المقابلة" بل الكلمات نفسها. التوقع المكتوب يمكن اختباره، أما الشعور فلا. ويجد معظم الناس أن الجملة أقصر وأشد مما توقعوا حين تصبح على ورق.',
    actionEn:
        'Write one prediction your mind made today, word for word, in the thought record.',
    actionAr:
        'اكتب توقعًا واحدًا صنعه ذهنك اليوم، بكلماته، في سجل الأفكار.',
  ),
  Lesson(
    index: 22,
    stage: 3,
    titleEn: 'Testing a catastrophe',
    titleAr: 'اختبار الكارثة',
    bodyEn:
        'The catastrophe is usually a chain: this happens, then that, then the worst thing. Each link is a separate prediction, and each one can be checked against what actually happened before.\n\nTwo questions do most of the work. What is the evidence, not the feeling? And if the worst happened, what would I actually do? The second matters more than people expect: anxiety treats the worst outcome as unmanageable, and naming your real response makes it finite.',
    bodyAr:
        'الكارثة عادةً سلسلة: يحدث هذا، ثم ذاك، ثم الأسوأ. كل حلقة توقع مستقل، وكل واحدة يمكن فحصها مقابل ما حدث فعلًا من قبل.\n\nسؤالان يؤديان معظم العمل: ما الدليل، لا الشعور؟ وإن حدث الأسوأ، ماذا سأفعل فعلًا؟ والثاني أهم مما يتوقع الناس: القلق يعامل الأسوأ كأنه غير قابل للاحتواء، وتسمية استجابتك الحقيقية تجعله محدودًا.',
    actionEn:
        'Take one catastrophe and write the chain, link by link, then what you would do at the end.',
    actionAr:
        'خُذ كارثة واحدة واكتب السلسلة حلقة حلقة، ثم ما ستفعله في النهاية.',
  ),
  Lesson(
    index: 24,
    stage: 3,
    titleEn: 'Give worry an appointment',
    titleAr: 'أعطِ القلق موعدًا',
    bodyEn:
        'Worry feels urgent at night because nothing competes with it. In daylight it is a task that can be scheduled: fifteen minutes, same time, with a notebook.\n\nWrite every worry down, and for each one mark whether there is an action today. The ones with an action get one next step. The ones without get a sentence about what you will do instead of carrying them. When worry arrives outside the window, the answer is honest: it is on the list, and the list has an appointment.',
    bodyAr:
        'يبدو القلق ملحًّا في الليل لأن لا شيء ينافسه. وفي النهار هو مهمة يمكن جدولتها: خمس عشرة دقيقة، في الوقت نفسه، مع دفتر.\n\nاكتب كل قلق، وحدّد لكل واحد إن كان هناك إجراء اليوم. ما له إجراء يأخذ خطوة تالية واحدة، وما ليس له إجراء يأخذ جملة عمّا ستفعله بدل حمله. وحين يأتي القلق خارج النافذة، يكون الجواب صادقًا: هو في القائمة، وللقائمة موعد.',
    actionEn:
        'Set the worry window for 6 p.m. today and keep it for a week, even on good days.',
    actionAr:
        'اجعل موعد القلق في السادسة مساءً اليوم، والتزم به أسبوعًا، حتى في الأيام الجيدة.',
  ),
  Lesson(
    index: 31,
    stage: 4,
    titleEn: 'The voice that says should',
    titleAr: 'الصوت الذي يقول يجب',
    bodyEn:
        'A lot of anxiety is not about danger at all; it is about a rule you are failing. I should be further along. I should not need help. I should be able to handle this.\n\nRules like these are learned early and rarely examined. The question that helps is not whether the rule is true in general, but whether you would apply it to a friend in your position. If not, it is a standard you keep only for yourself, and it is worth rewriting into something you would actually say out loud.',
    bodyAr:
        'كثير من القلق ليس عن خطر أصلًا، بل عن قاعدة تفشل فيها. يجب أن أكون أبعد مما أنا. يجب ألا أحتاج مساعدة. يجب أن أستطيع تحمّل هذا.\n\nقواعد كهذه تُتعلَّم مبكرًا ونادرًا ما تُفحص. والسؤال المفيد ليس إن كانت القاعدة صحيحة عمومًا، بل إن كنت ستطبقها على صديق في موقفك. وإن لم تفعل، فهي معيار تحتفظ به لنفسك وحدك، ويستحق أن يُعاد كتابته إلى ما كنت ستقوله بصوت مسموع.',
    actionEn:
        'Write your loudest should, then the sentence you would say to a friend who had it.',
    actionAr:
        'اكتب أعلى "يجب" عندك، ثم الجملة التي كنت ستقولها لصديق يحملها.',
  ),
  Lesson(
    index: 32,
    stage: 4,
    titleEn: 'Where attention goes',
    titleAr: 'إلى أين يذهب الانتباه',
    bodyEn:
        'Anxiety narrows attention onto the threat, and the narrowing feels like proof: if I keep noticing my heart, it must be because something is wrong with it. It is the other way round. Attention is a searchlight, and it finds what it is pointed at.\n\nThe practice is to move it deliberately and repeatedly: to the soles of the feet, to the sounds in the room, to the task in front of you. It will drift back; that is not failure, it is the repetition. Ten deliberate returns are the exercise.',
    bodyAr:
        'القلق يضيّق الانتباه على التهديد، والتضييق يبدو كدليل: إن كنت ألاحظ قلبي باستمرار فلا بد أن به شيئًا. والأمر بالعكس. الانتباه كشعاع ضوء يجد ما يُوجَّه إليه.\n\nالتدريب أن تحرّكه عمدًا ومرارًا: إلى باطن القدمين، وإلى أصوات الغرفة، وإلى المهمة أمامك. سيعود إلى مكانه، وهذا ليس فشلًا بل هو التكرار. وعشر عودات متعمدة هي التمرين.',
    actionEn:
        'Do one minute of moving attention to the feet and back, five times today.',
    actionAr:
        'حرّك انتباهك إلى القدمين وأعده، دقيقة واحدة، خمس مرات اليوم.',
  ),
  Lesson(
    index: 42,
    stage: 5,
    titleEn: 'Build the ladder',
    titleAr: 'ابنِ السلّم',
    bodyEn:
        'The way back to an avoided situation is a ladder: the feared thing at the top, and five to eight steps from it down to something almost easy. Each step should be uncomfortable but possible.\n\nThe first step is often smaller than people want it to be, and that is correct. A step you actually take teaches the brain something; a step you plan and avoid teaches it the opposite. Write the ladder down, and put a number on how much you expect to fear each step.',
    bodyAr:
        'الطريق عائدًا إلى موقف متجنَّب هو سلّم: الشيء المخيف في الأعلى، وخمس إلى ثماني درجات تحته حتى شيء شبه سهل. وكل درجة يجب أن تكون غير مريحة لكن ممكنة.\n\nالدرجة الأولى غالبًا أصغر مما يريدها الناس، وهذا صحيح. فالدرجة التي تأخذها فعلًا تعلّم الدماغ شيئًا، والدرجة التي تخطط لها وتتجنبها تعلّمه العكس. اكتب السلّم، وضع رقمًا لمقدار الخوف المتوقع في كل درجة.',
    actionEn:
        'Write the top of your ladder and the smallest step you could take this week.',
    actionAr:
        'اكتب أعلى سلّمك وأصغر درجة تستطيع أخذها هذا الأسبوع.',
  ),
  Lesson(
    index: 43,
    stage: 5,
    titleEn: 'Running a step',
    titleAr: 'تنفيذ درجة',
    bodyEn:
        'A step is run like an experiment: write the prediction and how bad you expect it (0 to 10), do the thing, stay in it until the anxiety comes down on its own, then write what actually happened.\n\nThe staying is the active ingredient. Leaving at the peak teaches the alarm that it was right. Staying ten or fifteen minutes after the peak teaches it that nothing happened. Repeat the same step until the prediction stops feeling true, then move up.',
    bodyAr:
        'تُنفَّذ الدرجة كتجربة: اكتب التوقع ومقدار السوء المتوقع (0 إلى 10)، افعل الشيء، وابقَ فيه حتى ينخفض القلق من نفسه، ثم اكتب ما حدث فعلًا.\n\nالبقاء هو المكوّن الفعّال. الخروج عند القمة يعلّم الإنذار أنه كان محقًا، والبقاء عشر أو خمس عشرة دقيقة بعد القمة يعلّمه أن شيئًا لم يحدث. أعد الدرجة نفسها حتى يتوقف التوقع عن كونه صحيحًا، ثم اصعد.',
    actionEn:
        'Run one step today, and log it in the ladder before you do anything else.',
    actionAr:
        'نفّذ درجة واحدة اليوم، وسجّلها في السلّم قبل أن تفعل أي شيء آخر.',
  ),
  Lesson(
    index: 51,
    stage: 6,
    titleEn:
        'What a panic attack can feel like',
    titleAr:
        'كيف قد تبدو نوبة الهلع؟',
    bodyEn:
        'A panic attack can feel like a sudden rush of intense fear with physical symptoms. A pounding heart, dizziness or shortness of breath can make the experience frightening. It does not follow the same clock for everyone.\n\nThese sensations can have other causes. Do not use a past panic attack to explain away a new symptom. If sudden chest pain does not go away, or you have severe trouble breathing, call your local emergency number. Ask a clinician about new or changing symptoms.',
    bodyAr:
        'قد تبدو نوبة الهلع كموجة مفاجئة من الخوف الشديد تصاحبها أعراض جسدية. وقد يجعل تسارع القلب أو الدوار أو ضيق النفس التجربة مخيفة. ولا تستمر المدة نفسها عند الجميع.\n\nقد تكون لهذه الإحساسات أسباب أخرى. لا تفترض أن عرضًا جديدًا هو هلع لأنك مررت بنوبة من قبل. إذا شعرت بألم مفاجئ في الصدر ولم يزُل، أو واجهت صعوبة شديدة في التنفس، فاتصل برقم الطوارئ المحلي. اسأل مختصًا عن الأعراض الجديدة أو المتغيّرة.',
    actionEn:
        'When you are well, find your local emergency number and save it where you can reach it quickly.',
    actionAr:
        'وأنت بخير، ابحث عن رقم الطوارئ في بلدك واحفظه في مكان تصل إليه بسرعة.',
  ),
  Lesson(
    index: 71,
    stage: 8,
    titleEn: 'Bad weeks are data',
    titleAr: 'الأسابيع السيئة بيانات',
    bodyEn:
        'There will be a week when the old patterns come back: a deadline, an illness, a piece of news. A setback is not a return to the start unless you respond to it by avoiding everything again.\n\nAfter a bad week, go back to the last step you completed, not the one you failed, and run it once. The skills come back faster the second time. If a setback lasts more than two or three weeks, treat it as information: something in your life needs attention, or the ladder was built too steeply.',
    bodyAr:
        'سيأتي أسبوع تعود فيه الأنماط القديمة: موعد نهائي، مرض، خبر. والانتكاسة لا تعني العودة إلى البداية إلا إذا قابلتها بتجنّب كل شيء من جديد.\n\nبعد أسبوع سيئ، عُد إلى آخر درجة أكملتها، لا التي فشلت فيها، ونفّذها مرة. المهارات تعود أسرع في المرة الثانية. وإن استمرت الانتكاسة أكثر من أسبوعين أو ثلاثة، فاعتبرها معلومة: شيء في حياتك يحتاج انتباهًا، أو أن السلّم بُني شديد الانحدار.',
    actionEn:
        'Write the step you would return to after a bad week, and keep it where you will see it.',
    actionAr:
        'اكتب الدرجة التي ستعود إليها بعد أسبوع سيئ، واحفظها حيث تراها.',
  ),
  Lesson(
    index: 74,
    stage: 8,
    titleEn: 'When to get help',
    titleAr: 'متى تطلب المساعدة',
    bodyEn:
        'This toolkit is for everyday anxiety and panic. Some things need a person: a therapist for CBT or EMDR, a doctor for medication, a crisis line when the thoughts turn to harming yourself.\n\nSee a professional if anxiety stops you working or leaving the house, if your mood has been low for weeks, if you are drinking or using something to cope, or if you have thoughts of ending your life. Those are not failures of effort. They are the point at which a trained person saves you months.',
    bodyAr:
        'هذه العُدّة للقلق اليومي والهلع. وبعض الأشياء تحتاج إنسانًا: معالجًا للعلاج المعرفي السلوكي أو EMDR، وطبيبًا للدواء، وخط أزمات حين تتحول الأفكار إلى إيذاء النفس.\n\nراجع مختصًا إذا منعك القلق من العمل أو الخروج من البيت، أو كان مزاجك منخفضًا منذ أسابيع، أو كنت تشرب أو تستخدم شيئًا للتكيّف، أو جاءتك أفكار بإنهاء حياتك. هذه ليست فشلًا في الجهد، بل هي النقطة التي يوفّر فيها شخص مدرّب عليك شهورًا.',
    actionEn:
        'Save one number you would call if things got bad: a person, a doctor, or a crisis line.',
    actionAr:
        'احفظ رقمًا واحدًا تتصل به إن ساءت الأمور: شخصًا أو طبيبًا أو خط أزمات.',
  ),
];

/// The whole program, in order. The three files are written separately so a
/// stage can grow without touching the others; the index is what orders them.
final List<Lesson> lessons = <Lesson>[
  ...lessonsCore,
  ...lessonsExtra,
  ...lessonsDeep,
  ...lessonsDeep2,
  ...lessonsDeep3,
  ...lessonsDeep4,
  ...lessonsDeep5,
  ...lessonsDeep6,
  ...lessonsDeep7,
  ...lessonsDeep8,
  ...lessonsDeep9,
  ...applicationLessons,
]..sort((a, b) => a.index.compareTo(b.index));
