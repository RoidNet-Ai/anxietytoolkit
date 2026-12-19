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
  String price = r'$49.99',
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
        'priceString': price,
        'currencyCode': 'USD',
        'productCategory': 'NON_SUBSCRIPTION',
      },
      'presentedOfferingContext': {'offeringIdentifier': 'default'},
    });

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
