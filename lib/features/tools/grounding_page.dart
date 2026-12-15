import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tools.dart';
import '../../core/l10n/strings.dart';

/// 5-4-3-2-1, one sense at a time, with a field for each thing so the eyes and
/// hands are busy as well as the attention.
class GroundingPage extends ConsumerStatefulWidget {
  const GroundingPage({super.key});

  @override
  ConsumerState<GroundingPage> createState() => _GroundingPageState();
}

class _GroundingPageState extends ConsumerState<GroundingPage> {
  int _step = 0;
  final Map<int, List<TextEditingController>> _fields = {};

  List<TextEditingController> _controllersFor(int step) =>
      _fields.putIfAbsent(step, () {
        final count = groundingSteps[step].count;
        return List.generate(count, (_) => TextEditingController());
      });

  @override
  void dispose() {
    for (final list in _fields.values) {
      for (final c in list) {
        c.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final finished = _step >= groundingSteps.length;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('groundTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: finished
            ? [
                const SizedBox(height: 40),
                Icon(Icons.spa_outlined,
                    size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 18),
                Text(context.tr('groundFinished'),
                    style: theme.textTheme.headlineSmall),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.tr('done')),
                ),
              ]
            : [
                Text(context.tr('groundSub'),
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 10),
                Text(
                  '${groundingSteps[_step].count}',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
                Text(
                  ar ? groundingSteps[_step].ar : groundingSteps[_step].en,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                for (final c in _controllersFor(_step)) ...[
                  TextField(
                    controller: c,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () => setState(() => _step += 1),
                  child: Text(context.tr(
                      _step == groundingSteps.length - 1
                          ? 'done'
                          : 'groundDone')),
                ),
                const SizedBox(height: 10),
                Text(
                  '${_step + 1} / ${groundingSteps.length}',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
      ),
    );
  }
}
