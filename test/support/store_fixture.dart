import 'dart:io';

import 'package:anxietytoolkit/core/billing/billing.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// A store package shaped exactly like the one RevenueCat hands the app, with
/// the identifiers this app's RevenueCat project actually serves.
///
/// Shared by the paywall render test and the store captures: a capture of the
/// paywall has to render the real product, or the listing image sells a version
/// of the app that says it cannot be bought.
Package lifetimePackage({
  String identifier = 'pro_lifetime',
  String? price,
  String title = 'Pro Lifetime',
}) =>
    Package.fromJson({
      'identifier': r'$rc_lifetime',
      'packageType': 'LIFETIME',
      'product': {
        'identifier': identifier,
        'description': 'Every lesson, every tool',
        'title': title,
        'price': 49.99,
        'priceString': price ?? lifetimePriceFromStoreDocs(),
        'currencyCode': 'USD',
        'productCategory': 'NON_SUBSCRIPTION',
      },
      'presentedOfferingContext': {'offeringIdentifier': 'default'},
    });

/// The price this app actually sells at, read from the repo's own store
/// record instead of a number typed into a test.
///
/// A store screenshot with a price that is not the price is worse than one with
/// no price: it is a number a buyer can hold the app to. The capture asserts
/// the frame shows exactly this, so a price change that misses the fixture
/// fails the set instead of shipping.
String lifetimePriceFromStoreDocs([String path = 'store/app_review_notes.txt']) {
  final text = File(path).readAsStringSync();
  final match = RegExp(r'pro_lifetime\s*-\s*non-consumable,\s*USD\s*([0-9.]+)')
      .firstMatch(text);
  if (match == null) {
    throw StateError('no pro_lifetime price recorded in $path');
  }
  return '\$${match.group(1)}';
}

Offering defaultOffering(Package package) =>
    Offering('default', 'Default', const {}, [package], lifetime: package);

class StubBilling extends BillingNotifier {
  StubBilling(this.stub);
  final BillingState stub;

  @override
  BillingState build() => stub;

  /// The sheet asks for fresh offerings when it opens. A test has no store to
  /// ask, and the state it was handed is the answer.
  @override
  Future<void> refreshOfferings() async {}
}
