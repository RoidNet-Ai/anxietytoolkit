import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/art/illustration.dart';
import '../../core/device/screen_awake.dart';
import '../../core/data/tools.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// The breathing practice: a drawn bloom that opens on the inhale, holds, and
/// closes on the exhale, with the phase in words and the count on it.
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
    FullscreenAds.markCalmMoment();
    _timer?.cancel();
    ScreenAwake.set(false);
    super.dispose();
  }

  /// One gentle pulse at each phase change, when the person left
  /// vibration on. Eyes can stay closed; the rhythm is felt.
  void _pulse() {
    if (mounted && ref.read(toolkitProvider).vibration) {
      HapticFeedback.mediumImpact();
    }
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
    ScreenAwake.set(true);
    _pulse();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    if (_secondsLeft > 1) {
      setState(() => _secondsLeft -= 1);
      return;
    }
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
    if (_running) _pulse();
  }

  void _stop({bool finished = false}) {
    _timer?.cancel();
    ScreenAwake.set(false);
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
    if (total == 0) return 0.78;
    final progress = 1 - (_secondsLeft / total);
    return switch (_phase) {
      0 => 0.72 + 0.28 * progress, // inhale: open
      1 => 1.0, // hold in
      2 => 1.0 - 0.28 * progress, // exhale: close
      _ => 0.72, // hold out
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
    final p = AppPalette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('breatheTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            context.tr('breatheSub'),
            style: theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft),
          ),
          const SizedBox(height: 8),
          Text(context.tr('breatheSafety'), style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          SizedBox(
            height: 250,
            child: Center(
              child: AnimatedScale(
                scale: _running ? _scale : 0.92,
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeInOut,
                child: const Illustration(
                    scene: Scene.breathe, height: 240, showGround: false),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _running ? _phaseLabel(context) : _pattern.name(ar),
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall,
          ),
          if (_running) ...[
            // The count is seconds left in this phase, so it says so: "4
            // seconds", not a bare four that only the caption could explain.
            Text.rich(
              TextSpan(children: [
                TextSpan(text: context.d('$_secondsLeft')),
                TextSpan(
                  text: ' ${context.tr('seconds')}',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: p.inkSoft),
                ),
              ]),
              textAlign: TextAlign.center,
              style: AppType.display1(p.plum),
            ),
            Text(
              context.tr('cyclesLeft', {
                'n': context.d('${_pattern.cycles - _cycle + 1}'),
              }),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
            ),
          ],
          const SizedBox(height: 12),
          Text(_pattern.note(ar), style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          if (!_running)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _start,
                child: Text(context.tr('start')),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _stop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 62),
                  side: BorderSide(color: p.plum, width: 1.6),
                  foregroundColor: p.plum,
                  shape: const StadiumBorder(),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 19, fontWeight: FontWeight.w800),
                ),
                child: Text(context.tr('stop')),
              ),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('vibration'),
                style: theme.textTheme.titleMedium),
            subtitle: Text(context.tr(
                ref.watch(toolkitProvider).vibration
                    ? 'vibrationOn'
                    : 'vibrationOff')),
            value: ref.watch(toolkitProvider).vibration,
            onChanged: (on) =>
                ref.read(toolkitProvider.notifier).setVibration(on),
          ),
          if (_finished) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.check_circle_rounded, color: p.olive, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(context.tr('breatheDone'),
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: p.olive)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pattern in breathingPatterns)
                _PatternChip(
                  label: pattern.name(ar),
                  selected: _pattern.id == pattern.id,
                  onTap: () {
                    _stop();
                    setState(() {
                      _pattern = pattern;
                      _finished = false;
                      _phase = 0;
                      _secondsLeft = pattern.inhale;
                      _cycle = 1;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.lock_open_rounded, size: 18, color: p.plum),
              const SizedBox(width: 6),
              Text(context.tr('practiceFree'),
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PatternChip extends StatelessWidget {
  const _PatternChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: selected ? p.plum : p.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: selected ? p.paper : p.ink,
            ),
          ),
        ),
      ),
    );
  }
}
