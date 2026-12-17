import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Every picture in the app is drawn here, in one style: cut-paper shapes in
/// the palette, a single plum line for the thing the picture is about, one
/// apricot light, and a scatter of dots for texture. No photographs, no icons
/// standing in for ideas. Mirrored in Arabic so the drawing reads the way the
/// text does.
enum Scene {
  hero,
  alarm,
  body,
  thought,
  worry,
  ladder,
  panic,
  loop,
  growth,
  breathe,
  grounding,
  thoughtRecord,
  worryWindow,
  panicLog,
  ladderStep,
  sleep,
  safety,
  compass,
  bodyScan,
  uncertainty,
  emptyPaper,
  sunrise,
  openDoor,
  knot,
  calendar,
}

Scene sceneForStage(int stage) => switch (stage) {
      1 => Scene.alarm,
      2 => Scene.body,
      3 => Scene.thought,
      4 => Scene.worry,
      5 => Scene.ladder,
      6 => Scene.panic,
      7 => Scene.loop,
      _ => Scene.growth,
    };

Scene sceneForExercise(String id) => switch (id) {
      'thought_record' => Scene.thoughtRecord,
      'worry_window' => Scene.worryWindow,
      'panic_log' => Scene.panicLog,
      'ladder_step' => Scene.ladderStep,
      'body_scan' => Scene.bodyScan,
      'safety_audit' => Scene.safety,
      'values_compass' => Scene.compass,
      'worry_experiment' => Scene.uncertainty,
      'problem_plan' => Scene.calendar,
      'support_message' => Scene.openDoor,
      'appointment_note' => Scene.emptyPaper,
      _ => Scene.breathe,
    };

class Illustration extends StatelessWidget {
  const Illustration({
    super.key,
    required this.scene,
    this.height = 150,
    this.showGround = true,
  });

  final Scene scene;
  final double height;
  final bool showGround;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final art = SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: ScenePainter(scene: scene, palette: p, ground: showGround),
        isComplex: true,
      ),
    );
    return rtl ? Transform.flip(flipX: true, child: art) : art;
  }
}

/// A scene drawn inside a rounded paper card: the picture that carries the
/// meaning of a screen before any words do.
class ScenePanel extends StatelessWidget {
  const ScenePanel({
    super.key,
    required this.scene,
    this.height = 168,
    this.padding = const EdgeInsets.all(10),
  });

  final Scene scene;
  final double height;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: p.cardDeep,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.line),
      ),
      padding: padding,
      child: Illustration(scene: scene, height: height - padding.vertical),
    );
  }
}

class ScenePainter extends CustomPainter {
  ScenePainter({
    required this.scene,
    required this.palette,
    this.ground = true,
  });

  final Scene scene;
  final AppPalette palette;
  final bool ground;

  static const double _w = 320;
  static const double _h = 190;

  @override
  void paint(Canvas canvas, Size size) {
    // Every scene is composed on a fixed 320x190 stage, then fitted, so the
    // same drawing keeps its proportions in a chip and in a hero.
    final scale = math.min(size.width / _w, size.height / _h);
    canvas.save();
    canvas.translate((size.width - _w * scale) / 2,
        (size.height - _h * scale) / 2);
    canvas.scale(scale);
    if (ground) _ground(canvas);
    switch (scene) {
      case Scene.hero:
        _hero(canvas);
      case Scene.alarm:
        _alarm(canvas);
      case Scene.body:
        _body(canvas);
      case Scene.thought:
        _thought(canvas);
      case Scene.worry:
        _worry(canvas);
      case Scene.ladder:
        _ladder(canvas);
      case Scene.panic:
        _panic(canvas);
      case Scene.loop:
        _loop(canvas);
      case Scene.growth:
        _growth(canvas);
      case Scene.breathe:
        _breathe(canvas);
      case Scene.grounding:
        _grounding(canvas);
      case Scene.thoughtRecord:
        _thoughtRecord(canvas);
      case Scene.worryWindow:
        _worryWindow(canvas);
      case Scene.panicLog:
        _panicLog(canvas);
      case Scene.ladderStep:
        _ladderStep(canvas);
      case Scene.sleep:
        _sleep(canvas);
      case Scene.safety:
        _safety(canvas);
      case Scene.compass:
        _values(canvas);
      case Scene.bodyScan:
        _bodyScan(canvas);
      case Scene.uncertainty:
        _uncertainty(canvas);
      case Scene.emptyPaper:
        _emptyPaper(canvas);
      case Scene.sunrise:
        _sunrise(canvas);
      case Scene.openDoor:
        _openDoor(canvas);
      case Scene.knot:
        _knot(canvas);
      case Scene.calendar:
        _calendar(canvas);
    }
    canvas.restore();
  }

