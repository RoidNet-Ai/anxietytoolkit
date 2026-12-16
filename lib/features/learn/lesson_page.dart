import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/illustration.dart';
import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/step_deck.dart';

/// One lesson: a picture of the stage, the idea in steps, then the one thing to
/// do today.
class LessonPage extends ConsumerWidget {
  const LessonPage({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final lesson = lessons.firstWhere(
      (l) => l.index == index,
      orElse: () => lessons.first,
    );
    final stage = stages[lesson.stage - 1];
    final read = ref.watch(toolkitProvider).readLessons.contains(lesson.index);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('lessonNumber', {'n': context.d('${lesson.index}')})),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: p.line),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [p.card, p.cardDeep],
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The drawing is the subject of the panel, so nothing sits on
                // top of it: the stage label goes under the art.
                // The drawing fills the panel width, so its ground reaches the
                // panel edges instead of sitting in a box inside them.
                AspectRatio(
                  aspectRatio: 320 / 190,
                  child: ClipRect(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const PaperGrain(spacing: 18, opacity: 0.06),
                        Illustration(
                            scene: sceneForStage(lesson.stage), height: 152),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 14, 12),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Pill(
                      label: ar ? stage.titleAr : stage.titleEn,
                      icon: Icons.auto_stories_rounded,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(lesson.title(ar), style: theme.textTheme.displaySmall),
          const SizedBox(height: 16),
          StepDeck(
            steps: [
              for (final paragraph in lesson.body(ar).split('\n\n'))
                StepItem(text: paragraph),
              StepItem(
                label: context.tr('lessonAction'),
                text: lesson.action(ar),
              ),
            ],
            stepLabel: (a, b) => context.tr('stepOf',
                {'a': context.d('$a'), 'b': context.d('$b')}),
            backLabel: context.tr('back'),
            nextLabel: context.tr('next'),
            doneLabel: context.tr('done'),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: read
                ? null
                : () async {
                    await ref
                        .read(toolkitProvider.notifier)
                        .markLessonRead(lesson.index);
                    if (context.mounted) Navigator.pop(context);
                  },
            icon: Icon(read ? Icons.check_circle_rounded : Icons.done_rounded),
            label: Text(context.tr(read ? 'lessonRead' : 'lessonDone')),
          ),
        ],
      ),
    );
  }
}
