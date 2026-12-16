import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/illustration.dart';
import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';

/// Now: a picture of the day, the four things a person actually needs at the
/// bad moment, the daily check-in, and the next lesson. No dashboard, no score.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final state = ref.watch(toolkitProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final today = dayKey(DateTime.now());
    final next = _nextLesson(state.readLessons);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appName')),
        actions: [
          IconButton(
            tooltip: context.tr('patternOpen'),
            icon: const Icon(Icons.insights_rounded),
            onPressed: () => context.push('/pattern'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          PageHeader(
            kicker: context.tr('nowKicker'),
            title: context.tr('nowTitle'),
          ),
          const SizedBox(height: 14),
          // The picture the whole app is about: a person sitting, the breath
          // drawn as rings, and the day in front of them.
          Container(
            height: 186,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: p.line),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [p.card, p.cardDeep],
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const PaperGrain(spacing: 18, opacity: 0.06),
                Illustration(scene: Scene.hero, height: 186),
                PositionedDirectional(
                  start: 16,
                  end: 16,
                  bottom: 14,
                  child: _HeroBadge(label: context.tr('checkInBody')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PictureRow(
            scene: Scene.breathe,
            title: context.tr('needCalm'),
            subtitle: context.tr('needCalmSub'),
            onTap: () => context.go('/breathe'),
          ),
          const SizedBox(height: 10),
          PictureRow(
            scene: Scene.grounding,
            title: context.tr('needGround'),
            subtitle: context.tr('needGroundSub'),
            onTap: () => context.push('/grounding'),
          ),
          const SizedBox(height: 10),
          PictureRow(
            scene: Scene.thoughtRecord,
            title: context.tr('needThink'),
            subtitle: context.tr('needThinkSub'),
            onTap: () => context.push('/exercise', extra: 'thought_record'),
          ),
          const SizedBox(height: 10),
          PictureRow(
            scene: Scene.panicLog,
            title: context.tr('needLog'),
            subtitle: context.tr('needLogSub'),
            onTap: () => context.push('/exercise', extra: 'panic_log'),
          ),
          const SizedBox(height: 20),
          _CheckIn(state: state, today: today),
          const SizedBox(height: 16),
          if (next != null) _TodayLesson(lesson: next, arabic: ar),
          const SizedBox(height: 14),
          Text(
            context.tr('progress', {
              'a': context.d('${state.readLessons.length}'),
              'b': context.d('$lessonCount'),
            }),
            style: theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft),
          ),
        ],
      ),
    );
  }

  static Lesson? _nextLesson(List<int> read) {
    for (final lesson in lessons) {
      if (!read.contains(lesson.index)) return lesson;
    }
    return null;
  }
}

/// A label that sits on the hero picture. It owns its width, so a long string
/// in either language ellipsises instead of pushing the row apart.
class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: p.plumSoft.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wb_sunny_outlined, size: 15, color: p.plum),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: p.plum,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckIn extends ConsumerWidget {
  const _CheckIn({required this.state, required this.today});

  final ToolkitState state;
  final String today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final done = state.checkedInToday(today);
    return PaperCard(
      tinted: true,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SceneChip(scene: Scene.calendar, size: Size(84, 68)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('checkInTitle'),
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      context.tr('checkInBody'),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: p.inkSoft),
                    ),
                  ],
                ),
              ),
              // The pill counts days, so it says days: a bare 14 beside a sun
              // leaves the reader to guess what is being counted.
              Pill(
                label: context.plural('days', state.panicFreeDays),
                icon: Icons.wb_sunny_outlined,
                solid: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (done)
            Row(
              children: [
                Icon(Icons.check_circle_rounded, color: p.plum, size: 20),
                const SizedBox(width: 8),
                Text(context.tr('checkInDone'),
                    style: theme.textTheme.bodyLarge),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => ref
                        .read(toolkitProvider.notifier)
                        .checkIn(panicFree: true),
                    child: Text(context.tr('checkInFree')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => ref
                        .read(toolkitProvider.notifier)
                        .checkIn(panicFree: false),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 62),
                      side: BorderSide(color: p.plum, width: 1.6),
                      foregroundColor: p.plum,
                      shape: const StadiumBorder(),
                      textStyle: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    child: Text(context.tr('checkInPanic')),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TodayLesson extends StatelessWidget {
  const _TodayLesson({required this.lesson, required this.arabic});

  final Lesson lesson;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final stage = stages[lesson.stage - 1];
    return PaperCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push('/lesson', extra: lesson.index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: Container(
              color: p.cardDeep,
              height: 128,
              child: Illustration(
                  scene: sceneForStage(lesson.stage), height: 128),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('todayLesson')} · '
                  '${context.d('${lesson.index}')}/${context.d('$lessonCount')}',
                  style: context.kickerStyle,
                ),
                const SizedBox(height: 6),
                Text(lesson.title(arabic), style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  arabic ? stage.titleAr : stage.titleEn,
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        context.push('/lesson', extra: lesson.index),
                    child: Text(context.tr('openLesson')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
