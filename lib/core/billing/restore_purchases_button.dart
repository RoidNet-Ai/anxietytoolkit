import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import 'billing.dart';

/// The distinct "Restore Purchases" button (Apple Guideline 3.1.1).
///
/// Shown in Settings and on both paywall screens. Restore starts only
/// when the user taps this button, never automatically at launch.
/// The result is said in plain words: restored, no previous purchase,
/// or an error the user can retry.
class RestorePurchasesButton extends ConsumerStatefulWidget {
  const RestorePurchasesButton({super.key, this.onRestored});

  /// Called after a successful restore (the paywall goes home).
  final VoidCallback? onRestored;

  @override
  ConsumerState<RestorePurchasesButton> createState() =>
      _RestorePurchasesButtonState();
}

class _RestorePurchasesButtonState
    extends ConsumerState<RestorePurchasesButton> {
  bool _busy = false;

  Future<void> _tap() async {
    if (_busy) return;
    setState(() => _busy = true);
    final outcome = await ref.read(billingProvider.notifier).restore();
    if (!mounted) return;
    setState(() => _busy = false);
    final message = switch (outcome) {
      RestoreOutcome.restored => context.tr('restoreSuccess'),
      RestoreOutcome.none => context.tr('restoreNone'),
      RestoreOutcome.error => context.tr('restoreError'),
    };
    // A dialog, not a passing SnackBar: the result stays on screen
    // until the user taps OK, so nobody can miss what happened.
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('restorePurchases')),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('ok')),
          ),
        ],
      ),
    );
    if (outcome == RestoreOutcome.restored) widget.onRestored?.call();
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: const ValueKey('restorePurchasesButton'),
      onPressed: _busy ? null : _tap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        side: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      icon: _busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : const Icon(Icons.restore),
      label: Text(context.tr('restorePurchases')),
    );
  }
}
