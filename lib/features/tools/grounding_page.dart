import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/art/illustration.dart';
import '../../core/data/tools.dart';
import '../../core/l10n/bidi.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';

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
    final p = AppPalette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final finished = _step >= groundingSteps.length;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('groundTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: finished
            ? [
                const ScenePanel(scene: Scene.sunrise, height: 170),
                const SizedBox(height: 18),
                Text(context.tr('groundFinished'),
                    style: theme.textTheme.displaySmall),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Natural break: grounding finished. Capped, Pro-free.
                    FullscreenAds.maybeShowInterstitial();
                  },
                  child: Text(context.tr('done')),
                ),
              ]
            : [
                Text(
                  context.tr('groundSub'),
                  style: theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft),
                ),
                const SizedBox(height: 12),
                _CountCard(
                  count: groundingSteps[_step].count,
                  label: ar
                      ? groundingSteps[_step].ar
                      : groundingSteps[_step].en,
                ),
                const SizedBox(height: 16),
                for (final (i, c) in _controllersFor(_step).indexed) ...[
                  TextField(
                    controller: c,
                    textInputAction: TextInputAction.next,
                    // The count sits in the leading slot, which follows the
                    // reading direction: right in Arabic, left in English.
                    // A prefixText stays on the left in Arabic, where the
                    // reader meets the number last instead of first.
                    decoration: InputDecoration(
                      prefixIcon: Padding(
                        padding: const EdgeInsetsDirectional.only(
                            start: 14, end: 2),
                        child: Text(
                          context.d('${i + 1}'),
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: p.inkSoft),
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                          minWidth: 40, minHeight: 0),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (_step + 1) / groundingSteps.length,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr('stepOf', {
                    'a': bidiIsolated(context.d('${_step + 1}')),
                    'b': bidiIsolated(context.d('${groundingSteps.length}')),
                  }),
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => setState(() => _step += 1),
                  child: Text(context.tr(
                      _step == groundingSteps.length - 1
                          ? 'done'
                          : 'groundDone')),
                ),
              ],
      ),
    );
  }
}

/// The count for this sense, drawn as the things themselves: five dots to
/// count, then four, then three.
class _CountCard extends StatelessWidget {
  const _CountCard({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return PaperCard(
      tinted: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(context.d('$count'), style: AppType.display1(p.plum)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label, style: theme.textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < count; i++)
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.apricot.withValues(alpha: 0.85),
                    border: Border.all(color: p.plum.withValues(alpha: 0.35)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
