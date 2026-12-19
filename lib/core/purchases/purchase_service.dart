import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/application/profile_controller.dart';
import '../feedback/game_events.dart';
import 'product_catalog.dart';
import 'purchase_gateway.dart';
import 'purchase_grant_service.dart';
import 'purchase_models.dart';
import 'receipt_validator.dart';

/// Orchestrates the store stream: pending, error/cancel, verify, grant,
/// persist, then complete/consume. Also owns the one-at-a-time buy lock and
/// restore result.
class PurchaseService {
  PurchaseService({
    required this.ref,
    required this.gateway,
    required this.validator,
    required this.grants,
    required this.events,
    this.onWarning,
    this.restoreSettle = const Duration(milliseconds: 250),
    this.lockTimeout = const Duration(seconds: 30),
  });

  final Ref ref;
  final PurchaseGateway gateway;
  final ReceiptValidator validator;
  final PurchaseGrantService grants;
  final GameEvents events;
  final void Function(String message)? onWarning;
  final Duration restoreSettle;
  final Duration lockTimeout;

  final StreamController<PurchaseOutcome> _outcomes =
      StreamController<PurchaseOutcome>.broadcast();
  StreamSubscription<List<PurchaseRecord>>? _subscription;
  Future<void> _tail = Future<void>.value();
  bool _started = false;
  bool _disposed = false;
  bool _buying = false;
  String? _buyingProductId;
  Timer? _lockTimer;
  final Set<String> pendingProductIds = {};
  bool _restoring = false;
  int _restoreRestored = 0;
  int _lastRestoreCount = 0;

  int get lastRestoreCount => _lastRestoreCount;
  Stream<PurchaseOutcome> get outcomes => _outcomes.stream;

  void _warn(String message) => (onWarning ?? debugPrint)(message);
  bool get started => _started;
  bool get buying => _buying;
  bool get restoring => _restoring;
  String? get buyingProductId => _buyingProductId;

