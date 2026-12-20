import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/pattern.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/entry_actions.dart';
import '../../core/widgets/plate.dart';

/// The record read back: how often panic was logged, how long it lasted, how
/// far up the ladder the person has got, and what they have practised. Every
/// number is counted from what they wrote.
class PatternPage extends ConsumerWidget {
  const PatternPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(toolkitProvider);
    final now = DateTime.now();
    final panic = state.entriesFor('panic_log');
    final ladder = state.entriesFor('ladder_step');
    final months = countsByMonth(panic, now: now);
    final peak = months.values.fold<int>(1, (a, b) => b > a ? b : a);
    final average = averageOfField(panic, 3);
    final predicted = latestOfField(ladder, 2);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('patternTitle'))),
      body: plateBody(
        context,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(context.tr('patternSub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          const GuideCard(
            id: 'pattern',
            titleKey: 'guidePatternTitle',
            bodyKey: 'guidePatternBody',
          ),
          if (state.entries.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(context.tr('patternEmpty'),
                    style: theme.textTheme.bodyLarge),
              ),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('patternPanic'),
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    _row(context, 'patternPanicCount',
                        context.d('${panic.length}')),
                    _row(context, 'patternLast30',
                        context.d('${entriesInLastDays(panic, now: now)}')),
                    if (average != null)
                      _row(context, 'patternAverage', context.d('$average')),
                    const SizedBox(height: 14),
                    Text(context.tr('patternMonths'),
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 104,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final entry in months.entries)
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      context.d('${entry.value}'),
                                      style: theme.textTheme.labelSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Container(
                                      height: 4 + 54 * (entry.value / peak),
                                      decoration: BoxDecoration(
                                        color: entry.value == 0
                                            ? theme.colorScheme.primaryContainer
                                            : theme.colorScheme.primary,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                                top: Radius.circular(4)),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      entry.key.substring(5),
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('patternLadder'),
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    _row(context, 'patternSteps',
                        context.d('${ladder.length}')),
                    if (predicted != null)
                      _row(context, 'patternPredicted',
                          context.d('$predicted')),
                    const SizedBox(height: 12),
                    Text(context.tr('patternBreathe'),
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    _row(context, 'patternSessions',
                        context.d('${state.breathingSessions}')),
                    _row(context, 'patternMinutes',
                        context.d('${state.breathingSeconds ~/ 60}')),
                    const SizedBox(height: 12),
                    _row(context, 'patternLessons',
                        context.d('${state.readLessons.length}')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.tonal(
              onPressed: () => context.go('/tools'),
              child: Text(context.tr('toolsTitle')),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String key, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(context.tr(key), style: theme.textTheme.bodyMedium)),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
