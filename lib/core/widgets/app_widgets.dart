import 'dart:math' as math;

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
    this.size = const Size(80, 64),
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

/// The app itself: the bell from the launcher icon, drawn flat.
///
/// The launcher icon is generated from store/icon_mark.py by
/// skills/tools/make_icons.py; this is the same geometry in Dart, for the one
/// place inside the app that shows the app's own mark. Filled shapes only: a
/// mark built from strokes closes up at small sizes, which is why the old
/// three-arc fan read as a WiFi symbol at 48 px.
class AppMarkBadge extends StatelessWidget {
  const AppMarkBadge({super.key, this.size = const Size(84, 66)});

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
      child: CustomPaint(painter: _BellPainter(colour: p.plum)),
    );
  }
}

class _BellPainter extends CustomPainter {
  const _BellPainter({required this.colour});

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final g = size.height * 0.80; // glyph height inside the tile
    const bodyV = 0.64, w0 = 0.076, w1 = 0.300, ry = 0.060;
    const lipH = 0.036, seam = 0.098, band = 0.017, cr = 0.052;
    const ro = 0.062, ri = 0.030, rcy = -0.075;
    final lipBot = bodyV + lipH * 0.55;
    final cly = lipBot + cr - 0.006; // clapper rests on the rim
    const top = -0.175;
    final bot = cly + cr;
    final vc = (top + bot) / 2;

    double x(double u) => u * g;
    double y(double v) => (v - vc) * g;
    double w(double t) =>
        w0 + (w1 - w0) * math.pow(math.sin(t * math.pi / 2), 0.85).toDouble();

    final body = Path();
    for (var i = 0; i <= 200; i++) {
      final t = 1 - i / 200; // left side, bottom to top
      i == 0
          ? body.moveTo(x(-w(t)), y(bodyV * t))
          : body.lineTo(x(-w(t)), y(bodyV * t));
    }
    for (var i = 1; i < 80; i++) {
      final a = math.pi + math.pi * i / 80; // dome
      body.lineTo(x(w0 * math.cos(a)), y(ry * math.sin(a)));
    }
    for (var i = 0; i <= 200; i++) {
      final t = i / 200; // right side, top to bottom
      body.lineTo(x(w(t)), y(bodyV * t));
    }
    body.close();

    final lip = Path()
      ..addRRect(RRect.fromLTRBR(x(-0.336), y(bodyV - lipH * 0.45), x(0.336),
          y(lipBot), Radius.circular(g * 0.013)));
    final clapper = Path()
      ..addOval(Rect.fromCircle(center: Offset(x(0), y(cly)), radius: cr * g));
    final ring = Path()
      ..addOval(Rect.fromCircle(center: Offset(x(0), y(rcy)), radius: ro * g));
    final hole = Path()
      ..addOval(Rect.fromCircle(center: Offset(x(0), y(rcy)), radius: ri * g));
    final seamBand = Path()
      ..addRect(Rect.fromLTRB(-g, y(seam - band / 2), g, y(seam + band / 2)));

    var bell = Path.combine(PathOperation.union, body, lip);
    bell = Path.combine(PathOperation.union, bell, clapper);
    bell = Path.combine(PathOperation.union, bell, ring);
    bell = Path.combine(PathOperation.difference, bell, hole);
    bell = Path.combine(PathOperation.difference, bell, seamBand);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-5 * math.pi / 180);
    canvas.drawPath(bell, Paint()..color = colour);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BellPainter old) => old.colour != colour;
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
        // A single Arabic word has no space to wrap at, so when it does not fit
        // the line Flutter breaks it between letters, and the joined glyphs
        // make «الإعدادات» read as «الاعداد» plus a stray «ت». Scale down
        // instead: the word stays whole, and the scale only applies where it
        // would otherwise have broken.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(title, style: theme.textTheme.displaySmall),
        ),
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
