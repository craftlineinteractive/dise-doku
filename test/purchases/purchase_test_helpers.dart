import 'dart:async';

import 'package:clock/clock.dart';
import 'package:disedoku/core/feedback/app_game_events.dart';
import 'package:disedoku/core/feedback/game_events.dart';
import 'package:disedoku/core/purchases/fake_purchase_gateway.dart';
import 'package:disedoku/core/purchases/product_catalog.dart';
import 'package:disedoku/core/purchases/purchase_grant_service.dart';
import 'package:disedoku/core/purchases/purchase_models.dart';
import 'package:disedoku/core/purchases/purchase_providers.dart';
import 'package:disedoku/core/purchases/purchase_service.dart';
import 'package:disedoku/core/purchases/receipt_validator.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/fakes.dart';

class MutableClock {
  MutableClock(this.now);
  DateTime now;
  void advance(Duration duration) => now = now.add(duration);
  Clock get clock => Clock(() => now);
}

PurchaseRecord testRecord({
  required ProductSpec spec,
  required String purchaseId,
  RecordStatus status = RecordStatus.purchased,
  bool pendingComplete = true,
  String? errorMessage,
}) => PurchaseRecord(
  productId: spec.id,
  purchaseId: purchaseId,
  transactionDate: '2026-12-17T12:00:00.000Z',
  status: status,
  verification: const PurchaseVerification(
    localVerificationData: 'local',
    serverVerificationData: 'server',
    source: 'test_store',
  ),
  pendingComplete: status == RecordStatus.pending ? false : pendingComplete,
  errorMessage: errorMessage,
);

class AlwaysFailValidator implements ReceiptValidator {
  const AlwaysFailValidator();
  @override
  Future<bool> verify(PurchaseRecord record) async => false;
}

/// Fake gateway whose `complete` calls [onComplete] and can be held open.
class HookedGateway extends FakePurchaseGateway {
  HookedGateway({
    super.store,
    this.onComplete,
    this.holdBuy = false,
    this.startResult = true,
  });

  final void Function(PurchaseRecord record)? onComplete;
  final bool holdBuy;
  final bool startResult;
  final List<PurchaseRecord> completeOrder = [];
  Completer<bool>? buyCompleter;

  @override
  Future<bool> buy(ProductSpec spec) async {
    startedBuyProductIds.add(spec.id);
    if (holdBuy) {
      buyCompleter = Completer<bool>();
      return buyCompleter!.future;
    }
    if (!startResult) return false;
    return super.buy(spec);
  }

  @override
  Future<void> complete(PurchaseRecord record) async {
    onComplete?.call(record);
    completeOrder.add(record);
    await super.complete(record);
  }
}

class SilentGateway extends FakePurchaseGateway {
  int buyCalls = 0;
  bool startResult = true;

  @override
  Future<bool> buy(ProductSpec spec) async {
    buyCalls++;
    startedBuyProductIds.add(spec.id);
    return startResult;
  }
}

class PurchaseHarness {
  PurchaseHarness({
    MemoryJsonStore? store,
    DateTime? now,
    PlayerProfile? profile,
    FakePurchaseGateway? gateway,
    ReceiptValidator? validator,
    Duration restoreSettle = Duration.zero,
    Duration lockTimeout = const Duration(seconds: 30),
    GameEvents? events,
  }) : store = store ?? MemoryJsonStore(),
       time = MutableClock(now ?? DateTime.utc(2026, 12, 17, 12)),
       gateway = gateway ?? FakePurchaseGateway(),
       events = events ?? FakeGameEvents() {
    this.validator = validator ?? const LocalReceiptValidator();
    container = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(this.store),
        clockProvider.overrideWithValue(time.clock),
        initialProfileProvider.overrideWithValue(
          profile ?? PlayerProfile.fresh(time.now),
        ),
        purchaseGatewayProvider.overrideWithValue(this.gateway),
        receiptValidatorProvider.overrideWithValue(this.validator),
        gameEventsProvider.overrideWithValue(this.events),
        purchaseServiceProvider.overrideWith((ref) {
          final created = PurchaseService(
            ref: ref,
            gateway: this.gateway,
            validator: this.validator,
            grants: PurchaseGrantService(ref),
            events: this.events,
            onWarning: warnings.add,
            restoreSettle: restoreSettle,
            lockTimeout: lockTimeout,
          );
          ref.onDispose(created.dispose);
          return created;
        }),
      ],
    );
    service = container.read(purchaseServiceProvider);
    _outcomesSub = service.outcomes.listen(outcomes.add);
  }

  final MemoryJsonStore store;
  final MutableClock time;
  final FakePurchaseGateway gateway;
  final GameEvents events;
  late final ReceiptValidator validator;
  late final ProviderContainer container;
  late final PurchaseService service;
  final List<PurchaseOutcome> outcomes = [];
  final List<String> warnings = [];
  StreamSubscription<PurchaseOutcome>? _outcomesSub;

  PlayerProfile get profile => container.read(profileProvider);

  Future<void> start() => service.start();

  Future<void> emit(List<PurchaseRecord> records) async {
    gateway.emitRecords(records);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    await service.waitIdle();
  }

  Future<void> emitOne(PurchaseRecord record) => emit([record]);

  Future<void> deliverSuccess(ProductSpec spec, {String? id}) async {
    await emitOne(testRecord(spec: spec, purchaseId: id ?? 'pid-${spec.id}'));
  }

  void dispose() {
    unawaited(_outcomesSub?.cancel());
    container.dispose();
  }
}
