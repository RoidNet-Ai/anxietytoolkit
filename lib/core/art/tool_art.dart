import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Drawn figures for the toolkit. One style: a single accent stroke on the card
/// colour, no labels (the words next to it do that), mirrored in Arabic so the
/// drawing reads the way the text does. Each drawing shows the thing the step
/// is about, not decoration.
enum ToolFigure { breathing, grounding, thoughtRecord, worryWindow, panicWave, ladder, lesson }

ToolFigure figureForTool(String exerciseId) => switch (exerciseId) {
      'thought_record' => ToolFigure.thoughtRecord,
      'worry_window' => ToolFigure.worryWindow,
      'panic_log' => ToolFigure.panicWave,
      'ladder_step' => ToolFigure.ladder,
      _ => ToolFigure.breathing,
    };

ToolFigure figureForStage(int stage) => switch (stage) {
      1 => ToolFigure.breathing,
      2 => ToolFigure.grounding,
      3 => ToolFigure.thoughtRecord,
      _ => ToolFigure.worryWindow,
    };

class ToolArt extends StatelessWidget {
  const ToolArt({super.key, required this.figure, this.height = 140});
  final ToolFigure figure;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final art = SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ToolPainter(
          figure: figure,
          ink: theme.colorScheme.primary,
          faint: theme.colorScheme.primary.withValues(alpha: 0.18),
        ),
      ),
    );
    return rtl ? Transform.flip(flipX: true, child: art) : art;
  }
}

