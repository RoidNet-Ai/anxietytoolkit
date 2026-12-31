import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../state/app_state.dart';

/// RevenueCat public SDK keys. They ship in the app (see below); a build can
/// still override them with `--dart-define=RC_ANDROID_KEY=goog_xxx`.
/// Fail-closed: when RevenueCat init fails the free tier stays open and paid
/// days stay locked for non-subscribers. A cached entitlement still unlocks.
/// Billing failure must never unlock everything.
class BillingConfig {
  BillingConfig._();

  /// This app's own RevenueCat project (RoidNet, read 2026-12-17). A public
  /// SDK key is made to ship inside the app: it can only read this project's
  /// offerings, never the account. So a build needs no extra input and no
  /// secret, and `--dart-define` still overrides it for a test-store build.
  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');
  static const String _androidBuiltIn = 'goog_IGvmEOsCkxNoDTkuzxyqXrZiIrv';
  static const String _iosBuiltIn = 'appl_CtYVPHtlmcDpQRJzSQDtwXepUea';

  /// An empty `--dart-define` (a workflow passing an unset secret) must not
  /// blank the key: it falls back to the built-in one.
  static const String androidKey =
      _androidDefine == '' ? _androidBuiltIn : _androidDefine;
  static const String iosKey = _iosDefine == '' ? _iosBuiltIn : _iosDefine;

  /// Entitlement identifier configured in RevenueCat.
  static const String entitlement = 'pro';

  /// Offering identifier of the one-time welcome offer (optional).
  static const String welcomeOffering = 'welcome';

  static String get apiKey {
    if (kIsWeb) return '';
    return defaultTargetPlatform == TargetPlatform.iOS ? iosKey : androidKey;
  }

  /// This app sells one thing: a one-time unlock of every lesson
  /// (and removal of all ads).
  /// Product id (Play, App Store and RevenueCat must match):
  static const String lifetime = 'pro_lifetime';

  /// The discount product shown when the first paywall is closed
  /// (owner rule 2026-12-15). Same unlock, lower one-time price.
  /// Play product id.
  static const String lifetimeDiscount = 'pro_lifetime_discount';

  /// Apple product id for the lifetime discount. The plain
  /// pro_lifetime_discount id is burned on App Store Connect (a V1-only
  /// CREATED record that no API route can complete or delete), so Apple
  /// carries the same offer as pro_lifetime_offer; Play keeps
  /// pro_lifetime_discount. packageFor matches both. Same fix as
  /// sleepresetcoach.
  static const String lifetimeDiscountApple = 'pro_lifetime_offer';

  /// The Apple alias for [productId], if it has one.
  static String? aliasFor(String productId) =>
      productId == lifetimeDiscount ? lifetimeDiscountApple : null;
}

/// What a user-tapped restore found, so the UI can say it in plain words.
enum RestoreOutcome { restored, none, error }

class BillingState {
  const BillingState({
    this.configured = false,
    this.pro = false,
    this.current,
    this.welcome,
    this.loading = false,
    this.error,
  });

  final bool configured;
  final bool pro;
  final Offering? current;
  final Offering? welcome;
  final bool loading;
  final String? error;

  /// True when free-tier limits and paywalls apply. Fail-closed: gating
  /// does not depend on RevenueCat being configured or reachable.
  bool get gating => !pro;

  /// The package selling [productId], searched in the current and the
  /// welcome offerings so the discount product is found wherever the
  /// store setup placed it. Null means the price is not available yet.
  Package? packageFor(String productId) {
    for (final offering in [current, welcome]) {
      for (final pkg in offering?.availablePackages ?? const <Package>[]) {
        final id = pkg.storeProduct.identifier;
        // Apple identifiers carry the bundle prefix
        // (com.roidnet.anxietytoolkit.pro_lifetime); Play ones do not.
        // The discount product also matches its Apple alias
        // (pro_lifetime_offer), never the burned pro_lifetime_discount
        // Apple id.
        for (final wanted in [productId, BillingConfig.aliasFor(productId)]) {
          if (wanted == null) continue;
          if (id == wanted ||
              id.startsWith('$wanted:') ||
              id.endsWith('.$wanted')) {
            return pkg;
          }
        }
      }
    }
    return null;
  }

