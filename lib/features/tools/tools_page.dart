import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tools.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// The written tools, and the entries already saved. Each exercise is a small
/// fixed form, because inventing the questions at the bad moment is the hard
/// part.
class ToolsPage extends ConsumerWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(toolkitProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('toolsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(context.tr('toolsSub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          for (final exercise in writtenExercises)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(
                  switch (exercise.id) {
                    'thought_record' => Icons.edit_note,
                    'worry_window' => Icons.schedule,
                    'panic_log' => Icons.show_chart,
                    _ => Icons.stairs,
                  },
                  color: theme.colorScheme.primary,
                ),
                title: Text(exercise.title(ar),
                    style: theme.textTheme.titleMedium),
                subtitle: Text(exercise.sub(ar),
                    style: theme.textTheme.bodyMedium),
                trailing: Text(
                  context.d('${state.entriesFor(exercise.id).length}'),
                  style: theme.textTheme.titleMedium,
                ),
                onTap: () =>
                    context.push('/exercise', extra: exercise.id),
              ),
            ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(Icons.pin_drop_outlined,
                  color: theme.colorScheme.primary),
              title: Text(context.tr('groundTitle'),
                  style: theme.textTheme.titleMedium),
              subtitle: Text(context.tr('groundSub'),
                  style: theme.textTheme.bodyMedium),
              onTap: () => context.push('/grounding'),
            ),
          ),
          const SizedBox(height: 20),
          Text(context.tr('history'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (state.entries.isEmpty)
            Text(context.tr('noEntries'), style: theme.textTheme.bodyMedium)
          else
            for (final entry in state.entries.reversed)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    entry.values.isEmpty ? '' : entry.values.first,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge,
                  ),
                  subtitle: Text(context.d(entry.date),
                      style: theme.textTheme.bodyMedium),
                  trailing: IconButton(
                    tooltip: context.tr('entryDelete'),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref
                        .read(toolkitProvider.notifier)
                        .removeEntry(entry),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
