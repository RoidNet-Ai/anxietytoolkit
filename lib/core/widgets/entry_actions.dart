import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/rewarded_ad.dart';
import '../data/lessons.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// First-entry explanation for a feature that is not obvious at first sight.
/// Shown once, in simple words with one example, and reachable again from
/// Settings (How it works).
class GuideCard extends ConsumerWidget {
  const GuideCard({
    super.key,
    required this.id,
    required this.titleKey,
    required this.bodyKey,
  });

  final String id;
  final String titleKey;
  final String bodyKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = ref.watch(toolkitProvider).seenGuides.contains(id);
    if (seen) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return Card(
      color: p.plumSoft,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr(titleKey), style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(context.tr(bodyKey), style: theme.textTheme.bodyMedium),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () =>
                    ref.read(toolkitProvider.notifier).markGuideSeen(id),
                child: Text(context.tr('gotIt')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Delete confirmation that names the entry. Returns true when deleted.
Future<bool> confirmDeleteEntry(
  BuildContext context,
  WidgetRef ref,
  Entry entry,
) async {
  final name = entry.values.isEmpty || entry.values.first.trim().isEmpty
      ? context.tr('history')
      : entry.values.first.trim();
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.tr('deleteConfirmTitle')),
      content: Text(ctx.tr('deleteConfirmBody', {
        'name': name,
        'date': ctx.d(entry.date),
      })),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.tr('cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ctx.tr('delete')),
        ),
      ],
    ),
  );
  if (yes != true) return false;
  await ref.read(toolkitProvider.notifier).removeEntry(entry);
  return true;
}

/// The rewarded unlock sheet for one named locked lesson. The user is asked
/// first, loading and failure are explicit, and only an earned reward opens
/// exactly that lesson. Returns true when the lesson was opened.
Future<bool> showRewardedUnlock(
  BuildContext context,
  WidgetRef ref,
  Lesson lesson,
) async {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  final result = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isDismissible: true,
    builder: (sheetContext) => _RewardedUnlockSheet(
      lesson: lesson,
      arabic: ar,
    ),
  );
  return result ?? false;
}

class _RewardedUnlockSheet extends ConsumerStatefulWidget {
  const _RewardedUnlockSheet({required this.lesson, required this.arabic});
  final Lesson lesson;
  final bool arabic;

  @override
  ConsumerState<_RewardedUnlockSheet> createState() =>
      _RewardedUnlockSheetState();
}

class _RewardedUnlockSheetState extends ConsumerState<_RewardedUnlockSheet> {
  bool _loading = false;
  bool _failed = false;

  Future<void> _watch() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    final earned = await ref.read(rewardedAdRunnerProvider)();
    if (!mounted) return;
    if (earned) {
      await ref
          .read(toolkitProvider.notifier)
          .addRewardedLesson(widget.lesson.index);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final openedText = context.tr('adOpened');
      Navigator.pop(context, true);
      messenger.showSnackBar(SnackBar(content: Text(openedText)));
    } else {
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.tr('lessonLockedTitle'),
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            widget.lesson.title(widget.arabic),
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(context.tr('lessonLockedBody'),
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center),
          const SizedBox(height: 18),
          if (_loading) ...[
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 10),
            Text(context.tr('adLoading'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium),
          ] else ...[
            if (_failed) ...[
              Text(context.tr('adFailed'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.error)),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: _watch,
              child: Text(context.tr(
                  _failed ? 'retry' : 'lessonUnlockAd')),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
                context.push('/paywall');
              },
              child: Text(context.tr('lessonUnlockPro')),
            ),
          ],
        ],
      ),
    );
  }
}
