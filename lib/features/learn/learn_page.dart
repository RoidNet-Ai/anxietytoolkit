import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/rewarded_ad.dart';
import '../../core/art/illustration.dart';
import '../../core/billing/billing.dart';
import '../../core/billing/gating.dart';
import '../../core/data/counts.dart';
import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';

/// The programme, in order, with a picture at the head of each stage and the
/// gate drawn where it actually is.
class LearnPage extends ConsumerWidget {
  const LearnPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final state = ref.watch(toolkitProvider);
    final billing = ref.watch(billingProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final open = unlockedLessonsFor(lessonCount,
        pro: billing.pro, rewardedExtra: state.rewardedExtra);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('learnTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            context.tr('learnSub', copyCounts),
            style: theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                label: context.tr('learnFree', {
                  'a': context.d('${open > lessonCount ? lessonCount : open}'),
                  'b': context.d('$lessonCount'),
                }),
                icon: Icons.lock_open_rounded,
              ),
              Pill(
                label: context.tr('progress', {
                  'a': context.d('${state.readLessons.length}'),
                  'b': context.d('$lessonCount'),
                }),
                icon: Icons.menu_book_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final stage in stages) ...[
            _StageHead(
              stage: stage,
              arabic: ar,
              read: lessons
                  .where((l) =>
                      l.stage == stage.number &&
                      state.readLessons.contains(l.index))
                  .length,
              total: lessons.where((l) => l.stage == stage.number).length,
            ),
            const SizedBox(height: 10),
            for (final lesson in lessons.where((l) => l.stage == stage.number))
              _LessonRow(
                lesson: lesson,
                unlocked: isLessonUnlocked(lesson.index - 1, lessonCount,
                    pro: billing.pro,
                    rewardedExtra: state.rewardedExtra),
                read: state.readLessons.contains(lesson.index),
                arabic: ar,
                onLocked: () => _showUnlock(context, ref),
              ),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }

  Future<void> _showUnlock(BuildContext context, WidgetRef ref) async {
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ScenePanel(scene: Scene.openDoor, height: 130),
            const SizedBox(height: 14),
            Text(context.tr('lessonLocked'), style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(context.tr('lessonLockedBody'),
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () async {
                final earned = await ref.read(rewardedAdRunnerProvider)();
                if (earned) {
                  await ref.read(toolkitProvider.notifier).addRewardedLesson();
                }
                if (sheetContext.mounted) Navigator.pop(sheetContext);
              },
              child: Text(context.tr('lessonUnlockAd')),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                Navigator.pop(sheetContext);
                context.push('/paywall');
              },
              child: Text(context.tr('lessonUnlockPro')),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageHead extends StatelessWidget {
  const _StageHead({
    required this.stage,
    required this.arabic,
    required this.read,
    required this.total,
  });

  final Stage stage;
  final bool arabic;
  final int read;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return Row(
      children: [
        SceneChip(scene: sceneForStage(stage.number), size: const Size(64, 64)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('stageNumber', {'n': context.d('${stage.number}')}),
                style: context.kickerStyle,
              ),
              const SizedBox(height: 2),
              Text(arabic ? stage.titleAr : stage.titleEn,
                  style: theme.textTheme.titleMedium),
              Text(
                arabic ? stage.subAr : stage.subEn,
                style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${context.d('$read')}/${context.d('$total')}',
          style: theme.textTheme.titleSmall?.copyWith(color: p.plum),
        ),
      ],
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.unlocked,
    required this.read,
    required this.arabic,
    required this.onLocked,
  });

  final Lesson lesson;
  final bool unlocked;
  final bool read;
  final bool arabic;
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final radius = BorderRadius.circular(20);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: read ? p.cardDeep : p.card,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: unlocked
              ? () => context.push('/lesson', extra: lesson.index)
              : onLocked,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: p.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: read ? p.plum : p.plumSoft.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: read
                      ? Icon(Icons.check_rounded, size: 20, color: p.paper)
                      : Text(
                          context.d('${lesson.index}'),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: p.plum,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(lesson.title(arabic),
                      style: theme.textTheme.titleSmall),
                ),
                const SizedBox(width: 8),
                Icon(
                  unlocked ? Icons.arrow_forward_ios_rounded : Icons.lock_rounded,
                  size: unlocked ? 14 : 17,
                  color: unlocked ? p.plum : p.inkSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
