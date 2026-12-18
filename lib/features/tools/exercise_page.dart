import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/illustration.dart';
import '../../core/data/tools.dart';
import '../../core/l10n/bidi.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/entry_actions.dart';

/// One written exercise: the fixed questions, and the entries saved under it.
class ExercisePage extends ConsumerStatefulWidget {
  const ExercisePage({super.key, required this.exerciseId, this.editEntryId});
  final String exerciseId;
  final String? editEntryId;

  @override
  ConsumerState<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends ConsumerState<ExercisePage> {
  /// One field per screen, so a thought record is four short steps instead of a
  /// form that looks like homework.
  int _step = 0;
  Entry? _editing;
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
    if (widget.editEntryId != null) {
      // Edit mode from the saved-entries list: load the entry after the
      // first frame, when the provider is readable.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final e in ref.read(toolkitProvider).entries) {
          if (e.stableId == widget.editEntryId) {
            _startEdit(e);
            break;
          }
        }
      });
    }
  }

  void _startEdit(Entry entry) {
    setState(() {
      _editing = entry;
      _step = 0;
      for (var i = 0; i < _controllers.length; i++) {
        _controllers[i].text =
            i < entry.values.length ? entry.values[i] : '';
      }
    });
  }

  void _cancelEdit() {
    setState(() {
      _editing = null;
      _step = 0;
      for (final c in _controllers) {
        c.clear();
      }
    });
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
    final editing = _editing;
    if (editing != null) {
      await ref.read(toolkitProvider.notifier).updateEntry(editing, values);
    } else {
      await ref
          .read(toolkitProvider.notifier)
          .addEntry(_exercise.id, values);
    }
    if (!mounted) return;
    for (final c in _controllers) {
      c.clear();
    }
    setState(() {
      _step = 0;
      _editing = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text(context.tr(editing != null ? 'entryUpdated' : 'entrySaved'))));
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
          const GuideCard(
            id: 'exercise',
            titleKey: 'guideExerciseTitle',
            bodyKey: 'guideExerciseBody',
          ),
          if (_editing != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(context.tr('editingEntry'),
                      style: theme.textTheme.titleSmall),
                ),
                TextButton(
                  onPressed: _cancelEdit,
                  child: Text(context.tr('cancelEdit')),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text(_exercise.sub(ar), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          ScenePanel(scene: sceneForExercise(_exercise.id), height: 120),
          const SizedBox(height: 10),
          Text(
            context.tr('stepOf', {
              'a': '${_step + 1}',
              'b': '${fields.length}',
            }),
            style: theme.textTheme.labelLarge
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (_step + 1) / fields.length,
              minHeight: 8,
              backgroundColor:
                  theme.colorScheme.primary.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(height: 14),
          Text(fields[_step], style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _controllers[_step],
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (_step > 0) ...[
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => _step -= 1),
                    child: Text(context.tr('back')),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: _step == fields.length - 1
                      ? _save
                      : () => setState(() => _step += 1),
                  child: Text(_step == fields.length - 1
                      ? context.tr('save')
                      : context.tr('next')),
                ),
              ),
            ],
          ),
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
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // The label on its own line, the answer under
                                // it and bidi-isolated, so an English answer
                                // inside an Arabic screen keeps its own
                                // direction and wraps instead of clipping.
                                Text(
                                  fields[i],
                                  style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.primary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  bidiIsolated(entry.values[i]),
                                  style: theme.textTheme.bodyMedium,
                                  softWrap: true,
                                ),
                              ],
                            ),
                          ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _startEdit(entry),
                            child: Text(context.tr('edit')),
                          ),
                          TextButton(
                            onPressed: () =>
                                confirmDeleteEntry(context, ref, entry),
                            child: Text(context.tr('delete')),
                          ),
                        ],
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
