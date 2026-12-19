import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/art/illustration.dart';
import '../../core/data/tools.dart';
import '../../core/l10n/bidi.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/plate.dart';

/// 5-4-3-2-1, one sense at a time. Grounding is not a test and has no
/// right answer: the person taps ready-made things they notice, so nothing
/// must be typed during a panic (owner note 2026-12-18). Writing their own
/// is optional. No ad ever interrupts or follows this screen.
class GroundingPage extends ConsumerStatefulWidget {
  const GroundingPage({super.key, this.embedded = false, this.onFinished});

  /// Inside the panic sequence the page has no app bar of its own and
  /// finishing hands control back to the sequence.
  final bool embedded;
  final VoidCallback? onFinished;

  @override
  ConsumerState<GroundingPage> createState() => _GroundingPageState();
}

class _GroundingPageState extends ConsumerState<GroundingPage> {
  int _step = 0;

  /// Chosen option indexes per step.
  final Map<int, Set<int>> _chosen = {};

  /// One optional write-your-own field per step.
  final Map<int, TextEditingController> _own = {};

  bool _showFullHint = false;
  bool _showOwn = false;

  TextEditingController _ownFor(int step) =>
      _own.putIfAbsent(step, TextEditingController.new);

  Set<int> _chosenFor(int step) => _chosen.putIfAbsent(step, () => <int>{});

  @override
  void dispose() {
    FullscreenAds.markCalmMoment();
    for (final c in _own.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canContinue {
    if (_step >= groundingSteps.length) return true;
    return _chosenFor(_step).isNotEmpty ||
        _ownFor(_step).text.trim().isNotEmpty;
  }

  void _toggle(int option) {
    final step = groundingSteps[_step];
    final chosen = _chosenFor(_step);
    setState(() {
      if (chosen.contains(option)) {
        chosen.remove(option);
        _showFullHint = false;
      } else if (chosen.length >= step.count) {
        _showFullHint = true;
      } else {
        chosen.add(option);
        _showFullHint = false;
      }
    });
  }

  void _advance() {
    setState(() {
      _step += 1;
      _showFullHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final finished = _step >= groundingSteps.length;

    final tablet =
        MediaQuery.sizeOf(context).shortestSide >= kPlateMinShortSide;
    final parts =
        finished ? null : _stepParts(context, theme, p, ar, k: tablet ? 1.5 : 1);
    final body = plateBody(
      context,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      columnWidth: 1240,
      children: finished
          ? _finishedChildren(context, theme, p, ar)
          : tablet
              ? [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: parts!.card,
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 2,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: parts.choices,
                        ),
                      ),
                    ],
                  ),
                ]
              : [...parts!.card, ...parts.choices],
    );

    final actions = finished ? null : _actionBar(context, theme, p);
    if (widget.embedded) {
      return Column(
        children: [
          Expanded(child: body),
          ?actions,
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('groundTitle'))),
      body: Column(
        children: [
          Expanded(child: body),
          ?actions,
        ],
      ),
    );
  }

  List<Widget> _finishedChildren(
      BuildContext context, ThemeData theme, AppPalette p, bool ar) {
    final noticed = <String>[
      for (var i = 0; i < groundingSteps.length; i++) ...[
        for (final o in (_chosen[i] ?? const <int>{}).toList()..sort())
          groundingSteps[i].options(ar)[o],
        if ((_own[i]?.text.trim() ?? '').isNotEmpty) _own[i]!.text.trim(),
      ],
    ];
    return [
      const ScenePanel(scene: Scene.sunrise, height: 170),
      const SizedBox(height: 18),
      Text(context.tr('groundFinished'),
          style: theme.textTheme.displaySmall),
      if (noticed.isNotEmpty) ...[
        const SizedBox(height: 14),
        Text(context.tr('groundYouChose'),
            style: theme.textTheme.titleMedium?.copyWith(color: p.plum)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in noticed)
              Chip(
                avatar: Icon(Icons.check_rounded, size: 18, color: p.olive),
                label: Text(item,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ],
      const SizedBox(height: 22),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () {
            if (widget.onFinished != null) {
              widget.onFinished!();
            } else {
              Navigator.pop(context);
            }
            // No interstitial after grounding: ads stay away from the
            // panic moment (owner rule 2026-12-18).
          },
          child: Text(context.tr('done')),
        ),
      ),
    ];
  }

