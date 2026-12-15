import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tools.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// One written exercise: the fixed questions, and the entries saved under it.
class ExercisePage extends ConsumerStatefulWidget {
  const ExercisePage({super.key, required this.exerciseId});
  final String exerciseId;

  @override
  ConsumerState<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends ConsumerState<ExercisePage> {
  late final WrittenExercise _exercise;
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _exercise = writtenExercises.firstWhere(
      (e) => e.id == widget.exerciseId,
      orElse: () => writtenExercises.first,
    );
    _controllers = List.generate(_exercise.fieldsEn.length, (_) => TextEditingController());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final values = _controllers.map((c) => c.text.trim()).toList();
    if (values.length < 2 || (values[0].isEmpty && values[1].isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('fieldRequired'))),
      );
      return;
    }
    await ref
        .read(toolkitProvider.notifier)
        .addEntry(_exercise.id, values);
    if (!mounted) return;
    for (final c in _controllers) {
      c.clear();
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr('entrySaved'))));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final fields = _exercise.fields(ar);
    final entries = ref.watch(toolkitProvider).entriesFor(_exercise.id);
    return Scaffold(
      appBar: AppBar(title: Text(_exercise.title(ar))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(_exercise.sub(ar), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          for (var i = 0; i < fields.length; i++) ...[
            TextField(
              controller: _controllers[i],
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: fields[i],
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(onPressed: _save, child: Text(context.tr('save'))),
          const SizedBox(height: 22),
          Text(context.tr('history'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (entries.isEmpty)
            Text(context.tr('noEntries'), style: theme.textTheme.bodyMedium)
          else
            for (final entry in entries)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.d(entry.date),
                          style: theme.textTheme.labelLarge
                              ?.copyWith(color: theme.colorScheme.primary)),
                      const SizedBox(height: 6),
                      for (var i = 0;
                          i < entry.values.length && i < fields.length;
                          i++)
                        if (entry.values[i].isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '${fields[i]}: ${entry.values[i]}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: IconButton(
                          tooltip: context.tr('entryDelete'),
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => ref
                              .read(toolkitProvider.notifier)
                              .removeEntry(entry),
                        ),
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
