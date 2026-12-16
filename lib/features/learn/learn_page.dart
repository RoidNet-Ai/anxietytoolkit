import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/rewarded_ad.dart';
import '../../core/billing/billing.dart';
import '../../core/billing/gating.dart';
import '../../core/data/lessons.dart';
import '../../core/data/counts.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// The programme, in order, with the gate drawn where it actually is.
class LearnPage extends ConsumerWidget {
  const LearnPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(toolkitProvider);
    final billing = ref.watch(billingProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final open = unlockedLessonsFor(lessonCount,
        pro: billing.pro, rewardedExtra: state.rewardedExtra);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('learnTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(context.tr('learnSub', copyCounts),
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            context.tr('learnFree', {
              'a': '${open > lessonCount ? lessonCount : open}',
              'b': '$lessonCount',
            }),
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 14),
          for (final stage in stages) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ar ? stage.titleAr : stage.titleEn,
                      style: theme.textTheme.titleLarge),
                  Text(ar ? stage.subAr : stage.subEn,
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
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
            const SizedBox(height: 8),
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
            Text(context.tr('lessonLocked'),
                style: theme.textTheme.titleLarge),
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
            const SizedBox(height: 10),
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
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: unlocked
            ? () => context.push('/lesson', extra: lesson.index)
            : onLocked,
        leading: CircleAvatar(
          backgroundColor: read
              ? theme.colorScheme.primary
              : theme.colorScheme.primary.withValues(alpha: 0.14),
          foregroundColor:
              read ? theme.colorScheme.onPrimary : theme.colorScheme.primary,
          child: read
              ? const Icon(Icons.check, size: 20)
              : Text(context.d('${lesson.index}')),
        ),
        title: Text(lesson.title(arabic), style: theme.textTheme.titleMedium),
        subtitle: Text(
          context.tr('lessonNumber', {'n': '${lesson.index}'}),
          style: theme.textTheme.bodyMedium,
        ),
        trailing: unlocked
            ? const Icon(Icons.chevron_right)
            : const Icon(Icons.lock_outline),
      ),
    );
  }
}