  /// The step, split into the card that explains it and the choices that answer
  /// it. A phone stacks them; a tablet has the width to set them side by side,
  /// which is the only way the block fills a plate instead of floating in it.
  ({List<Widget> card, List<Widget> choices}) _stepParts(
      BuildContext context, ThemeData theme, AppPalette p, bool ar,
      {double k = 1}) {
    final step = groundingSteps[_step];
    final chosen = _chosenFor(_step);
    // The card's own help line carries the instruction, so the page does not
    // repeat it above the card: a whole grounding step has to fit a phone
    // screen without scrolling to reach the chips.
    final card = <Widget>[
      const SizedBox(height: 4),
      // Warm header: the count, the clear instruction, one simple line
      // with an example.
      PaperCard(
        tinted: true,
        padding: EdgeInsets.fromLTRB(16 * k, 14 * k, 16 * k, 14 * k),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 56 * k,
                  height: 56 * k,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.apricotSoft,
                    border: Border.all(color: p.apricot, width: 2),
                  ),
                  child: Text(context.d('${step.count}'),
                      style: AppType.display2(p.plum)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(step.title(ar),
                      style: theme.textTheme.headlineSmall),
                ),
              ],
            ),
            SizedBox(height: 10 * k),
            Text(step.help(ar), style: theme.textTheme.bodyLarge),
            SizedBox(height: 10 * k),
            Row(
              children: [
                for (var i = 0; i < step.count; i++) ...[
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < chosen.length
                          ? p.plum
                          : p.card.withValues(alpha: 0.7),
                      border: Border.all(color: p.plum, width: 1.6),
                    ),
                    child: i < chosen.length
                        ? Icon(Icons.check_rounded, size: 15, color: p.paper)
                        : null,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    chosen.isEmpty
                        ? context.tr('groundEvenOne')
                        : context.tr('groundChosen', {
                            'a': bidiIsolated(context.d('${chosen.length}')),
                            'b': bidiIsolated(context.d('${step.count}')),
                          }),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: p.inkSoft, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];

    final choices = <Widget>[
      SizedBox(height: 8 * k),
      // Tap-to-choose is the main path: big, warm, easy targets, two across.
      // Three across was tried and broke the labels: at a phone's width a third
      // of the row cannot hold "A door" beside its tick, and the word broke
      // mid-letter.
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, option) in step.options(ar).indexed)
            _OptionChip(
              label: option,
              selected: chosen.contains(i),
              onTap: () => _toggle(i),
              scale: k,
            ),
        ],
      ),
      if (_showFullHint) ...[
        const SizedBox(height: 10),
        Text(
          context.tr('groundFull',
              {'b': bidiIsolated(context.d('${step.count}'))}),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: p.plum, fontWeight: FontWeight.w700),
        ),
      ],
      const SizedBox(height: 6),
      // Writing your own answer stays one tap away: the link opens the field
      // in place, with the cursor in it, instead of taking a whole block of
      // the screen from everyone who only wants to tap.
      if (!_showOwn && k <= 1)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(() => _showOwn = true),
            icon: const Icon(Icons.edit_outlined, size: 20),
            label: Text(context.tr('groundWriteOwn')),
          ),
        )
      else
        TextField(
          controller: _ownFor(_step),
          autofocus: _showOwn,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: step.hint(ar),
            prefixIcon: const Icon(Icons.edit_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            filled: true,
            fillColor: p.card,
          ),
        ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (_step + 1) / groundingSteps.length,
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            context.tr('stepOf', {
              'a': bidiIsolated(context.d('${_step + 1}')),
              'b': bidiIsolated(context.d('${groundingSteps.length}')),
            }),
            style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
          ),
        ],
      ),
    ];

    return (card: card, choices: choices);
  }


  /// Next wakes up with a reasonable choice (one or more taps, or the
  /// optional own words). Skip is always there, clearly labelled, so
  /// nobody is trapped on a sense they cannot use right now. The bar is
  /// pinned to the bottom so it is never below the fold at large text.
  Widget _actionBar(BuildContext context, ThemeData theme, AppPalette p) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            if (_step > 0) ...[
              TextButton(
                onPressed: () => setState(() {
                  _step -= 1;
                  _showFullHint = false;
                }),
                child: Text(context.tr('back')),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              flex: 3,
              child: OutlinedButton(
                onPressed: _advance,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 60),
                  side: BorderSide(color: p.plum, width: 1.6),
                  foregroundColor: p.plum,
                  shape: const StadiumBorder(),
                  textStyle: theme.textTheme.labelLarge
                      ?.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                child: Text(context.tr('groundSkip'),
                    textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: _canContinue ? _advance : null,
                child: Text(
                  context.tr(_step == groundingSteps.length - 1
                      ? 'done'
                      : 'groundDone'),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.scale = 1,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// A plate has the room for a larger target than a phone does.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      color: selected ? p.plum : p.card,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          constraints: BoxConstraints(minHeight: 56 * scale),
          padding: EdgeInsets.symmetric(
              horizontal: 18 * scale, vertical: 12 * scale),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
                color: selected ? p.plum : p.apricot, width: 1.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(Icons.check_rounded, size: 20, color: p.paper),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: selected ? p.paper : p.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
