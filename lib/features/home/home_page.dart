import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/illustration.dart';
import '../../core/billing/billing.dart';
import '../../core/billing/gating.dart';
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
    final billing = ref.watch(billingProvider);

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
          const _PanicEntry(),
          const SizedBox(height: 12),
          const _GroundingEntry(),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.push('/disclaimer'),
              child: Text(context.tr('careLink')),
            ),
          ),
          const SizedBox(height: 4),
          PictureRow(
            scene: Scene.breathe,
            title: context.tr('needCalm'),
            subtitle: context.tr('needCalmSub'),
            onTap: () => context.go('/breathe'),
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
          if (next != null)
            _TodayLesson(
              lesson: next,
              arabic: ar,
              unlocked: isLessonUnlocked(next,
                  pro: billing.pro,
                  rewardedUnlocked: state.rewardedUnlockedLessons),
            ),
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

/// Panic now: one big button, first on the screen, starting the guided
/// breathing-then-grounding sequence with no choices to make.
class _PanicEntry extends StatelessWidget {
  const _PanicEntry();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return Material(
      color: p.plum,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/panic'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.apricotSoft,
                ),
                child: Icon(Icons.spa_rounded, size: 30, color: p.plum),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('panicNowButton'),
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: p.paper),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('panicNowSub'),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: p.paper),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 18, color: p.paper),
            ],
          ),
        ),
      ),
    );
  }
}

/// The practice starts here: one short invitation and one clear action.
class _GroundingEntry extends StatelessWidget {
  const _GroundingEntry();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return Material(
      color: p.plumSoft,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: p.cardDeep),
            child: const ClipRect(
              child: Illustration(scene: Scene.grounding, height: 168),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('groundHeroTitle'), style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(context.tr('needGroundSub'), style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.push('/grounding'),
                    child: Text(context.tr('groundHeroButton'), textAlign: TextAlign.center),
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
            ],
          ),
          const SizedBox(height: 10),
          // The pill counts days, so it says days: a bare 14 beside a sun
          // leaves the reader to guess what is being counted. It sits on
          // its own line so large text never squeezes the words beside it.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Pill(
              label:
                  '${context.tr('panicFreeDays')}: ${context.plural('days', state.panicFreeDays)}',
              icon: Icons.wb_sunny_outlined,
              solid: true,
            ),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  onPressed: () => ref
                      .read(toolkitProvider.notifier)
                      .checkIn(panicFree: true),
                  child: Text(context.tr('checkInFree'),
                      textAlign: TextAlign.center),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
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
                  child: Text(context.tr('checkInPanic'),
                      textAlign: TextAlign.center),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TodayLesson extends StatelessWidget {
  const _TodayLesson(
      {required this.lesson, required this.arabic, required this.unlocked});

  final Lesson lesson;
  final bool arabic;
  final bool unlocked;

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
                if (!unlocked) ...[
                  Row(
                    children: [
                      Icon(Icons.lock_rounded, size: 18, color: p.plum),
                      const SizedBox(width: 6),
                      Text(context.tr('lessonLockedTitle'),
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: p.plum)),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        context.push('/lesson', extra: lesson.index),
                    child: Text(
                        context
                            .tr(unlocked ? 'openLesson' : 'lessonUnlockAd'),
                        textAlign: TextAlign.center),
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
