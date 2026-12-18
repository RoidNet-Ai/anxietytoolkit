import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/art/illustration.dart';
import '../../core/device/screen_awake.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../tools/grounding_page.dart';

/// Panic now: one guided sequence with no choices to make. Breathing
/// starts by itself (in 4, out 6, six rounds), then tap-to-choose
/// grounding, then a calm finish. The screen stays awake, exit is always
/// visible, and no ad interrupts or follows this flow (owner rule
/// 2026-12-18).
class PanicPage extends ConsumerStatefulWidget {
  const PanicPage({super.key});

  @override
  ConsumerState<PanicPage> createState() => _PanicPageState();
}

enum _Stage { breathing, grounding, done }

class _PanicPageState extends ConsumerState<PanicPage> {
  static const int _inhale = 4;
  static const int _exhale = 6;
  static const int _rounds = 6;

  _Stage _stage = _Stage.breathing;
  Timer? _timer;
  bool _breathingIn = true;
  int _secondsLeft = _inhale;
  int _round = 1;

  @override
  void initState() {
    super.initState();
    ScreenAwake.set(true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _pulse());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    FullscreenAds.markCalmMoment();
    _timer?.cancel();
    ScreenAwake.set(false);
    super.dispose();
  }

  void _pulse() {
    if (!mounted) return;
    if (ref.read(toolkitProvider).vibration) {
      HapticFeedback.mediumImpact();
    }
  }

  void _tick() {
    if (!mounted || _stage != _Stage.breathing) return;
    if (_secondsLeft > 1) {
      setState(() => _secondsLeft -= 1);
      return;
    }
    if (_breathingIn) {
      setState(() {
        _breathingIn = false;
        _secondsLeft = _exhale;
      });
      _pulse();
      return;
    }
    if (_round >= _rounds) {
      _toGrounding();
      return;
    }
    setState(() {
      _round += 1;
      _breathingIn = true;
      _secondsLeft = _inhale;
    });
    _pulse();
  }

  void _toGrounding() {
    _timer?.cancel();
    if (!mounted) return;
    setState(() => _stage = _Stage.grounding);
  }

  void _restart() {
    setState(() {
      _stage = _Stage.breathing;
      _breathingIn = true;
      _secondsLeft = _inhale;
      _round = 1;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _pulse();
  }

  double get _scale {
    final total = _breathingIn ? _inhale : _exhale;
    final progress = 1 - (_secondsLeft / total);
    return _breathingIn ? 0.72 + 0.28 * progress : 1.0 - 0.28 * progress;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final vibration = ref.watch(toolkitProvider).vibration;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('panicTitle')),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
            label: Text(context.tr('panicExit')),
          ),
        ],
      ),
      body: switch (_stage) {
        _Stage.breathing => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(context.tr('panicBreatheTitle'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                context.tr('panicBreatheSub'),
                textAlign: TextAlign.center,
                style:
                    theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 260,
                child: Center(
                  child: AnimatedScale(
                    scale: _scale,
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeInOut,
                    child: const Illustration(
                        scene: Scene.breathe,
                        height: 250,
                        showGround: false),
                  ),
                ),
              ),
              Text(
                context.tr(_breathingIn ? 'inhale' : 'exhale'),
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall,
              ),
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
                context.tr('cyclesLeft',
                    {'n': context.d('${_rounds - _round + 1}')}),
                textAlign: TextAlign.center,
                style:
                    theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft),
              ),
              const SizedBox(height: 16),
              // Clear vibration switch: on or off, in words.
              SwitchListTile(
                title: Text(context.tr('vibration'),
                    style: theme.textTheme.titleMedium),
                subtitle: Text(context
                    .tr(vibration ? 'vibrationOn' : 'vibrationOff')),
                value: vibration,
                onChanged: (on) =>
                    ref.read(toolkitProvider.notifier).setVibration(on),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _toGrounding,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 62),
                    side: BorderSide(color: p.plum, width: 1.6),
                    foregroundColor: p.plum,
                    shape: const StadiumBorder(),
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  child: Text(context.tr('panicSkipBreathe'),
                      textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('panicNextGround'),
                textAlign: TextAlign.center,
                style:
                    theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft),
              ),
            ],
          ),
        _Stage.grounding => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  context.tr('panicNextGround'),
                  style: theme.textTheme.titleLarge,
                ),
              ),
              Expanded(
                child: GroundingPage(
                  embedded: true,
                  onFinished: () =>
                      setState(() => _stage = _Stage.done),
                ),
              ),
            ],
          ),
        _Stage.done => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              const ScenePanel(scene: Scene.sunrise, height: 190),
              const SizedBox(height: 18),
              Text(context.tr('panicDoneTitle'),
                  style: theme.textTheme.displaySmall),
              const SizedBox(height: 10),
              Text(context.tr('panicDoneSub'),
                  style: theme.textTheme.bodyLarge),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.tr('done')),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _restart,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    side: BorderSide(color: p.plum, width: 1.6),
                    foregroundColor: p.plum,
                    shape: const StadiumBorder(),
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  child: Text(context.tr('panicAgain')),
                ),
              ),
            ],
          ),
      },
    );
  }
}