  // ---------------------------------------------------------------- primitives

  Paint get _inkLine => Paint()
    ..color = palette.plum
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint get _thinLine => Paint()
    ..color = palette.plum.withValues(alpha: 0.45)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round;

  Paint _fill(Color c) => Paint()..color = c;

  /// The paper the scene sits on: a low hill and a scatter of dots.
  void _ground(Canvas c) {
    final hill = Path()
      ..moveTo(-10, _h + 10)
      ..lineTo(-10, _h - 34)
      ..cubicTo(_w * 0.24, _h - 58, _w * 0.52, _h - 16, _w + 10, _h - 40)
      ..lineTo(_w + 10, _h + 10)
      ..close();
    c.drawPath(hill, _fill(palette.clay.withValues(alpha: 0.55)));
    _dots(c, const Rect.fromLTRB(24, 24, _w - 24, _h - 46), 14,
        palette.plum.withValues(alpha: 0.16), 1.6);
  }

  void _dots(Canvas c, Rect area, int count, Color color, double r) {
    final paint = _fill(color);
    final random = math.Random(count * 977 + area.width.round());
    for (var i = 0; i < count; i++) {
      final x = area.left + random.nextDouble() * area.width;
      final y = area.top + random.nextDouble() * area.height;
      c.drawCircle(Offset(x, y), r, paint);
    }
  }

  void _sun(Canvas c, Offset at, double r) {
    c.drawCircle(at, r, _fill(palette.apricot));
    c.drawCircle(
        at,
        r * 1.5,
        Paint()
          ..color = palette.apricot.withValues(alpha: 0.20)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.5);
  }

  /// A soft rounded shape, the main mass of most scenes.
  Path _blob(Rect rect, {double squash = 0.42}) {
    final p = Path();
    final left = rect.left, right = rect.right;
    final top = rect.top, bottom = rect.bottom;
    p.moveTo(left, (top + bottom) / 2);
    p.cubicTo(left, top + rect.height * (0.5 - squash), left + rect.width * 0.2,
        top, (left + right) / 2, top);
    p.cubicTo(right - rect.width * 0.2, top, right,
        top + rect.height * (0.5 - squash), right, (top + bottom) / 2);
    p.cubicTo(right, bottom - rect.height * (0.5 - squash),
        right - rect.width * 0.2, bottom, (left + right) / 2, bottom);
    p.cubicTo(left + rect.width * 0.2, bottom, left,
        bottom - rect.height * (0.5 - squash), left, (top + bottom) / 2);
    p.close();
    return p;
  }

  /// A person, cut from paper: a round head, a soft body, one line for the
  /// arms. No face, so anyone can be the person in the picture.
  void _figure(Canvas c, Offset feet, double scale, {bool sitting = false}) {
    final head = Offset(feet.dx, feet.dy - 92 * scale);
    final neck = head.dy + 11 * scale;
    final hip = feet.dy - (sitting ? 26 : 36) * scale;
    // The body: narrower at the shoulders, wider at the hips.
    final body = Path()
      ..moveTo(feet.dx - 15 * scale, neck + 4 * scale)
      ..cubicTo(feet.dx - 17 * scale, neck + 26 * scale,
          feet.dx - 19 * scale, hip - 12 * scale, feet.dx - 17 * scale, hip)
      ..lineTo(feet.dx + 17 * scale, hip)
      ..cubicTo(feet.dx + 19 * scale, hip - 12 * scale,
          feet.dx + 17 * scale, neck + 26 * scale, feet.dx + 15 * scale,
          neck + 4 * scale)
      ..close();
    c.drawCircle(head, 11.5 * scale, _fill(palette.plum));
    c.drawPath(body, _fill(palette.plumSoft));
    c.drawPath(body, _thinLine..strokeWidth = 2.2);
    // Arms: one curve from each shoulder, resting.
    final armPaint = _thinLine..strokeWidth = 2.6;
    c.drawPath(
        Path()
          ..moveTo(feet.dx - 14 * scale, neck + 10 * scale)
          ..cubicTo(feet.dx - 30 * scale, neck + 22 * scale,
              feet.dx - 30 * scale, hip - 6 * scale, feet.dx - 16 * scale,
              hip - 2 * scale),
        armPaint);
    c.drawPath(
        Path()
          ..moveTo(feet.dx + 14 * scale, neck + 10 * scale)
          ..cubicTo(feet.dx + 30 * scale, neck + 22 * scale,
              feet.dx + 30 * scale, hip - 6 * scale, feet.dx + 16 * scale,
              hip - 2 * scale),
        armPaint);
    if (sitting) {
      // Crossed legs: one wide soft shape under the body.
      final legs = Path()
        ..moveTo(feet.dx - 34 * scale, feet.dy)
        ..cubicTo(feet.dx - 20 * scale, feet.dy - 14 * scale,
            feet.dx + 20 * scale, feet.dy - 14 * scale,
            feet.dx + 34 * scale, feet.dy)
        ..cubicTo(feet.dx + 18 * scale, feet.dy + 5 * scale,
            feet.dx - 18 * scale, feet.dy + 5 * scale,
            feet.dx - 34 * scale, feet.dy)
        ..close();
      c.drawPath(legs, _fill(palette.plumSoft));
      c.drawPath(legs, _thinLine..strokeWidth = 2.2);
      return;
    }
    c.drawLine(Offset(feet.dx - 7 * scale, hip),
        Offset(feet.dx - 9 * scale, feet.dy), _thinLine..strokeWidth = 3);
    c.drawLine(Offset(feet.dx + 7 * scale, hip),
        Offset(feet.dx + 9 * scale, feet.dy), _thinLine..strokeWidth = 3);
  }

