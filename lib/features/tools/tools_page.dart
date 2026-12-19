import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/native_ad_card.dart';
import '../../core/art/illustration.dart';
import '../../core/billing/billing.dart';
import '../../core/data/tools.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/entry_actions.dart';

/// The written tools as pictures with names, then the grounding practice, then
/// the entries already saved.
class ToolsPage extends ConsumerWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final state = ref.watch(toolkitProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('toolsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            context.tr('toolsSub'),
            style: theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft),
          ),
          const SizedBox(height: 14),
          const GuideCard(
            id: 'tools',
            titleKey: 'guideToolsTitle',
            bodyKey: 'guideToolsBody',
          ),
          for (final exercise in writtenExercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ToolCard(
                exercise: exercise,
                arabic: ar,
                count: state.entriesFor(exercise.id).length,
              ),
            ),
          if (!ref.watch(billingProvider).pro) const NativeAdCard(),
          const SizedBox(height: 6),
          PictureRow(
            scene: Scene.grounding,
            title: context.tr('groundTitle'),
            subtitle: context.tr('groundSub'),
            onTap: () => context.push('/grounding'),
          ),
          const SizedBox(height: 22),
          Text(context.tr('history'), style: theme.textTheme.displaySmall),
          const SizedBox(height: 10),
          if (state.entries.isEmpty)
            PaperCard(
              tinted: true,
              child: Column(
                children: [
                  const Illustration(scene: Scene.emptyPaper, height: 130),
                  const SizedBox(height: 8),
                  Text(context.tr('noEntries'),
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: p.inkSoft)),
                ],
              ),
            )
          else
            for (final entry in state.entries.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PaperCard(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.values.isEmpty ? '' : entry.values.first,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.d(entry.date),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: p.inkSoft),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/exercise', extra: {
                          'exerciseId': entry.exerciseId,
                          'editEntryId': entry.stableId,
                        }),
                        child: Text(context.tr('edit')),
                      ),
                      TextButton(
                        onPressed: () =>
                            confirmDeleteEntry(context, ref, entry),
                        child: Text(context.tr('delete')),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.exercise,
    required this.arabic,
    required this.count,
  });

  final WrittenExercise exercise;
  final bool arabic;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return PaperCard(
      onTap: () => context.push('/exercise', extra: exercise.id),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SceneChip(
            scene: sceneForExercise(exercise.id),
            size: const Size(96, 84),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The count rides on the title line, not on the whole card:
                // a pill in the row took a third of the width from every
                // description under it, which wrapped the longer tools into
                // five short lines in English and left a one-word last line
                // in Arabic.
                Row(
                  children: [
                    Expanded(
                      child: Text(exercise.title(arabic),
                          style: theme.textTheme.titleMedium),
                    ),
                    const SizedBox(width: 8),
                    if (count > 0)
                      Pill(label: context.plural('entries', count))
                    else
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 15, color: p.plum),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  exercise.sub(arabic),
                  // Full wrap: the card grows instead of cutting a word off.
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