  BillingState copyWith({
    bool? configured,
    bool? pro,
    Offering? current,
    Offering? welcome,
    bool? loading,
    String? error,
    bool clearError = false,
  }) =>
      BillingState(
        configured: configured ?? this.configured,
        pro: pro ?? this.pro,
        current: current ?? this.current,
        welcome: welcome ?? this.welcome,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
      );
}

class BillingNotifier extends Notifier<BillingState> {
  static const _proKey = 'pro_cached';

  @override
  BillingState build() {
    final prefs = ref.watch(prefsProvider);
    Future.microtask(_init);
    return BillingState(pro: prefs.getBool(_proKey) ?? false);
  }

  Future<void> _init() async {
    final key = BillingConfig.apiKey;
    if (key.isEmpty) return;
    try {
      await Purchases.setLogLevel(LogLevel.debug);
      await Purchases.configure(PurchasesConfiguration(key));
      debugPrint('Billing: configured keyPrefix=${key.substring(0, 5)}');
      state = state.copyWith(configured: true);
      Purchases.addCustomerInfoUpdateListener(_apply);
      _apply(await Purchases.getCustomerInfo());
      await refreshOfferings();
    } catch (_) {
      state = state.copyWith(error: 'init');
    }
  }

  /// One RevenueCat entitlement covers subscriptions and lifetime.
  void _apply(CustomerInfo info) {
    final pro = info.entitlements.active.containsKey(BillingConfig.entitlement);
    ref.read(prefsProvider).setBool(_proKey, pro);
    state = state.copyWith(pro: pro);
  }

  Future<void> refreshOfferings() async {
    if (!state.configured) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final offerings = await Purchases.getOfferings();
      for (final o in offerings.all.values) {
        for (final pkg in o.availablePackages) {
          debugPrint('Billing: offering=${o.identifier} '
              'product=${pkg.storeProduct.identifier} '
              'price=${pkg.storeProduct.priceString}');
        }
      }
      if (offerings.all.isEmpty) {
        debugPrint('Billing: offerings EMPTY (no packages from store)');
      }
      state = state.copyWith(
        current: offerings.current,
        welcome: offerings.all[BillingConfig.welcomeOffering],
        loading: false,
      );
    } catch (e) {
      debugPrint('Billing: offerings failed $e');
      state = state.copyWith(loading: false, error: 'offerings');
    }
  }

  /// Returns true when the purchase unlocked pro.
  Future<bool> buy(Package package) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      state = state.copyWith(loading: false);
      return state.pro;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      state = state.copyWith(
        loading: false,
        error: code == PurchasesErrorCode.purchaseCancelledError
            ? null
            : 'purchase',
      );
      return false;
    }
  }

  /// Restores a previous purchase. Called ONLY from the explicit
  /// "Restore Purchases" button (Settings and the paywall); never
  /// automatically at launch (Apple Guideline 3.1.1).
  Future<RestoreOutcome> restore() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      if (!state.configured) {
        // Never leave the button spinning: init gets 10 seconds.
        await _init().timeout(const Duration(seconds: 10),
            onTimeout: () {});
      }
      if (!state.configured) {
        state = state.copyWith(loading: false, error: 'restore');
        return RestoreOutcome.error;
      }
      _apply(await Purchases.restorePurchases()
          .timeout(const Duration(seconds: 20)));
      state = state.copyWith(loading: false);
      return state.pro ? RestoreOutcome.restored : RestoreOutcome.none;
    } on PlatformException {
      state = state.copyWith(loading: false, error: 'restore');
      return RestoreOutcome.error;
    } catch (_) {
      state = state.copyWith(loading: false, error: 'restore');
      return RestoreOutcome.error;
    }
  }
}

final billingProvider =
    NotifierProvider<BillingNotifier, BillingState>(BillingNotifier.new);