  void _arcs(Canvas c, Offset at, double from, double to, double r, int count) {
    for (var i = 0; i < count; i++) {
      final radius = r * (1 + i * 0.42);
      c.drawArc(Rect.fromCircle(center: at, radius: radius), from, to, false,
          _thinLine..strokeWidth = 2.6);
    }
  }

  // ------------------------------------------------------------------- scenes

  void _hero(Canvas c) {
    // A wide, quiet landscape: the sun low, its light drawn as rings, two
    // hills, and one plant growing. Nothing here is in a hurry.
    _sun(c, const Offset(216, 62), 30);
    for (var i = 0; i < 3; i++) {
      c.drawCircle(
          const Offset(216, 62),
          48.0 + i * 16,
          Paint()
            ..color = palette.apricot.withValues(alpha: 0.30 - i * 0.08)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6);
    }
    final backHill = Path()
      ..moveTo(-10, 146)
      ..cubicTo(50, 96, 120, 126, 190, 104)
      ..cubicTo(240, 88, 288, 104, _w + 10, 92)
      ..lineTo(_w + 10, _h + 10)
      ..lineTo(-10, _h + 10)
      ..close();
    c.drawPath(backHill, _fill(palette.clay.withValues(alpha: 0.85)));
    final frontHill = Path()
      ..moveTo(-10, 168)
      ..cubicTo(80, 142, 150, 176, 230, 154)
      ..cubicTo(270, 142, 300, 156, _w + 10, 148)
      ..lineTo(_w + 10, _h + 10)
      ..lineTo(-10, _h + 10)
      ..close();
    c.drawPath(frontHill, _fill(palette.olive.withValues(alpha: 0.26)));
    // The plant: a stem and three leaves, the small thing that grows.
    final stem = Path()
      ..moveTo(96, 158)
      ..cubicTo(92, 128, 100, 106, 108, 88);
    c.drawPath(stem, _inkLine..strokeWidth = 3.4);
    c.drawPath(_blob(const Rect.fromLTRB(64, 96, 100, 120), squash: 0.5),
        _fill(palette.olive.withValues(alpha: 0.8)));
    c.drawPath(_blob(const Rect.fromLTRB(104, 76, 138, 100), squash: 0.5),
        _fill(palette.olive.withValues(alpha: 0.55)));
    c.drawPath(_blob(const Rect.fromLTRB(96, 118, 130, 140), squash: 0.5),
        _fill(palette.olive.withValues(alpha: 0.4)));
    _dots(c, const Rect.fromLTRB(150, 24, 268, 70), 9,
        palette.plum.withValues(alpha: 0.16), 1.8);
  }

  void _alarm(Canvas c) {
    // The alarm: a bell that rings at things that are not fires.
    final centre = Offset(_w * 0.46, 108);
    c.drawPath(
        _blob(const Rect.fromLTRB(96, 150, 220, 172), squash: 0.5),
        _fill(palette.clay));
    final bell = Path()
      ..moveTo(centre.dx - 44, centre.dy + 30)
      ..cubicTo(centre.dx - 44, centre.dy - 22, centre.dx - 26,
          centre.dy - 46, centre.dx, centre.dy - 46)
      ..cubicTo(centre.dx + 26, centre.dy - 46, centre.dx + 44,
          centre.dy - 22, centre.dx + 44, centre.dy + 30)
      ..close();
    c.drawPath(bell, _fill(palette.apricot.withValues(alpha: 0.85)));
    c.drawPath(bell, _inkLine);
    c.drawLine(Offset(centre.dx - 56, centre.dy + 30),
        Offset(centre.dx + 56, centre.dy + 30), _inkLine);
    c.drawCircle(Offset(centre.dx, centre.dy + 42), 8, _fill(palette.plum));
    _arcs(c, centre, -math.pi * 0.9, math.pi * 0.55, 66, 2);
    _dots(c, const Rect.fromLTRB(232, 44, 296, 108), 7,
        palette.plum.withValues(alpha: 0.22), 2);
  }

