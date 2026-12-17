import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/purchases/fake_purchase_gateway.dart';
import '../../core/purchases/product_catalog.dart';
import '../../core/purchases/purchase_providers.dart';
import '../../features/hearts/application/hearts_controller.dart';
import '../../features/profile/application/profile_controller.dart';
import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/layout/page_header.dart';

/// Debug-only purchase lab: fake store outcomes, startup delivery, profile
/// purchase state and reset buttons. Reach it at `/dev/purchase-lab`.
class PurchaseLabPage extends ConsumerStatefulWidget {
  const PurchaseLabPage({super.key});

  @override
  ConsumerState<PurchaseLabPage> createState() => _PurchaseLabPageState();
}

class _PurchaseLabPageState extends ConsumerState<PurchaseLabPage> {
  final TextEditingController _pendingSeconds = TextEditingController(
    text: '3',
  );
  String _selectedId = kProductCatalog.first.id;
  bool? _available;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  @override
  void dispose() {
    _pendingSeconds.dispose();
    super.dispose();
  }

  ProductSpec get _selected => productSpecById(_selectedId)!;
  FakePurchaseGateway? _fakeGateway() {
    final gateway = ref.read(purchaseGatewayProvider);
    return gateway is FakePurchaseGateway ? gateway : null;
  }

  Future<void> _refreshStatus() async {
    final available = await ref.read(purchaseGatewayProvider).isAvailable();
    if (!mounted) return;
    setState(() => _available = available);
  }

  Future<void> _trigger(FakeOutcome outcome) async {
    final gateway = _fakeGateway();
    if (gateway == null) return;
    final seconds = int.tryParse(_pendingSeconds.text.trim())?.clamp(0, 60);
    await gateway.trigger(
      outcome,
      _selected,
      pendingSeconds: seconds,
    );
    if (outcome == FakeOutcome.storeUnavailable) {
      ref.invalidate(storeProductsProvider);
    }
    await _refreshStatus();
    if (!mounted) return;
    setState(() => _message = 'Triggered ${outcome.name} for ${_selected.id}');
  }

  Future<void> _deliverAtNextStartup() async {
    final gateway = _fakeGateway();
    if (gateway == null) return;
    await gateway.deliverAtNextStartup(_selected);
    if (!mounted) return;
    setState(
      () => _message = 'Queued ${_selected.id} for the next startup',
    );
  }

  Future<void> _resetEntitlements() async {
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .commit(
          profile.copyWith(
            adsRemoved: false,
            entitlementsOwned: const {},
            processedPurchaseIds: const [],
            purchaseCount: 0,
          ),
        );
    _fakeGateway()?.clearFakeOwnership();
    await ref.read(profileProvider.notifier).flush();
    if (mounted) setState(() => _message = 'Entitlements reset');
  }

  Future<void> _resetUnlimitedHearts() async {
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .commit(
          profile.copyWith(
            hearts: profile.hearts.copyWith(unlimitedUntilUtc: null),
          ),
        );
    ref.read(heartsProvider.notifier).sync();
    await ref.read(profileProvider.notifier).flush();
    if (mounted) setState(() => _message = 'Unlimited hearts reset');
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final mode = ref.watch(purchaseModeProvider);
    final catalog = ref.watch(storeProductsProvider);
    final products = catalog.when(
      data: (result) => result.products,
      loading: () => const [],
      error: (_, _) => const [],
    );
    final byId = {for (final product in products) product.spec.id: product};
    final fake = _fakeGateway();
    final computedAvailable = fake?.available ?? _available;
    final isFake = fake != null;
    final purchaseJson = {
      'processedPurchaseIds': [
        for (final purchase in profile.processedPurchaseIds) purchase.toJson(),
      ],
      'entitlements': {
        'removeAds': profile.adsRemoved,
        'owned': profile.entitlementsOwned.toList()..sort(),
      },
      'stats': {'purchaseCount': profile.purchaseCount},
      'heartsUnlimitedUntilUtc': profile.hearts.unlimitedUntilUtc,
    };

    return GameScaffold(
      topBar: PageHeader(
        title: 'Purchase lab',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'mode ${mode.name} · store '
              '${computedAvailable == true ? 'available' : 'unavailable'} · '
              'catalog ${catalog.hasValue ? '${products.length} products' : 'loading'}',
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
            if (!isFake) ...[
              const SizedBox(height: 6),
              const Text(
                'Fake outcomes need --dart-define=PURCHASE_MODE=fake in a '
                'debug build.',
                style: TextStyle(fontSize: 12, color: Colors.red),
              ),
            ],
            const SizedBox(height: 8),
            Material(
              color: Colors.white,
              child: DropdownButton<String>(
                key: const ValueKey('purchase-lab-product'),
                isExpanded: true,
                value: _selectedId,
                items: [
                  for (final spec in kProductCatalog)
                    DropdownMenuItem(
                      value: spec.id,
                      child: Text(
                        '${spec.id} · ${byId[spec.id]?.priceLabel ?? 'no price'}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _selectedId = value);
                },
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Products',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            for (final spec in kProductCatalog)
              Text(
                '${spec.id} · ${byId[spec.id]?.priceLabel ?? 'unavailable'}',
                style: const TextStyle(fontSize: 12),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pending seconds',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                SizedBox(
                  width: 64,
                  child: Material(
                    color: Colors.white,
                    child: TextField(
                      key: const ValueKey('purchase-lab-pending-seconds'),
                      controller: _pendingSeconds,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(isDense: true),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final outcome in FakeOutcome.values) ...[
              GameButton(
                key: ValueKey('purchase-lab-${outcome.name}'),
                label: outcome.name,
                size: GameButtonSize.small,
                expand: true,
                variant: GameButtonVariant.secondary,
                isDisabled: !isFake,
                onPressed: isFake ? () => _trigger(outcome) : null,
              ),
              const SizedBox(height: 6),
            ],
            GameButton(
              key: const ValueKey('purchase-lab-next-startup'),
              label: 'Deliver at next startup',
              size: GameButtonSize.small,
              expand: true,
              isDisabled: !isFake,
              onPressed: isFake ? _deliverAtNextStartup : null,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GameButton(
                    key: const ValueKey('purchase-lab-reset-entitlements'),
                    label: 'Reset entitlements',
                    size: GameButtonSize.small,
                    expand: true,
                    variant: GameButtonVariant.danger,
                    onPressed: _resetEntitlements,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GameButton(
                    key: const ValueKey('purchase-lab-reset-hearts'),
                    label: 'Reset unlimited hearts',
                    size: GameButtonSize.small,
                    expand: true,
                    variant: GameButtonVariant.danger,
                    onPressed: _resetUnlimitedHearts,
                  ),
                ),
              ],
            ),
            if (_message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _message,
                key: const ValueKey('purchase-lab-message'),
                style: const TextStyle(fontSize: 12),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'processedPurchaseIds (${profile.processedPurchaseIds.length}) · '
              'entitlements removeAds=${profile.adsRemoved} '
              'owned=${profile.entitlementsOwned.toList()..sort()} · '
              'purchaseCount=${profile.purchaseCount}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            const Text(
              'purchase profile JSON',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            SelectableText(
              const JsonEncoder.withIndent('  ').convert(purchaseJson),
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
