import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import 'lottie_role.dart';

/// Loads one composition; tests and the lab inject their own.
typedef LottieLoader = Future<LottieComposition?> Function(LottieRole role);

/// Loads and memoizes Lottie compositions per role.
///
/// A missing or invalid file returns `null` and logs ONE warning per role.
/// It never throws.
class LottieCache {
  LottieCache({LottieLoader? loader, void Function(String message)? log})
      : _loader = loader ?? _loadAsset,
        _log = log ?? debugPrint;

  final LottieLoader _loader;
  final void Function(String message)? _log;
  final Map<LottieRole, Future<LottieComposition?>> _futures = {};
  final Set<LottieRole> _warned = {};
  final Map<LottieRole, int> _loads = {};

  /// The memoized composition future for [role]; a failure becomes `null`.
  Future<LottieComposition?> composition(LottieRole role) {
    return _futures.putIfAbsent(role, () {
      _loads[role] = (_loads[role] ?? 0) + 1;
      return _load(role);
    });
  }

  Future<LottieComposition?> _load(LottieRole role) async {
    try {
      final composition = await _loader(role);
      if (composition == null) _warn(role, 'file is missing or empty');
      return composition;
    } catch (error) {
      _warn(role, '$error');
      return null;
    }
  }

  void _warn(LottieRole role, String detail) {
    if (!_warned.add(role)) return;
    _log?.call('[lottie] ${role.label}: using fallback ($detail)');
  }

  /// Starts loading [roles] in order without waiting. Never blocks.
  void preload(Iterable<LottieRole> roles) {
    for (final role in roles) {
      unawaited(composition(role));
    }
  }

  /// How many times the loader ran for [role] (memoization check).
  int loadCount(LottieRole role) => _loads[role] ?? 0;

  /// True when the loader already ran for [role].
  bool isMemoized(LottieRole role) => _futures.containsKey(role);

  /// Warnings written for [role] (0 or 1).
  bool hasWarned(LottieRole role) => _warned.contains(role);

  static Future<LottieComposition?> _loadAsset(LottieRole role) async {
    // backgroundLoading parses in an isolate (compute), off the UI thread.
    return AssetLottie(role.assetPath, backgroundLoading: true).load();
  }
}

/// One cache for the whole app. Tests override it with a fake loader.
final Provider<LottieCache> lottieCacheProvider = Provider<LottieCache>(
  (ref) => LottieCache(),
);

/// Debug switch to force every role onto its fallback:
/// `--dart-define=FORCE_LOTTIE_FALLBACK=true`.
final Provider<bool> forceLottieFallbackProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('FORCE_LOTTIE_FALLBACK'),
);