  void _body(Canvas c) {
    // The body with the alarm in it: rings at the chest, the breath below.
    c.drawPath(_blob(const Rect.fromLTRB(96, 34, 224, 172), squash: 0.32),
        _fill(palette.clay.withValues(alpha: 0.55)));
    _figure(c, const Offset(160, 164), 1.0);
    for (var i = 0; i < 3; i++) {
      c.drawCircle(
          const Offset(160, 104),
          24.0 + i * 15,
          Paint()
            ..color = palette.apricot.withValues(alpha: 0.55 - i * 0.14)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3);
    }
    final breath = Path()
      ..moveTo(36, 150)
      ..cubicTo(56, 134, 74, 164, 94, 150);
    c.drawPath(breath, _thinLine);
    final breath2 = Path()
      ..moveTo(226, 150)
      ..cubicTo(246, 134, 264, 164, 284, 150);
    c.drawPath(breath2, _thinLine);
    _dots(c, const Rect.fromLTRB(232, 36, 296, 92), 6,
        palette.plum.withValues(alpha: 0.2), 2);
  }

  void _thought(Canvas c) {
    // A thought held out at arm's length: the bubble, and the loop inside it.
    final bubble = _blob(const Rect.fromLTRB(70, 40, 236, 136), squash: 0.4);
    c.drawPath(bubble, _fill(palette.apricotSoft));
    c.drawPath(bubble, _inkLine);
    final tail = Path()
      ..moveTo(104, 132)
      ..lineTo(90, 168)
      ..lineTo(134, 134);
    c.drawPath(tail, _fill(palette.apricotSoft));
    c.drawPath(tail, _inkLine);
    final loop = Path()
      ..moveTo(118, 96)
      ..cubicTo(150, 62, 188, 104, 158, 104)
      ..cubicTo(128, 104, 150, 68, 182, 74);
    c.drawPath(loop, _inkLine..strokeWidth = 4);
    c.drawCircle(const Offset(182, 74), 6, _fill(palette.plum));
    _dots(c, const Rect.fromLTRB(248, 56, 292, 126), 5,
        palette.plum.withValues(alpha: 0.22), 2);
  }

  void _worry(Canvas c) {
    // The clock that worry runs on: a face with one slice marked.
    final centre = Offset(_w * 0.44, 96);
    const r = 52.0;
    c.drawCircle(centre, r + 8, _fill(palette.clay.withValues(alpha: 0.6)));
    c.drawCircle(centre, r, _fill(palette.bright));
    c.drawCircle(centre, r, _inkLine);
    final slice = Path()
      ..moveTo(centre.dx, centre.dy)
      ..arcTo(Rect.fromCircle(center: centre, radius: r), -math.pi / 2,
          math.pi / 2, false)
      ..close();
    c.drawPath(slice, _fill(palette.apricot.withValues(alpha: 0.55)));
    c.drawLine(centre, Offset(centre.dx, centre.dy - r + 6), _inkLine);
    c.drawLine(centre, Offset(centre.dx + r - 14, centre.dy + 14), _inkLine);
    // a cloud that will not move
    final cloud = Path()
      ..moveTo(206, 118)
      ..cubicTo(206, 100, 226, 96, 234, 108)
      ..cubicTo(246, 96, 266, 104, 262, 120)
      ..close();
    c.drawPath(cloud, _fill(palette.plumSoft));
    _dots(c, const Rect.fromLTRB(212, 40, 288, 84), 6,
        palette.plum.withValues(alpha: 0.2), 2);
  }

