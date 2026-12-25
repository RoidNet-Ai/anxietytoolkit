"""This app's store sheet: its palette names, its copy, its captures.

The kit that renders it lives in RoidNet-Ai/roidnet-workflows under store-sheet.
Nothing in this file is a colour.
"""

CONFIG = {'palette': ('paper', 'cardDeep', 'plum', 'apricot', 'ink'),
 'template': {'fonts': 'nested', 'sub_gap': 18, 'phone': 'fit'},
 'captures': '{root}/fastlane/screenshots/{locale}/raw/{capture}.png',
 # the iPad set shows the same screens captured at a tablet's own size
 'tablet_captures': '{root}/fastlane/screenshots/{locale}/raw-tablet/{capture}.png',
 # the header and search art show the raw set in capture order
 'art_shots': ['01', '02', '03', '04', '05', '06', '07', '08'],
 'frames': {'en': [{'capture': '01',
                    'pill': 'WHEN IT HITS',
                    'lines': [[('Panic and worry,', False)], [('with a way through.', True)]],
                    'sub': 'Breathing, grounding, {n} lessons'},
                   {'capture': '13',
                    'pill': 'GUIDED BREATHING',
                    'lines': [[('Follow the', False)], [('breathing timer.', True)]],
                    'sub': 'See the phase and seconds left'},
                   {'capture': '16',
                    'pill': 'EXPOSURE LADDER',
                    'lines': [[('Climb it', False)], [('in steps.', True)]],
                    'sub': 'The steps you are working up to'},
                   {'capture': '03',
                    'pill': 'GROUNDING',
                    'lines': [[('Back in', False)], [('the room.', True)]],
                    'sub': '5-4-3-2-1, tap what you notice'},
                   {'capture': '04',
                    'pill': '{n} LESSONS',
                    'lines': [[('CBT skills,', False)], [('in order.', True)]],
                    'sub': 'Eight stages, one a day'},
                   {'capture': '05',
                    'pill': 'YOUR RECORD',
                    'lines': [[('Read back,', False)], [('not re-lived.', True)]],
                    'sub': 'Panic, ladder, breathing, lessons'},
                   {'capture': '06',
                    'pill': 'PANIC LOG',
                    'lines': [[('See the', False)], [('pattern.', True)]],
                    'sub': 'A record beats a memory'},
                   {'capture': '07',
                    'pill': 'SETTINGS',
                    'lines': [[('Quiet by', False)], [('default.', True)]],
                    'sub': 'On the phone, nothing synced'},
                   {'capture': '08',
                    'pill': 'YOUR TOOLKIT',
                    'lines': [[('Every practice', False)], [('in one place.', True)]],
                    'sub': '{t} written tools'},

                   {'capture': '14',
                    'pill': 'THOUGHT RECORD',
                    'lines': [[('A fairer', False)], [('sentence.', True)]],
                    'sub': 'Seven questions, and the thought has less grip'}],
            'ar': [{'capture': '01',
                    'pill': 'حين يشتدّ',
                    'lines': [[('الهلع والقلق،', False)], [('وطريق للخروج.', True)]],
                    'sub': 'تنفس وتأريض و{n} درسًا'},
                   {'capture': '13',
                    'pill': 'تنفّس موجّه',
                    'lines': [[('اتبع مؤقّت', False)], [('التنفّس.', True)]],
                    'sub': 'انظر إلى مرحلة التنفّس والثواني الباقية'},
                   {'capture': '16',
                    'pill': 'السلّم',
                    'lines': [[('اصعده', False)], [('درجة درجة.', True)]],
                    'sub': 'الدرجات التي تعمل للوصول إليها'},
                   {'capture': '03',
                    'pill': 'تأريض',
                    'lines': [[('عد إلى', False)], [('الغرفة.', True)]],
                    'sub': '5-4-3-2-1، المس ما تلاحظه'},
                   {'capture': '04',
                    'pill': '{n} درسًا',
                    'lines': [[('مهارات معرفية،', False)], [('بالترتيب.', True)]],
                    'sub': 'ثماني مراحل، درس في اليوم'},
                   {'capture': '05',
                    'pill': 'سجلك',
                    'lines': [[('مقروءًا،', False)], [('لا معاشًا.', True)]],
                    'sub': 'الهلع والسلّم والتنفّس والدروس'},
                   {'capture': '06',
                    'pill': 'سجل الهلع',
                    'lines': [[('انظر إلى', False)], [('النمط.', True)]],
                    'sub': 'السجل أفضل من الذاكرة'},
                   {'capture': '07',
                    'pill': 'الإعدادات',
                    'lines': [[('هادئ', False)], [('بطبعه.', True)]],
                    'sub': 'على الهاتف، بلا مزامنة'},
                   {'capture': '08',
                    'pill': 'عُدّتك',
                    'lines': [[('كل تمرين', False)], [('في مكان واحد.', True)]],
                    'sub': '{t} أداة مكتوبة'},

                   {'capture': '14',
                    'pill': 'سجل الأفكار',
                    'lines': [[('جملة', False)], [('أعدل.', True)]],
                    'sub': 'سبعة أسئلة، وتفقد الفكرة قبضتها'}]},
 'brand': {'en': ('Anxiety Toolkit',
                  'CBT skills for panic and worry',
                  ['{n} lessons', 'On your phone', 'EN + AR']),
           'ar': ('عدة القلق',
                  'مهارات معرفية سلوكية للهلع والقلق',
                  ['{n} درسًا', 'على هاتفك', 'عربي وإنجليزي'])},
 'search': {'en': 'breathing · grounding · thought records', 'ar': 'تنفس · تأريض · سجل أفكار'},
 'feature': {'en': 'Panic & Worry', 'ar': 'الهلع والقلق'},
 'feature_sub': {'en': '{n} CBT lessons', 'ar': '{n} درسًا'}}


