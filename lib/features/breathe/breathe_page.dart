import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tools.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// The breathing practice: a circle that grows on the inhale, holds, and
/// shrinks on the exhale, with the count and the phase in words.
class BreathePage extends ConsumerStatefulWidget {
  const BreathePage({super.key});

  @override
  ConsumerState<BreathePage> createState() => _BreathePageState();
}

class _BreathePageState extends ConsumerState<BreathePage> {
  BreathingPattern _pattern = breathingPatterns.first;
  Timer? _timer;
  bool _running = false;
  int _phase = 0; // 0 inhale, 1 hold in, 2 exhale, 3 hold out
  int _secondsLeft = 0;
  int _cycle = 1;
  bool _finished = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<int> get _phases => [
        _pattern.inhale,
        _pattern.holdIn,
        _pattern.exhale,
        _pattern.holdOut,
      ];

  void _start() {
    _timer?.cancel();
    setState(() {
      _running = true;
      _finished = false;
      _cycle = 1;
      _phase = 0;
      _secondsLeft = _pattern.inhale;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    if (_secondsLeft > 1) {
      setState(() => _secondsLeft -= 1);
      return;
    }
    // Advance to the next phase with a non-zero length, and count a cycle when
    // the wrap happens: the last non-zero phase is the end of the cycle.
    var next = _phase;
    for (var i = 0; i < 4; i++) {
      next = (next + 1) % 4;
      if (_phases[next] > 0) break;
    }
    final wrapped = _phases.skip(_phase + 1).every((seconds) => seconds == 0);
    setState(() {
      _phase = next;
      _secondsLeft = _phases[next];
      if (wrapped) {
        if (_cycle >= _pattern.cycles) {
          _stop(finished: true);
          return;
        }
        _cycle += 1;
      }
    });
  }

  void _stop({bool finished = false}) {
    _timer?.cancel();
    if (!mounted) return;
    setState(() {
      _running = false;
      _finished = finished;
    });
    if (finished) {
      ref.read(toolkitProvider.notifier).logBreathing(_pattern);
    }
  }

  double get _scale {
    final total = _phases[_phase];
    if (total == 0) return 0.72;
    final progress = 1 - (_secondsLeft / total);
    return switch (_phase) {
      0 => 0.6 + 0.4 * progress, // inhale: grow
      1 => 1.0, // hold in
      2 => 1.0 - 0.4 * progress, // exhale: shrink
      _ => 0.6, // hold out
    };
  }

  String _phaseLabel(BuildContext context) => switch (_phase) {
        0 => context.tr('inhale'),
        1 => context.tr('hold'),
        2 => context.tr('exhale'),
        _ => context.tr('hold'),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('breatheTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(context.tr('breatheSub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in breathingPatterns)
                ChoiceChip(
                  label: Text(p.name(ar)),
                  selected: _pattern.id == p.id,
                  showCheckmark: false,
                  onSelected: (_) {
                    _stop();
                    setState(() {
                      _pattern = p;
                      _finished = false;
                      _phase = 0;
                      _secondsLeft = p.inhale;
                      _cycle = 1;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 320,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    ),
                  ),
                  AnimatedScale(
                    scale: _running ? _scale : 0.8,
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeInOut,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primary
                            .withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _running ? _phaseLabel(context) : _pattern.name(ar),
                        style: theme.textTheme.titleLarge,
                      ),
                      if (_running)
                        Text(
                          context.d('$_secondsLeft'),
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(color: theme.colorScheme.primary),
                        ),
                      if (_running)
                        Text(
                          context.tr('cyclesLeft', {
                            'n': '${_pattern.cycles - _cycle + 1}',
                          }),
                          style: theme.textTheme.bodyMedium,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(_pattern.note(ar), style: theme.textTheme.bodyLarge),
          const SizedBox(height: 18),
          if (!_running)
            FilledButton(
              onPressed: _start,
              child: Text(context.tr('start')),
            )
          else
            FilledButton.tonal(
              onPressed: () => _stop(),
              child: Text(context.tr('stop')),
            ),
          const SizedBox(height: 10),
          if (_finished)
            Text(context.tr('breatheDone'),
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.lock_open, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text(context.tr('practiceFree'),
                  style: theme.textTheme.bodyMedium),
            ],
          ),
        ],
      ),
    );
  }
}
