import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// Now: the four things a person actually needs at the bad moment, the daily
/// check-in, and the next lesson. No dashboard, no scores.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(toolkitProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final today = dayKey(DateTime.now());
    final next = _nextLesson(state.readLessons);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appName')),
        actions: [
          IconButton(
            tooltip: context.tr('patternOpen'),
            icon: const Icon(Icons.insights),
            onPressed: () => context.push('/pattern'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(context.tr('nowKicker'),
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: 4),
          Text(context.tr('nowTitle'), style: theme.textTheme.headlineMedium),
          const SizedBox(height: 14),
          _NeedCard(
            icon: Icons.air,
            title: context.tr('needCalm'),
            sub: context.tr('needCalmSub'),
            onTap: () => context.go('/breathe'),
          ),
          const SizedBox(height: 10),
          _NeedCard(
            icon: Icons.pin_drop_outlined,
            title: context.tr('needGround'),
            sub: context.tr('needGroundSub'),
            onTap: () => context.push('/grounding'),
          ),
          const SizedBox(height: 10),
          _NeedCard(
            icon: Icons.edit_note,
            title: context.tr('needThink'),
            sub: context.tr('needThinkSub'),
            onTap: () => context.push('/exercise', extra: 'thought_record'),
          ),
          const SizedBox(height: 10),
          _NeedCard(
            icon: Icons.show_chart,
            title: context.tr('needLog'),
            sub: context.tr('needLogSub'),
            onTap: () => context.push('/exercise', extra: 'panic_log'),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('checkInTitle'),
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(context.tr('checkInBody'),
                      style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  if (state.checkedInToday(today))
                    Row(
                      children: [
                        Icon(Icons.check_circle,
                            color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(context.tr('checkInDone'),
                            style: theme.textTheme.bodyLarge),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => ref
                                .read(toolkitProvider.notifier)
                                .checkIn(panicFree: true),
                            child: Text(context.tr('checkInFree')),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.tonal(
                            onPressed: () => ref
                                .read(toolkitProvider.notifier)
                                .checkIn(panicFree: false),
                            child: Text(context.tr('checkInPanic')),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('panicFreeDays'),
                          style: theme.textTheme.bodyMedium),
                      Text(context.d('${state.panicFreeDays}'),
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (next != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('todayLesson'),
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: theme.colorScheme.primary)),
                    const SizedBox(height: 6),
                    Text(context.tr('lessonNumber', {'n': '${next.index}'}),
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 2),
                    Text(next.title(ar), style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () =>
                          context.push('/lesson', extra: next.index),
                      child: Text(context.tr('openLesson')),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          Text(
            context.tr('progress', {
              'a': '${state.readLessons.length}',
              'b': '$lessonCount',
            }),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  static Lesson? _nextLesson(List<int> read) {
    for (final lesson in lessons) {
      if (!read.contains(lesson.index)) return lesson;
    }
    return null;
  }
}

class _NeedCard extends StatelessWidget {
  const _NeedCard({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    Text(sub, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