class _ToolPainter extends CustomPainter {
  _ToolPainter({required this.figure, required this.ink, required this.faint});
  final ToolFigure figure;
  final Color ink;
  final Color faint;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.024
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = faint;
    switch (figure) {
      case ToolFigure.breathing:
        _breathing(canvas, size, stroke, fill);
      case ToolFigure.grounding:
        _grounding(canvas, size, stroke, fill);
      case ToolFigure.thoughtRecord:
        _thoughtRecord(canvas, size, stroke, fill);
      case ToolFigure.worryWindow:
        _worryWindow(canvas, size, stroke, fill);
      case ToolFigure.panicWave:
        _panicWave(canvas, size, stroke, fill);
      case ToolFigure.ladder:
        _ladder(canvas, size, stroke, fill);
      case ToolFigure.lesson:
        _thoughtRecord(canvas, size, stroke, fill);
    }
  }

  /// The circle you follow: in for four, hold, out for six.
  void _breathing(Canvas c, Size s, Paint stroke, Paint fill) {
    final centre = Offset(s.width * 0.5, s.height * 0.5);
    final r = math.min(s.width, s.height) * 0.30;
    c.drawCircle(centre, r, fill);
    c.drawCircle(centre, r, stroke);
    c.drawCircle(centre, r * 0.55, Paint()
      ..color = faint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    // the two arrows: out on the exhale, in on the inhale
    c.drawLine(Offset(centre.dx + r * 0.9, centre.dy - r * 0.9),
        Offset(centre.dx + r * 1.25, centre.dy - r * 0.9), stroke);
    c.drawLine(Offset(centre.dx - r * 0.9, centre.dy + r * 0.9),
        Offset(centre.dx - r * 1.25, centre.dy + r * 0.9), stroke);
  }

  /// Five things you can see, then four, three, two, one: the counts as bars.
  void _grounding(Canvas c, Size s, Paint stroke, Paint fill) {
    final left = s.width * 0.16;
    final top = s.height * 0.26;
    final counts = [5, 4, 3, 2, 1];
    for (var i = 0; i < counts.length; i++) {
      final y = top + i * s.height * 0.12;
      for (var n = 0; n < counts[i]; n++) {
        c.drawCircle(Offset(left + n * 14.0, y), 4.5, fill);
        c.drawCircle(Offset(left + n * 14.0, y), 4.5, stroke);
      }
    }
    // the room, drawn as a door
    c.drawRect(
        Rect.fromLTRB(s.width * 0.62, s.height * 0.26, s.width * 0.86,
            s.height * 0.74),
        stroke);
  }

  /// A thought on the left, the evidence for and against it as two columns.
  void _thoughtRecord(Canvas c, Size s, Paint stroke, Paint fill) {
    final bubble = Rect.fromLTRB(
        s.width * 0.10, s.height * 0.22, s.width * 0.46, s.height * 0.46);
    c.drawRRect(RRect.fromRectAndRadius(bubble, const Radius.circular(10)), stroke);
    c.drawLine(Offset(bubble.left + 12, bubble.bottom),
        Offset(bubble.left + 26, bubble.bottom + 12), stroke);
    for (var i = 0; i < 2; i++) {
      final y = bubble.top + 16 + i * 14;
      c.drawLine(Offset(bubble.left + 10, y), Offset(bubble.right - 10, y),
          Paint()
            ..color = faint
            ..strokeWidth = 2);
    }
    // two columns: for, against
    for (var col = 0; col < 2; col++) {
      final x = s.width * (0.56 + col * 0.20);
      c.drawRect(Rect.fromLTRB(x, s.height * 0.22, x + s.width * 0.16,
          s.height * 0.74), stroke);
      for (var i = 0; i < 3; i++) {
        final y = s.height * 0.30 + i * s.height * 0.12;
        c.drawLine(Offset(x + 6, y), Offset(x + s.width * 0.16 - 6, y), Paint()
          ..color = faint
          ..strokeWidth = 2);
      }
    }
  }

  /// A clock with one slice marked: the fifteen minutes worry is allowed.
  void _worryWindow(Canvas c, Size s, Paint stroke, Paint fill) {
    final centre = Offset(s.width * 0.5, s.height * 0.52);
    final r = math.min(s.width, s.height) * 0.32;
    c.drawCircle(centre, r, stroke);
    final path = Path()
      ..moveTo(centre.dx, centre.dy)
      ..arcTo(Rect.fromCircle(center: centre, radius: r), -math.pi / 2,
          math.pi / 2, false)
      ..close();
    c.drawPath(path, fill);
    c.drawLine(centre, Offset(centre.dx, centre.dy - r), stroke);
    c.drawLine(centre, Offset(centre.dx + r, centre.dy), stroke);
  }

  /// A panic entry as the wave it feels like, with the peak marked.
  void _panicWave(Canvas c, Size s, Paint stroke, Paint fill) {
    final left = s.width * 0.12;
    final right = s.width * 0.88;
    final mid = s.height * 0.58;
    final path = Path()..moveTo(left, mid);
    path.cubicTo(left + (right - left) * 0.18, mid,
        left + (right - left) * 0.26, s.height * 0.18,
        left + (right - left) * 0.42, s.height * 0.18);
    path.cubicTo(left + (right - left) * 0.58, s.height * 0.18,
        left + (right - left) * 0.64, mid,
        right, mid);
    c.drawPath(path, stroke);
    c.drawCircle(
        Offset(left + (right - left) * 0.42, s.height * 0.18), 4, fill);
    c.drawLine(Offset(left, mid), Offset(right, mid), Paint()
      ..color = faint
      ..strokeWidth = 2);
  }

  /// The ladder: five steps, the top one still open.
  void _ladder(Canvas c, Size s, Paint stroke, Paint fill) {
    final left = s.width * 0.22;
    final bottom = s.height * 0.80;
    final stepW = s.width * 0.42;
    final stepH = s.height * 0.13;
    for (var i = 0; i < 5; i++) {
      final y = bottom - i * stepH;
      final rect = Rect.fromLTRB(left + i * 8, y - stepH, left + stepW + i * 8, y);
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(5)),
          i < 4 ? fill : stroke);
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(5)), stroke);
    }
    // the figure at the top, still climbing
    final topY = bottom - 5 * stepH;
    c.drawCircle(Offset(left + stepW + 34, topY - 12), 6, stroke);
    c.drawLine(Offset(left + stepW + 34, topY - 6),
        Offset(left + stepW + 34, topY + 12), stroke);
  }

  @override
  bool shouldRepaint(_ToolPainter old) => old.figure != figure || old.ink != ink;
}