# The iPad set shows eight frames instead of ten, and two of them are not the
# phone set's breathing frames. Reason: the breathing page ends at 51% of a
# tablet viewport when idle and 56% when a session runs, so both breathing
# frames left the lower half of a 3:4 plate empty in every reachable state. The
# exposure ladder fills its screen (measured 100%), so it takes the second slot,
# and the set runs eight frames, every one of them measured at 94% or more:
# home 100, ladder 100, grounding 99, lessons 100, panic log 100,
# settings 100, toolkit 100, thought record 94. The record frame (70%)
# is left out for the same reason: it kept a visible band of ground under the
# chart. Eight frames, every one measured at 94% or more.
_LADDER = {
    'en': {'capture': '16',
           'pill': 'EXPOSURE LADDER',
           'lines': [[('Climb it', False)], [('in steps.', True)]],
           'sub': 'The steps you are working up to'},
    'ar': {'capture': '16',
           'pill': 'السلّم',
           'lines': [[('اصعده', False)], [('درجة درجة.', True)]],
           'sub': 'الدرجات التي تعمل للوصول إليها'},
}

# The iPad set keeps the idle Breathe screen in slot 3, because the phone set
# gave that slot to the ladder and a plate does not need the ladder twice.
_BREATHE_IDLE = {
    'en': {'capture': '02',
           'pill': 'BREATHE',
           'lines': [[('Slow down,', False)], [('at your pace.', True)]],
           'sub': 'Follow the circle, not the clock'},
    'ar': {'capture': '02',
           'pill': 'تنفّس',
           'lines': [[('تنفّس بهدوء،', False)], [('على مهلك.', True)]],
           'sub': 'اتبع الدائرة لا الساعة'},
}

# The grounding step is the one screen the phone set shows that a plate cannot:
# eight chips and two sentences leave a 4:3 canvas mostly empty however they are
# set, and blowing the components up to fill it would ship a phone held too
# close to the face. So on iPad that slot carries a free lesson instead, which
# fills the plate and says something no other frame says: what a lesson gives
# you once you are inside one. The phone set keeps grounding as frame 04.
_LESSON = {
    'en': {'capture': '21',
           'pill': 'INSIDE A LESSON',
           'lines': [[('One skill,', False)], [('then practise.', True)]],
           'sub': 'What a lesson actually gives you'},
    'ar': {'capture': '21',
           'pill': 'داخل الدرس',
           'lines': [[('مهارة واحدة،', False)], [('ثم تمرين.', True)]],
           'sub': 'ما يقدّمه الدرس فعلًا'},
}

CONFIG['ipad_frames'] = {
    lang: [CONFIG['frames'][lang][i] for i in range(5)] + [dict(_LADDER[lang])]
    + [CONFIG['frames'][lang][i] for i in range(6, 10)]
    for lang in ('en', 'ar')
}

for _lang in ('en', 'ar'):
    CONFIG['ipad_frames'][_lang][2] = dict(_BREATHE_IDLE[_lang])
    CONFIG['ipad_frames'][_lang][3] = dict(_LESSON[_lang])


# Frame 5 shows the program page, whose list is scrolled under the app bar, so
# the first thing under the bar is the bottom half of a row of cards: the cut
# cards the store review found at the top of en-US and ar-SA frame 05. The
# capture is cropped to the paper band under that half row, so the frame opens
# on the page's own paper and a whole card. Opted in here rather than applied
# to every frame, because the other nine already open on a complete card and
# cropping them would remove an app bar nobody asked to lose.
_TOP_CROP = {'en': 186, 'ar': 'band'}
for _lang in ('en', 'ar'):
    _key = ('top_crop_px' if isinstance(_TOP_CROP[_lang], int) else 'top_crop')
    CONFIG['ipad_frames'][_lang][4] = dict(CONFIG['ipad_frames'][_lang][4],
                                           **{_key: _TOP_CROP[_lang]})
