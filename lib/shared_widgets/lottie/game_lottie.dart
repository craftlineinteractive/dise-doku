import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import '../../features/settings/application/settings_controller.dart';
import 'lottie_cache.dart';
import 'lottie_policy.dart';
import 'lottie_role.dart';

/// Plays one Lottie role with the existing code-drawn visual as its fallback.
///
/// Never throws, never takes taps, never leaves an empty gap. [onCompleted]
/// fires once for once-roles: at the end, from a safety timer, or on the next
/// microtask when no animation plays.
class GameLottie extends ConsumerStatefulWidget {
  const GameLottie({
    super.key,
    required this.role,
    required this.fallbackBuilder,
    this.onCompleted,
    this.play = true,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
    this.alignment = Alignment.center,
  });

  final LottieRole role;
  final WidgetBuilder fallbackBuilder;
  final VoidCallback? onCompleted;
  final bool play;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;

  /// A load slower than this keeps the fallback for this mount.
  static const Duration slowLoadThreshold = Duration(milliseconds: 150);

  /// Safety timer fires at play duration plus this.
  static const Duration safetyMargin = Duration(milliseconds: 500);

  @override
  ConsumerState<GameLottie> createState() => _GameLottieState();
}

class _GameLottieState extends ConsumerState<GameLottie>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  late final LottiePolicy _policy;

  LottieComposition? _composition;
  LottiePlan _plan = LottiePlan.fallback;
  bool _slow = false;
  bool _holding = false;
  bool _completed = false;
  bool _disposed = false;
  bool _pausedByLifecycle = false;
  bool _reduceMotion = false;
  Timer? _slowTimer;
  Timer? _safetyTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1),
    );
    _policy = ref.read(lottiePolicyProvider);
    _reduceMotion = ref.read(settingsProvider).reduceMotion;
    _start();
  }

  void _start() {
    _slowTimer?.cancel();
    _slowTimer = Timer(GameLottie.slowLoadThreshold, _onSlowLoad);
    final cache = ref.read(lottieCacheProvider);
    final future = ref.read(forceLottieFallbackProvider)
        ? Future<LottieComposition?>.value(null)
        : cache.composition(widget.role);
    future.then(_onComposition).catchError((Object _) => _onComposition(null));
  }

  void _onSlowLoad() {
    if (_disposed || !mounted || _composition != null) return;
    _slow = true;
    _showFallbackAndComplete();
  }

  void _onComposition(LottieComposition? composition) {
    if (_disposed || !mounted) return;
    _slowTimer?.cancel();
    // A slow load already settled on the fallback for this mount.
    if (_slow) return;
    if (composition == null) {
      _showFallbackAndComplete();
      return;
    }
    setState(() => _composition = composition);
    _applyPlan();
  }

  void _showFallbackAndComplete() {
    if (!_disposed && mounted) {
      setState(() => _plan = LottiePlan.fallback);
    }
    _releaseSlot();
    _completeOnce();
  }

  /// Re-decides the plan from the current composition, settings and slots.
  void _applyPlan() {
    if (_disposed || !mounted) return;
    final role = widget.role;
    final hasComposition = _composition != null;
    final forceFallback = ref.read(forceLottieFallbackProvider);
    final wantsPlay = widget.play && !forceFallback && hasComposition &&
        !_reduceMotion;
    var admitted = _holding;
    if (wantsPlay && !_holding) {
      admitted = _policy.acquire();
      _holding = admitted;
    }
    final plan = planLottie(
      role: role,
      hasComposition: hasComposition,
      forceFallback: forceFallback,
      reduceMotion: _reduceMotion,
      admitted: admitted,
      play: widget.play,
    );
    if (plan != LottiePlan.play) {
      _releaseSlot();
      _controller.stop();
      _safetyTimer?.cancel();
      if (mounted && plan != _plan) setState(() => _plan = plan);
    } else if (mounted && plan != _plan) {
      setState(() => _plan = plan);
    }
    switch (plan) {
      case LottiePlan.play:
        _startController();
      case LottiePlan.fallback:
      case LottiePlan.stillFrame:
      case LottiePlan.finalFrame:
        if (plan == LottiePlan.fallback ||
            (widget.play && (_reduceMotion || !admitted))) {
          _completeOnce();
        }
    }
  }

  void _startController() {
    final composition = _composition;
    if (composition == null) return;
    final cap = widget.role.maxDurationMs;
    var duration = composition.duration;
    if (cap != null && duration > Duration(milliseconds: cap)) {
      duration = Duration(milliseconds: cap);
    }
    if (duration <= Duration.zero) duration = const Duration(milliseconds: 1);
    _controller.duration = duration;
    _controller.removeStatusListener(_onStatus);
    _controller.addStatusListener(_onStatus);
    if (widget.role.isLoop) {
      _controller.repeat();
    } else {
      _safetyTimer?.cancel();
      _safetyTimer = Timer(duration + GameLottie.safetyMargin, () {
        _releaseSlot();
        _completeOnce();
      });
      _controller.forward(from: 0);
    }
    if (_pausedByLifecycle) _controller.stop();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _safetyTimer?.cancel();
    _releaseSlot();
    _completeOnce();
  }

  void _completeOnce() {
    if (_completed || widget.role.isLoop) return;
    _completed = true;
    _safetyTimer?.cancel();
    scheduleMicrotask(() {
      if (!_disposed) widget.onCompleted?.call();
    });
  }

  void _releaseSlot() {
    if (!_holding) return;
    _holding = false;
    _policy.release();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_plan != LottiePlan.play) return;
    if (state == AppLifecycleState.resumed) {
      if (!_pausedByLifecycle) return;
      _pausedByLifecycle = false;
      if (widget.role.isLoop) {
        _controller.repeat();
      } else {
        _controller.forward();
      }
      return;
    }
    if (_pausedByLifecycle || !_controller.isAnimating) return;
    _pausedByLifecycle = true;
    _controller.stop(canceled: false);
  }

  @override
  void didUpdateWidget(covariant GameLottie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role || oldWidget.play != widget.play) {
      _controller.stop();
      _safetyTimer?.cancel();
      _slowTimer?.cancel();
      _releaseSlot();
      _composition = null;
      _slow = false;
      _completed = false;
      _plan = LottiePlan.fallback;
      _start();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _slowTimer?.cancel();
    _safetyTimer?.cancel();
    _controller.removeStatusListener(_onStatus);
    _releaseSlot();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = ref.watch(
      settingsProvider.select((s) => s.reduceMotion),
    );
    if (reduceMotion != _reduceMotion) {
      _reduceMotion = reduceMotion;
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyPlan());
    }

    final composition = _composition;
    Widget child;
    if (composition != null && _plan == LottiePlan.play) {
      child = Lottie(
        composition: composition,
        controller: _controller,
        frameRate: FrameRate.composition,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        alignment: widget.alignment,
        addRepaintBoundary: false,
      );
    } else if (composition != null &&
        staticProgressFor(_plan) != null &&
        !ref.read(forceLottieFallbackProvider)) {
      child = RawLottie(
        composition: composition,
        progress: staticProgressFor(_plan)!,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        alignment: widget.alignment,
      );
    } else {
      child = widget.fallbackBuilder(context);
    }

    return RepaintBoundary(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: KeyedSubtree(
            key: ValueKey('game-lottie-${widget.role.label}-${_plan.name}'),
            child: child,
          ),
        ),
      ),
    );
  }
}
