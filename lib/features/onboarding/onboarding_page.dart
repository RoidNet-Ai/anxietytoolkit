import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/data/counts.dart';
import '../../core/state/app_state.dart';

/// First run: what the toolkit is, and one button. No sign-up, no questions,
/// nothing leaves the device.
class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                children: [
                  Icon(Icons.spa_outlined,
                      size: 72, color: theme.colorScheme.primary),
                  const SizedBox(height: 24),
                  Text(context.tr('welcomeTitle'),
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 12),
                  Text(context.tr('welcomeSub'),
                      style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 28),
                  for (final k in const [
                    'welcomeB1',
                    'welcomeB2',
                    'welcomeB3',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle,
                              color: theme.colorScheme.primary, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(context.tr(k, copyCounts),
                                  style: theme.textTheme.bodyLarge)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: FilledButton(
                onPressed: () async {
                  await ref.read(toolkitProvider.notifier).setOnboarded();
                  if (!context.mounted) return;
                  context.go('/disclaimer');
                },
                child: Text(context.tr('onboardingDone')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
