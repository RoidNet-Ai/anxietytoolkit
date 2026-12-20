import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/illustration.dart';
import '../../core/billing/billing.dart';
import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';

/// One payment, no subscription. Shown once after onboarding, and from a
/// locked lesson. Closing this first paywall immediately shows the real
/// discount offer ([discount] = true, product pro_lifetime_discount on Play, pro_lifetime_offer on Apple);
/// closing the discount goes home. The discount product is never sold as
/// the main offer, and the main product is never sold as the discount.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.discount = false});
  final bool discount;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      if (!ref.read(billingProvider).configured) return;
      ref.read(billingProvider.notifier).refreshOfferings();
    });
  }

  void _close() {
    if (widget.discount) {
      context.go('/home');
    } else {
      context.pushReplacement('/paywall-discount');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final billing = ref.watch(billingProvider);
    final package = billing.packageFor(widget.discount
        ? BillingConfig.lifetimeDiscount
        : BillingConfig.lifetime);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: context.tr('close'),
            onPressed: _close,
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const ScenePanel(scene: Scene.openDoor, height: 170),
            const SizedBox(height: 18),
            Text(
                context.tr(widget.discount ? 'discountTitle' : 'paywallTitle'),
                style: theme.textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text(context.tr(widget.discount ? 'discountSub' : 'paywallSub'),
                style: theme.textTheme.bodyLarge),
            const SizedBox(height: 22),
            for (final k in const [
              'paywallBullet1',
              'paywallBullet2',
              'paywallBullet3',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle,
                        color: theme.colorScheme.primary, size: 26),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(
                            context.tr(k, {
                              'n': context.d('$lessonCount'),
                            }),
                            style: theme.textTheme.bodyLarge)),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            if (package == null) ...[
              Text(
                billing.loading
                    ? context.tr('paywallLoading')
                    : context.tr('paywallError'),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: billing.loading
                    ? null
                    : () =>
                        ref.read(billingProvider.notifier).refreshOfferings(),
                child: Text(context.tr('paywallRetry')),
              ),
            ] else
              FilledButton(
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        final ok = await ref
                            .read(billingProvider.notifier)
                            .buy(package);
                        if (!mounted) return;
                        setState(() => _busy = false);
                        if (ok && context.mounted) context.go('/home');
                      },
                child: Text(
                  // The price is the storefront's, and it is not the same in
                  // every country. When the store has not filled it in yet the
                  // button says what it sells without a number, which is also
                  // what a screenshot of it can honestly show.
                  package.storeProduct.priceString.isEmpty
                      ? context.tr(
                          widget.discount ? 'discountCta' : 'paywallCta')
                      : '${context.tr(widget.discount ? 'discountCta' : 'paywallCta')} · '
                          '${context.d(package.storeProduct.priceString)}',
                ),
              ),
            if (package != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                // The store's own product name, as the store shows it, so the
                // frame carries what is being sold even when the price is the
                // storefront's to fill in.
                child: Text(
                  package.storeProduct.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _busy
                  ? null
                  : () async {
                      await ref.read(billingProvider.notifier).restore();
                      if (context.mounted &&
                          ref.read(billingProvider).pro) {
                        context.go('/home');
                      }
                    },
              child: Text(context.tr('paywallRestore')),
            ),
            TextButton(
              onPressed: _close,
              child: Text(context
                  .tr(widget.discount ? 'discountLater' : 'paywallLater')),
            ),
          ],
        ),
      ),
    );
  }
}
