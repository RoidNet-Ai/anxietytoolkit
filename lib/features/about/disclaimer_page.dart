import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/illustration.dart';
import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

class DisclaimerPage extends ConsumerWidget {
  const DisclaimerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accepted = ref.watch(toolkitProvider).disclaimerAccepted;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('disclaimerTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ScenePanel(scene: Scene.openDoor, height: 120),
          const SizedBox(height: 18),
          Text(context.tr('careUrgent'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 18),
          Text(context.tr('disclaimerBody'),
              style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          if (!accepted)
            FilledButton(
              onPressed: () async {
                final router = GoRouter.of(context);
                final pro = ref.read(billingProvider).pro;
                final shown = ref.read(toolkitProvider).paywallShown;
                await ref.read(toolkitProvider.notifier).acceptDisclaimer();
                router.go('/home');
                // Last step of the intro: the unlock, exactly once, after
                // onboarding (never during it), never for subscribers,
                // always with a way past it.
                if (!pro && !shown) {
                  await ref.read(toolkitProvider.notifier).markPaywallShown();
                  await router.push('/paywall');
                }
              },
              child: Text(context.tr('disclaimerAccept')),
            ),
        ],
      ),
    );
  }
}
