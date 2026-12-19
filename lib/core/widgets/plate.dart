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
    data: media.copyWith(textScaler: TextScaler.linear(kPlateTypeScale)),
    child: child,
  );
}