  /// Subscribes to the gateway stream immediately. Late purchase events from
  /// an earlier run arrive right after this subscription.
  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    _subscription = gateway.updates.listen(
      (records) {
        for (final record in records) {
          _enqueue(() => _handleRecord(record));
        }
      },
      onError: (Object error) {
        _warn('Purchases: stream error: $error');
      },
    );
  }

  void _enqueue(Future<void> Function() task) {
    _tail = _tail.then((_) async {
      try {
        await task();
      } catch (error) {
        _warn('Purchases: record failed: $error');
      }
    });
  }

  Future<void> waitIdle() async {
    while (true) {
      final current = _tail;
      await current;
      if (identical(current, _tail)) return;
    }
  }

  void _emit(PurchaseOutcome outcome) {
    if (!_disposed) _outcomes.add(outcome);
  }

  // ---- Buy lock -----------------------------------------------------------

  Future<bool> buy(ProductSpec spec) async {
    if (_disposed) return false;
    if (_buying) return false;
    _buying = true;
    _buyingProductId = spec.id;
    _lockTimer?.cancel();
    _lockTimer = Timer(lockTimeout, () {
      if (!_buying) return;
      _unlockBuy();
      _emit(const PurchaseFailedOutcome('Purchase timed out'));
    });
    try {
      if (!await gateway.isAvailable()) {
        _unlockBuy();
        _emit(const PurchaseFailedOutcome('Store not available'));
        return false;
      }
      final started = await gateway.buy(spec);
      if (!started) {
        _unlockBuy();
        _emit(const PurchaseFailedOutcome('Could not start purchase'));
        return false;
      }
      return true;
    } catch (error) {
      _unlockBuy();
      _emit(PurchaseFailedOutcome(error.toString()));
      return false;
    }
  }

  void _unlockBuy() {
    _lockTimer?.cancel();
    _lockTimer = null;
    _buying = false;
    _buyingProductId = null;
  }

  // ---- Record handling ----------------------------------------------------

  Future<void> _handleRecord(PurchaseRecord record) async {
    final event = PurchaseEvent.fromRecord(record);
    final spec = productSpecById(record.productId);
    if (spec == null) {
      _warn('Purchases: unknown product ${record.productId}; completing.');
      if (record.status != RecordStatus.pending &&
          record.status != RecordStatus.canceled) {
        await _safeComplete(record);
      }
      _unlockBuy();
      _emit(PurchaseIgnoredOutcome(record.productId));
      return;
    }

    switch (event) {
      case PurchasePending():
        pendingProductIds.add(spec.id);
        _unlockBuy();
        _emit(PurchasePendingOutcome(spec));
      case PurchaseCanceled():
        pendingProductIds.remove(spec.id);
        _unlockBuy();
        _emit(const PurchaseCanceledOutcome());
      case PurchaseFailed(:final reason):
        pendingProductIds.remove(spec.id);
        _unlockBuy();
        if (record.pendingComplete) await _safeComplete(record);
        _emit(PurchaseFailedOutcome(reason));
      case PurchasePurchased() || PurchaseRestored():
        await _handlePaid(record, spec, restored: event is PurchaseRestored);
      case PurchaseVerified():
        break;
    }
  }

  Future<void> _handlePaid(
    PurchaseRecord record,
    ProductSpec spec, {
    required bool restored,
  }) async {
    final valid = await validator.verify(record);
    if (!valid) {
      _warn(
        'Purchases: verification failed for ${spec.id} '
        '(${record.purchaseId}); no grant.',
      );
      if (record.pendingComplete) await _safeComplete(record);
      _unlockBuy();
      _emit(PurchaseVerifyFailedOutcome(spec));
      return;
    }

    if (grants.alreadyProcessed(ref.read(profileProvider), record.purchaseId)) {
      // Already granted in an earlier run: complete so the store stops
      // delivering it, but grant nothing again.
      await _safeComplete(record);
      pendingProductIds.remove(spec.id);
      _unlockBuy();
      if (restored) _restoreRestored++;
      _emit(PurchaseAlreadyProcessed(spec));
      return;
    }

    final result = await grants.grant(spec, record);
    if (result == GrantResult.saveFailed) {
      // Do not complete: the store will deliver it again. The grant was
      // rolled back in memory, so a replay can grant it properly.
      _unlockBuy();
      _emit(PurchaseSaveFailedOutcome(spec));
      return;
    }
    if (result == GrantResult.alreadyProcessed) {
      await _safeComplete(record);
      pendingProductIds.remove(spec.id);
      _unlockBuy();
      if (restored) _restoreRestored++;
      _emit(PurchaseAlreadyProcessed(spec));
      return;
    }

    // The grant and purchase id are on disk before the store is told.
    await _safeComplete(record, throwOnError: false);
    pendingProductIds.remove(spec.id);
    _unlockBuy();
    if (restored) _restoreRestored++;
    events.rewardClaimed(includesCoins: spec.rewardSpec is CoinsReward);
    _emit(PurchaseGranted(spec, restored: restored));
  }

  Future<void> _safeComplete(
    PurchaseRecord record, {
    bool throwOnError = false,
  }) async {
    try {
      await gateway.complete(record);
    } catch (error) {
      _warn(
        'Purchases: complete failed for ${record.productId} '
        '(${record.purchaseId}): $error',
      );
      if (throwOnError) rethrow;
    }
  }

  // ---- Restore ------------------------------------------------------------

  Future<RestoreResult> restore() async {
    if (_restoring || _disposed) return RestoreResult.failed;
    _restoring = true;
    _restoreRestored = 0;
    try {
      if (!await gateway.isAvailable()) {
        _lastRestoreCount = 0;
        _emit(const PurchaseRestoreCompleted(0, unavailable: true));
        return RestoreResult.unavailable;
      }
      await gateway.restore();
      // Let the stream deliver and process restored records. The gateway
      // emits before restore returns; one settle turn covers the queue.
      await Future<void>.delayed(restoreSettle);
      await waitIdle();
      final count = _restoreRestored;
      _lastRestoreCount = count;
      final result = count > 0 ? RestoreResult.restored : RestoreResult.nothing;
      _emit(PurchaseRestoreCompleted(count));
      return result;
    } catch (error) {
      _warn('Purchases: restore failed: $error');
      _lastRestoreCount = 0;
      return RestoreResult.failed;
    } finally {
      _restoring = false;
    }
  }

  void dispose() {
    _disposed = true;
    _lockTimer?.cancel();
    unawaited(_subscription?.cancel());
    unawaited(_outcomes.close());
  }
}
