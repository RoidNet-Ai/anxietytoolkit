import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/billing/restore_purchases_button.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/review_prompt.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/roidnet_settings_section.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No handler available; ignore.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(toolkitProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          Row(
            children: [
              const AppMarkBadge(size: Size(84, 66)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('appName'),
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(context.tr('developedBy'),
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Distinct Restore Purchases button (Guideline 3.1.1): first
          // card in Settings, restores only when tapped.
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.tr('restorePurchasesHint'),
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 10),
                  const RestorePurchasesButton(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: Text(context.tr('settingsTheme')),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: [
                      for (final (value, key) in const [
                        ('system', 'themeSystem'),
                        ('light', 'themeLight'),
                        ('dark', 'themeDark'),
                      ]) ...[
                        Expanded(
                          child: ChoiceChip(
                            label: SizedBox(
                              width: double.infinity,
                              child: Text(
                                context.tr(key),
                                maxLines: 1,
                                softWrap: false,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                            ),
                            selected: state.themeCode == value,
                            showCheckmark: false,
                            onSelected: (_) => ref
                                .read(toolkitProvider.notifier)
                                .setTheme(value),
                          ),
                        ),
                        if (value != 'dark') const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(context.tr('settingsLanguage')),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (value, label) in [
                        ('system', context.tr('langSystem')),
                        ('en', 'English'),
                        ('ar', 'العربية'),
                      ])
                        ChoiceChip(
                          label: Text(
                            label,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          selected: state.localeCode == value,
                          showCheckmark: false,
                          onSelected: (_) => ref
                              .read(toolkitProvider.notifier)
                              .setLocale(value),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.spa_outlined),
                  title: Text(context.tr('panicFreeDays')),
                  trailing: Text(context.d('${state.panicFreeDays}')),
                ),
                ListTile(
                  leading: const Icon(Icons.air),
                  title: Text(context.tr('breathingSessions')),
                  trailing: Text(context.d('${state.breathingSessions}')),
                ),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(context.tr('lessonsRead')),
                  trailing: Text(context.d('${state.readLessons.length}')),
                ),
                Builder(
                  builder: (tileContext) => ListTile(
                    leading: const Icon(Icons.share_outlined),
                    title: Text(context.tr('share')),
                    onTap: () {
                      final box =
                          tileContext.findRenderObject() as RenderBox?;
                      SharePlus.instance.share(ShareParams(
                        text: AppConfig.playStoreUrl,
                        sharePositionOrigin: box != null
                            ? box.localToGlobal(Offset.zero) & box.size
                            : null,
                      ));
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: Text(context.tr('rate')),
                  // Manual rate always opens the store page, every tap
                  // (owner rule 2026-12-18); never the in-app sheet,
                  // which the stores may silently suppress.
                  onTap: openStorePageForRating,
                ),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: Text(context.tr('howItWorks')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(ctx.tr('howItWorks')),
                      content: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final (title, body) in const [
                              ('guideToolsTitle', 'guideToolsBody'),
                              ('guideLearnTitle', 'guideLearnBody'),
                              ('guidePatternTitle', 'guidePatternBody'),
                              ('guideExerciseTitle', 'guideExerciseBody'),
                            ]) ...[
                              Text(ctx.tr(title),
                                  style: Theme.of(ctx).textTheme.titleSmall),
                              const SizedBox(height: 4),
                              Text(ctx.tr(body)),
                              const SizedBox(height: 14),
                            ],
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(ctx.tr('gotIt'))),
                      ],
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(context.tr('settingsAbout')),
                  onTap: () => context.push('/disclaimer'),
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(context.tr('privacyPolicy')),
                  onTap: () => _openUrl(AppConfig.privacyPolicyUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(context.tr('termsOfUse')),
                  onTap: () => _openUrl(AppConfig.termsOfUseUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(context.tr('settingsPrivacy')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(ctx.tr('settingsPrivacy')),
                      content: Text(ctx.tr('settingsPrivacyBody')),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(ctx.tr('ok'))),
                      ],
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined),
                  title: Text(context.tr('settingsReset')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      content: Text(ctx.tr('settingsResetConfirm')),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(ctx.tr('cancel'))),
                        FilledButton(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            await ref
                                .read(toolkitProvider.notifier)
                                .resetAll();
                            if (context.mounted) context.go('/onboarding');
                          },
                          child: Text(ctx.tr('settingsResetYes')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _ContactCard(),
          const SizedBox(height: 12),
          const RoidnetSettingsSection(
              skip: {'rate', 'share', 'privacy', 'terms', 'feedback', 'contact'}),
        ],
      ),
    );
  }
}


/// Contact by market (owner rule 2026-12-18). Arabic UI: WhatsApp first
/// (development-services message, number never shown). English/US UI:
/// support email first, WhatsApp secondary with an app-support message.
/// RoidNet itself appears only here in Settings/About with the website.
class _ContactCard extends StatelessWidget {
  const _ContactCard();

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    final ar = code == 'ar';
    final emailButton = FilledButton.icon(
      onPressed: () => _open(AppConfig.supportEmailUrl),
      icon: const Icon(Icons.mail_outline),
      label: Text(context.tr('contactEmail')),
    );
    final whatsappButton = FilledButton.icon(
      onPressed: () => _open(AppConfig.getWhatsappUrl(code)),
      icon: const Icon(Icons.chat_outlined),
      label: Text(context.tr('contactWhatsapp')),
    );
    final secondaryStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 56),
      shape: const StadiumBorder(),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ar) ...[
              whatsappButton,
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _open(AppConfig.supportEmailUrl),
                style: secondaryStyle,
                icon: const Icon(Icons.mail_outline),
                label: Text(context.tr('contactEmail')),
              ),
            ] else ...[
              emailButton,
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _open(AppConfig.getWhatsappUrl(code)),
                style: secondaryStyle,
                icon: const Icon(Icons.chat_outlined),
                label: Text(context.tr('contactWhatsappSupport')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
