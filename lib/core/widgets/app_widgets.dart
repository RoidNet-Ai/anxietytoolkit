import 'package:material_ui/material_ui.dart';

import '../art/illustration.dart';
import '../theme/app_theme.dart';

/// Shared page pieces, so every screen has the same rhythm: a small label, a
/// serif heading, a line of plain text, then pictures and cards.

/// A picture in a rounded tile: the small version of a scene, used beside a
/// row so the row reads before the words do.
class SceneChip extends StatelessWidget {
  const SceneChip({
    super.key,
    required this.scene,
    this.size = const Size(92, 72),
  });

  final Scene scene;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        color: p.cardDeep,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Illustration(scene: scene, height: size.height, showGround: false),
    );
  }
}

/// The top of a page: label, heading, and one plain sentence under it.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    this.kicker,
    required this.title,
    this.subtitle,
  });

  final String? kicker;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (kicker != null) ...[
          Text(kicker!.toUpperCase(), style: context.kickerStyle),
          const SizedBox(height: 8),
        ],
        Text(title, style: theme.textTheme.displaySmall),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft),
          ),
        ],
      ],
    );
  }
}

/// A card with the app's own paper tone, used for the quiet blocks.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.tinted = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final radius = BorderRadius.circular(26);
    return Material(
      color: tinted ? p.cardDeep : p.card,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: p.line),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A row that leads with a picture.
class PictureRow extends StatelessWidget {
  const PictureRow({
    super.key,
    required this.scene,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final Scene scene;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return PaperCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        children: [
          SceneChip(scene: scene),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 15, color: p.plum),
        ],
      ),
    );
  }
}

/// A small pill, for counts and states.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.icon, this.solid = false});

  final String label;
  final IconData? icon;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: solid ? p.plum : p.plumSoft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: solid ? p.paper : p.plum),
            const SizedBox(width: 5),
          ],
          // Flexible so a long label wraps inside the pill instead of
          // running off the edge when the reader has large text turned on.
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: solid ? p.paper : p.plum,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
