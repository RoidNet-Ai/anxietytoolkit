import 'package:flutter/widgets.dart';

/// The tablet type scale.
///
/// Every screen is set in the phone type scale. On a 12.9" plate that reads as
/// a page laid out for a tablet and set in phone type: the arrangement has room
/// the words do not use. This lifts every text style by one factor, in one
/// place, once the shortest side is a tablet's, so a screen does not have to
/// remember to grow its own copy.
const double kPlateTypeScale = 1.3;

/// Below this shortest side a screen is a phone and keeps the phone scale.
const double kPlateMinShortSide = 600;

/// Wraps [child] in the tablet type scale when the screen is a tablet.
Widget plateText(BuildContext context, Widget child) {
  final media = MediaQuery.of(context);
  if (media.size.shortestSide < kPlateMinShortSide) return child;
  return MediaQuery(
    data: media.copyWith(textScaler: _PlateTextScaler(media.textScaler)),
    child: child,
  );
}

/// The plate's own type lift, composed onto the reader's setting.
///
/// This used to be `TextScaler.linear(kPlateTypeScale)`, which replaced the
/// reader's text size outright: on a tablet a reader at 2.0 was shrunk to 1.3
/// and a reader at 1.0 was enlarged to 1.3. The lift is meant to sit on top of
/// the size the reader has chosen, so it multiplies instead: 1.0 -> 1.3,
/// 1.3 -> 1.69, 2.0 -> 2.6. Nothing is ever scaled down.
class _PlateTextScaler extends TextScaler {
  const _PlateTextScaler(this._inner);

  final TextScaler _inner;

  @override
  double scale(double fontSize) => _inner.scale(fontSize * kPlateTypeScale);

  // REQUIRED, not dead code. On Flutter 3.50.3 TextScaler declares
  // `textScaleFactor` as a member a subclass must implement: deleting this
  // getter makes _PlateTextScaler non-abstract with a missing implementation and
  // the whole tree stops compiling (non_abstract_class_inherits_abstract_member).
  // The analyzer reports it as deprecated_member_use, which is true and cannot be
  // avoided while the interface still declares it - so it carries a named ignore
  // rather than being removed. Removing it is what broke this branch on 26
  // December, and the failure named the exact member.
  // ignore: deprecated_member_use
  @override
  double get textScaleFactor => _inner.textScaleFactor * kPlateTypeScale;

  @override
  bool operator ==(Object other) =>
      other is _PlateTextScaler && other._inner == _inner;

  @override
  int get hashCode => Object.hash(_PlateTextScaler, _inner);
}

/// How wide a page's text block runs on a tablet.
///
/// A plate is 1366 points wide; a line of body copy that wide is hard to read
/// and a chip grid that wide leaves ragged gaps. The block keeps a column and
/// the plate keeps its margins.
const double kPlateColumnWidth = 980;

/// A page's scrolling body.
///
/// On a phone this is the list the app has always shown: content from the top,
/// scrolling when it runs past the screen. On a tablet the same content is
/// centred in the plate when it fits, because a block pinned to the top of a
/// 1366-point screen leaves the lower half bare, and scrolls from the top when
/// it does not fit.
Widget plateBody(
  BuildContext context, {
  required List<Widget> children,
  EdgeInsets padding = EdgeInsets.zero,
  double columnWidth = kPlateColumnWidth,
}) {
  final tablet = MediaQuery.sizeOf(context).shortestSide >= kPlateMinShortSide;
  if (!tablet) return ListView(padding: padding, children: children);
  return LayoutBuilder(
    builder: (context, constraints) {
      return SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - padding.vertical)
                .clamp(0.0, double.infinity),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: columnWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A page whose body runs in two columns on a tablet.
///
/// The header stays full width, [left] and [right] are laid side by side above
/// [footer]. A phone gets the same children in one list, in order, so nothing
/// about the phone layout moves.
Widget plateSplit(
  BuildContext context, {
  required List<Widget> header,
  required List<Widget> left,
  required List<Widget> right,
  List<Widget> footer = const [],
  EdgeInsets padding = EdgeInsets.zero,
  double columnWidth = 1240,
  double gutter = 24,
}) {
  final tablet = MediaQuery.sizeOf(context).shortestSide >= kPlateMinShortSide;
  if (!tablet) {
    return ListView(
      padding: padding,
      children: [...header, ...left, ...right, ...footer],
    );
  }
  return LayoutBuilder(
    builder: (context, constraints) {
      return SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - padding.vertical)
                .clamp(0.0, double.infinity),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: columnWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...header,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: left,
                        ),
                      ),
                      SizedBox(width: gutter),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: right,
                        ),
                      ),
                    ],
                  ),
                  ...footer,
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