  void _ladder(Canvas c) {
    // Steps up, and a person part of the way.
    const stepW = 62.0;
    const stepH = 22.0;
    final left = 66.0;
    final bottom = 158.0;
    for (var i = 0; i < 5; i++) {
      final rect = Rect.fromLTRB(
          left + i * 12, bottom - (i + 1) * stepH, left + i * 12 + stepW,
          bottom - i * stepH);
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          _fill(i < 3 ? palette.apricotSoft : palette.clay));
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          _thinLine);
    }
    final topOfThird = bottom - 3 * stepH;
    _figure(c, Offset(left + 2 * 12 + stepW * 0.55, topOfThird), 0.78);
    final arrow = Path()
      ..moveTo(258, 120)
      ..cubicTo(276, 104, 268, 74, 250, 62);
    c.drawPath(arrow, _inkLine);
    c.drawPath(
        Path()
          ..moveTo(238, 66)
          ..lineTo(250, 60)
          ..lineTo(254, 74),
        _inkLine);
  }

  void _panic(Canvas c) {
    // The wave, with the peak marked where it always turns.
    final mid = 132.0;
    c.drawLine(const Offset(28, 132), const Offset(292, 132), _thinLine);
    final wave = Path()
      ..moveTo(28, mid)
      ..cubicTo(70, mid, 84, 44, 130, 44)
      ..cubicTo(176, 44, 190, mid, 292, mid);
    c.drawPath(wave, _inkLine..strokeWidth = 5);
    c.drawCircle(const Offset(130, 44), 9, _fill(palette.apricot));
    c.drawCircle(
        const Offset(130, 44),
        18,
        Paint()
          ..color = palette.apricot.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    _dots(c, const Rect.fromLTRB(40, 60, 110, 116), 7,
        palette.plum.withValues(alpha: 0.18), 2);
  }

  void _loop(Canvas c) {
    // The loop: what you do to feel safe, which keeps it going.
    final centre = Offset(_w * 0.5, 98);
    final path = Path();
    for (var i = 0; i <= 220; i++) {
      final a = i / 220 * math.pi * 3.2;
      final r = 14 + a * 13;
      final point = Offset(centre.dx + math.cos(a) * r,
          centre.dy + math.sin(a) * r * 0.78);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    c.drawPath(path, _inkLine..strokeWidth = 3.4);
    final endA = math.pi * 3.2;
    final endR = 14 + endA * 13;
    final end = Offset(centre.dx + math.cos(endA) * endR,
        centre.dy + math.sin(endA) * endR * 0.78);
    c.drawCircle(end, 8, _fill(palette.apricot));
    _dots(c, const Rect.fromLTRB(232, 40, 296, 100), 6,
        palette.plum.withValues(alpha: 0.2), 2);
  }

  void _growth(Canvas c) {
    // Growth: a stem with leaves, the sun where it should be.
    _sun(c, const Offset(240, 58), 22);
    final stem = Path()
      ..moveTo(150, 168)
      ..cubicTo(146, 130, 152, 96, 158, 62);
    c.drawPath(stem, _inkLine..strokeWidth = 4);
    for (final leaf in [
      const Rect.fromLTRB(104, 96, 152, 124),
      const Rect.fromLTRB(158, 74, 206, 102),
      const Rect.fromLTRB(110, 60, 152, 86),
    ]) {
      c.drawPath(_blob(leaf, squash: 0.5),
          _fill(palette.olive.withValues(alpha: 0.6)));
    }
    c.drawPath(
        _blob(const Rect.fromLTRB(112, 150, 208, 176), squash: 0.5),
        _fill(palette.clay));
    _dots(c, const Rect.fromLTRB(40, 40, 100, 110), 6,
        palette.plum.withValues(alpha: 0.18), 2);
  }

  void _breathe(Canvas c) {
    // A bloom opening: the shape the breath makes, six petals at a time.
    final centre = Offset(_w * 0.5, 96);
    for (var ring = 2; ring >= 0; ring--) {
      final distance = 30.0 + ring * 30;
      final petalW = 52.0 - ring * 9;
      final petalH = 30.0 - ring * 4;
      final tone = ring == 0
          ? palette.apricot
          : ring == 1
              ? palette.plumSoft
              : palette.clay;
      for (var i = 0; i < 6; i++) {
        final a = i / 6 * math.pi * 2 + ring * 0.32;
        final at = Offset(centre.dx + math.cos(a) * distance,
            centre.dy + math.sin(a) * distance * 0.86);
        c.save();
        c.translate(at.dx, at.dy);
        c.rotate(a);
        c.drawOval(
            Rect.fromCenter(
                center: Offset.zero, width: petalW, height: petalH),
            _fill(tone.withValues(alpha: 0.85)));
        c.restore();
      }
    }
    c.drawCircle(centre, 18, _fill(palette.plum));
    c.drawCircle(
        centre,
        46,
        Paint()
          ..color = palette.plum.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
  }

  void _grounding(Canvas c) {
    // A window with the room outside it, and the five things to count.
    final frame = Rect.fromLTRB(86, 34, 234, 156);
    c.drawRRect(RRect.fromRectAndRadius(frame, const Radius.circular(10)),
        _fill(palette.bright));
    c.drawRRect(RRect.fromRectAndRadius(frame, const Radius.circular(10)),
        _inkLine);
    c.drawLine(Offset(160, 34), Offset(160, 156), _inkLine);
    c.drawLine(Offset(86, 95), Offset(234, 95), _inkLine);
    _sun(c, const Offset(122, 66), 14);
    const counts = [5, 4, 3, 2, 1];
    for (var row = 0; row < counts.length; row++) {
      for (var n = 0; n < counts[row]; n++) {
        c.drawCircle(Offset(252 + n * 9, 50.0 + row * 22), 3.2,
            _fill(palette.plum.withValues(alpha: 0.65)));
      }
    }
  }

  void _thoughtRecord(Canvas c) {
    // The thought on the left, the two columns of evidence on the right.
    final bubble = _blob(const Rect.fromLTRB(34, 52, 132, 120), squash: 0.4);
    c.drawPath(bubble, _fill(palette.apricotSoft));
    c.drawPath(bubble, _inkLine..strokeWidth = 3.4);
    for (var i = 0; i < 2; i++) {
      c.drawLine(Offset(50, 76.0 + i * 16), Offset(116, 76.0 + i * 16),
          _thinLine);
    }
    for (var col = 0; col < 2; col++) {
      final rect = Rect.fromLTRB(152.0 + col * 76, 42, 216.0 + col * 76, 148);
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          _fill(col == 0 ? palette.clay.withValues(alpha: 0.7) : palette.olive.withValues(alpha: 0.25)));
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          _thinLine);
      for (var i = 0; i < 3; i++) {
        c.drawLine(Offset(rect.left + 10, rect.top + 28.0 + i * 26),
            Offset(rect.right - 10, rect.top + 28.0 + i * 26), _thinLine);
      }
    }
  }

  void _worryWindow(Canvas c) {
    // A clock with a fifteen-minute slice taken out of the day.
    final centre = Offset(_w * 0.5, 96);
    const r = 56.0;
    c.drawCircle(centre, r, _fill(palette.bright));
    c.drawCircle(centre, r, _inkLine);
    for (var i = 0; i < 12; i++) {
      final a = i / 12 * math.pi * 2;
      c.drawLine(
          Offset(centre.dx + math.cos(a) * (r - 10),
              centre.dy + math.sin(a) * (r - 10)),
          Offset(centre.dx + math.cos(a) * (r - 3),
              centre.dy + math.sin(a) * (r - 3)),
          _thinLine);
    }
    final slice = Path()
      ..moveTo(centre.dx, centre.dy)
      ..arcTo(Rect.fromCircle(center: centre, radius: r), -math.pi / 2,
          math.pi / 4, false)
      ..close();
    c.drawPath(slice, _fill(palette.apricot.withValues(alpha: 0.7)));
    c.drawLine(centre, Offset(centre.dx + 10, centre.dy - r + 18), _inkLine);
    _dots(c, const Rect.fromLTRB(232, 46, 292, 120), 6,
        palette.plum.withValues(alpha: 0.2), 2);
  }

  void _panicLog(Canvas c) {
    // Entries as waves on a line: the record that shows them getting shorter.
    c.drawLine(const Offset(30, 142), const Offset(292, 142), _thinLine);
    final peaks = [
      (offset: 52.0, height: 92.0, width: 34.0),
      (offset: 132.0, height: 62.0, width: 30.0),
      (offset: 208.0, height: 38.0, width: 26.0),
    ];
    for (final peak in peaks) {
      final path = Path()
        ..moveTo(peak.offset - peak.width, 142)
        ..cubicTo(peak.offset - peak.width * 0.4, 142,
            peak.offset - peak.width * 0.3, 142 - peak.height,
            peak.offset, 142 - peak.height)
        ..cubicTo(peak.offset + peak.width * 0.3, 142 - peak.height,
            peak.offset + peak.width * 0.4, 142, peak.offset + peak.width, 142);
      c.drawPath(path, _inkLine..strokeWidth = 3.6);
      c.drawCircle(
          Offset(peak.offset, 142 - peak.height), 5, _fill(palette.apricot));
    }
  }

  void _ladderStep(Canvas c) {
    // One step, taken: the ground you stand on and the next one above.
    const stepH = 30.0;
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTRB(60, 128, 200, 128 + stepH),
            const Radius.circular(8)),
        _fill(palette.apricotSoft));
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTRB(150, 128 - stepH, 290, 128),
            const Radius.circular(8)),
        _fill(palette.clay));
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTRB(150, 128 - stepH, 290, 128),
            const Radius.circular(8)),
        _thinLine);
    _figure(c, const Offset(108, 126), 0.8);
    final arrow = Path()
      ..moveTo(216, 92)
      ..cubicTo(240, 74, 244, 58, 236, 44);
    c.drawPath(arrow, _inkLine);
    c.drawPath(
        Path()
          ..moveTo(224, 48)
          ..lineTo(236, 42)
          ..lineTo(240, 56),
        _inkLine);
  }

  void _sleep(Canvas c) {
    // Night, for the lessons about sleep.
    final centre = Offset(_w * 0.42, 88);
    c.drawCircle(centre, 42, _fill(palette.plumSoft));
    c.drawCircle(Offset(centre.dx + 20, centre.dy - 12), 40,
        _fill(palette.paper));
    c.drawPath(
        _blob(const Rect.fromLTRB(170, 120, 292, 156), squash: 0.5),
        _fill(palette.clay));
    for (final star in const [
      Offset(228, 52),
      Offset(258, 78),
      Offset(286, 44),
      Offset(196, 40),
    ]) {
      c.drawCircle(star, 3.4, _fill(palette.apricot));
    }
  }

  void _safety(Canvas c) {
    // The thing you do to feel safe, drawn as a shield with a handle.
    final shield = Path()
      ..moveTo(160, 40)
      ..cubicTo(186, 54, 208, 56, 226, 58)
      ..cubicTo(226, 108, 210, 138, 160, 158)
      ..cubicTo(110, 138, 94, 108, 94, 58)
      ..cubicTo(112, 56, 134, 54, 160, 40)
      ..close();
    c.drawPath(shield, _fill(palette.apricotSoft));
    c.drawPath(shield, _inkLine);
    c.drawCircle(const Offset(160, 96), 18, _fill(palette.plum));
    _dots(c, const Rect.fromLTRB(40, 46, 88, 120), 5,
        palette.plum.withValues(alpha: 0.2), 2);
  }

  void _values(Canvas c) {
    // A compass: the direction you would go if the fear were not voting.
    final centre = Offset(_w * 0.5, 96);
    const r = 52.0;
    c.drawCircle(centre, r, _fill(palette.bright));
    c.drawCircle(centre, r, _inkLine);
    final needle = Path()
      ..moveTo(centre.dx + 26, centre.dy - 34)
      ..lineTo(centre.dx + 4, centre.dy + 4)
      ..lineTo(centre.dx - 24, centre.dy + 30)
      ..lineTo(centre.dx - 2, centre.dy - 6)
      ..close();
    c.drawPath(needle, _fill(palette.apricot));
    c.drawPath(needle, _inkLine..strokeWidth = 3);
    c.drawCircle(centre, 5, _fill(palette.plum));
    for (var i = 0; i < 8; i++) {
      final a = i / 8 * math.pi * 2;
      c.drawCircle(
          Offset(centre.dx + math.cos(a) * (r + 14),
              centre.dy + math.sin(a) * (r + 14)),
          2.6,
          _fill(palette.plum.withValues(alpha: 0.5)));
    }
  }

  void _bodyScan(Canvas c) {
    // The body as a column of points: where attention goes, one place at a time.
    final centre = Offset(_w * 0.44, 100);
    c.drawPath(
        _blob(const Rect.fromLTRB(108, 34, 176, 168), squash: 0.3),
        _fill(palette.clay.withValues(alpha: 0.6)));
    for (var i = 0; i < 6; i++) {
      c.drawCircle(Offset(centre.dx, 48.0 + i * 22),
          i == 2 ? 7 : 4.2,
          _fill(i == 2 ? palette.apricot : palette.plum.withValues(alpha: 0.55)));
    }
    _arcs(c, Offset(centre.dx + 8, 92), -math.pi * 0.4, math.pi * 0.8, 26, 2);
  }

  void _uncertainty(Canvas c) {
    // Two roads out of the same place, and no sign telling you which.
    final fork = Path()
      ..moveTo(56, 156)
      ..cubicTo(96, 128, 120, 108, 140, 84);
    c.drawPath(fork, _inkLine);
    c.drawPath(
        Path()
          ..moveTo(140, 84)
          ..cubicTo(168, 96, 196, 116, 240, 140),
        _thinLine);
    c.drawPath(
        Path()
          ..moveTo(140, 84)
          ..cubicTo(176, 68, 210, 60, 258, 52),
        _inkLine);
    c.drawCircle(const Offset(140, 84), 8, _fill(palette.apricot));
    _dots(c, const Rect.fromLTRB(40, 46, 120, 104), 6,
        palette.plum.withValues(alpha: 0.2), 2);
  }

  void _emptyPaper(Canvas c) {
    // Nothing written yet: a page and a pencil.
    final page = Rect.fromLTRB(88, 40, 226, 156);
    c.drawRRect(RRect.fromRectAndRadius(page, const Radius.circular(10)),
        _fill(palette.bright));
    c.drawRRect(RRect.fromRectAndRadius(page, const Radius.circular(10)),
        _inkLine..strokeWidth = 3.4);
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(104, 66.0 + i * 22), Offset(210, 66.0 + i * 22),
          _thinLine);
    }
    c.drawPath(
        Path()
          ..moveTo(244, 116)
          ..lineTo(268, 92)
          ..lineTo(282, 106)
          ..lineTo(258, 130)
          ..close(),
        _fill(palette.apricot));
    c.drawPath(
        Path()
          ..moveTo(244, 116)
          ..lineTo(258, 130),
        _inkLine..strokeWidth = 3);
  }

  void _sunrise(Canvas c) {
    _sun(c, const Offset(_w * 0.5, 122), 34);
    final hill = Path()
      ..moveTo(-10, 176)
      ..cubicTo(70, 132, 150, 168, 220, 138)
      ..cubicTo(262, 120, 292, 136, _w + 10, 128)
      ..lineTo(_w + 10, _h + 10)
      ..lineTo(-10, _h + 10)
      ..close();
    c.drawPath(hill, _fill(palette.olive.withValues(alpha: 0.35)));
    for (var i = 0; i < 5; i++) {
      final a = math.pi + i / 4 * math.pi;
      c.drawLine(
          Offset(_w * 0.5 + math.cos(a) * 52, 122 + math.sin(a) * 52),
          Offset(_w * 0.5 + math.cos(a) * 66, 122 + math.sin(a) * 66),
          _thinLine);
    }
  }

  void _openDoor(Canvas c) {
    // A door left open, and the light on the floor.
    final frame = Rect.fromLTRB(112, 34, 216, 156);
    c.drawRect(frame, _fill(palette.apricotSoft));
    c.drawRect(frame, _inkLine);
    final door = Path()
      ..moveTo(216, 34)
      ..lineTo(268, 52)
      ..lineTo(268, 140)
      ..lineTo(216, 156)
      ..close();
    c.drawPath(door, _fill(palette.clay));
    c.drawPath(door, _inkLine..strokeWidth = 3.4);
    final light = Path()
      ..moveTo(216, 156)
      ..lineTo(268, 140)
      ..lineTo(300, 168)
      ..lineTo(216, 176)
      ..close();
    c.drawPath(light, _fill(palette.apricot.withValues(alpha: 0.45)));
    c.drawCircle(const Offset(228, 98), 4, _fill(palette.plum));
  }

  void _knot(Canvas c) {
    // A knot that loosens when you stop pulling.
    final path = Path()
      ..moveTo(96, 60)
      ..cubicTo(170, 40, 220, 90, 180, 112)
      ..cubicTo(140, 134, 96, 96, 130, 76)
      ..cubicTo(160, 58, 226, 74, 232, 118);
    c.drawPath(path, _inkLine..strokeWidth = 4.4);
    c.drawCircle(const Offset(96, 60), 7, _fill(palette.apricot));
    c.drawCircle(const Offset(232, 118), 7, _fill(palette.plum));
    _dots(c, const Rect.fromLTRB(240, 40, 296, 88), 5,
        palette.plum.withValues(alpha: 0.2), 2);
  }

  void _calendar(Canvas c) {
    // One day, marked: the check-in.
    final page = Rect.fromLTRB(96, 44, 224, 150);
    c.drawRRect(RRect.fromRectAndRadius(page, const Radius.circular(12)),
        _fill(palette.bright));
    c.drawRRect(RRect.fromRectAndRadius(page, const Radius.circular(12)),
        _inkLine..strokeWidth = 3.4);
    c.drawLine(const Offset(96, 74), const Offset(224, 74), _inkLine..strokeWidth = 3);
    c.drawCircle(const Offset(126, 96), 9, _fill(palette.apricot));
    for (var i = 0; i < 3; i++) {
      c.drawCircle(Offset(160.0 + i * 22, 96), 4, _fill(palette.clay));
      c.drawCircle(Offset(126.0 + i * 22, 122), 4, _fill(palette.clay));
    }
    _sun(c, const Offset(254, 52), 16);
  }

  @override
  bool shouldRepaint(ScenePainter old) =>
      old.scene != scene || old.palette != palette || old.ground != ground;
}

/// A faint dot grid, for the paper behind a hero panel.
class PaperGrain extends StatelessWidget {
  const PaperGrain({super.key, this.spacing = 22, this.opacity = 0.10});
  final double spacing;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _GrainPainter(
          color: AppPalette.of(context).plum.withValues(alpha: opacity),
          spacing: spacing,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter({required this.color, required this.spacing});
  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = spacing / 2; y < size.height; y += spacing) {
      for (var x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GrainPainter old) =>
      old.color != color || old.spacing != spacing;
}
