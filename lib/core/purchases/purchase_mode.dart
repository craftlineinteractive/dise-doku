import 'package:flutter/foundation.dart';

/// Where purchase data comes from. Debug defaults to the fake store; release
/// always uses the real store and can never run fake mode.
enum PurchaseMode {
  fake,
  store;

  static PurchaseMode fromDefine(String raw, {required bool release}) {
    final value = raw.trim().toLowerCase();
    PurchaseMode mode;
    if (value == 'fake') {
      mode = PurchaseMode.fake;
    } else if (value == 'store') {
      mode = PurchaseMode.store;
    } else {
      mode = release ? PurchaseMode.store : PurchaseMode.fake;
    }
    assert(
      !release || mode != PurchaseMode.fake,
      'Fake purchases cannot run in a release build.',
    );
    if (release && mode == PurchaseMode.fake) {
      debugPrint('Purchases: fake mode is blocked in release; using store.');
      mode = PurchaseMode.store;
    }
    return mode;
  }
}
