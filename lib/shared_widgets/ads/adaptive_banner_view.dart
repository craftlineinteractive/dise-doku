import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ads/ad_retry.dart';
import '../../core/ads/ad_sdk.dart';
import '../../core/ads/ads_gate.dart';
import '../../core/ads/ads_providers.dart';
import '../../core/theme/app_colors.dart';

/// One real anchored adaptive banner. Created once, kept across routes,
/// disposed only when the host removes it (ads disallowed or removed).
class AdaptiveBannerView extends ConsumerStatefulWidget {
  const AdaptiveBannerView({super.key = const ValueKey('adaptive-banner')});

  @override
  ConsumerState<AdaptiveBannerView> createState() => _AdaptiveBannerViewState();
}

class _AdaptiveBannerViewState extends ConsumerState<AdaptiveBannerView> {
  final AdRetry _retry = AdRetry();
  BannerAdHandle? _handle;
  bool _loaded = false;
  bool _busy = false;
  bool _disposed = false;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (_disposed || _busy || _handle != null) return;
    final ids = ref.read(adUnitIdsProvider);
    final adUnitId = ids.banner;
    if (adUnitId == null) return;
    _busy = true;
    final sdk = ref.read(adSdkProvider);
    final runtimeSize = ref.read(adsRuntimeProvider).bannerSize;
    final size =
        runtimeSize ??
        AdSizeInfo(
          width: MediaQuery.sizeOf(context).width.round(),
          height: (ref.read(adsBannerHeightProvider)).round(),
        );
    final handle = sdk.createBanner(adUnitId: adUnitId, size: size);
    _handle = handle;
    try {
      await handle.load();
      if (_disposed || _handle != handle) {
        await handle.dispose();
        return;
      }
      _retry.reset();
      if (mounted) setState(() => _loaded = true);
    } catch (_) {
      if (_handle == handle) {
        _handle = null;
        await handle.dispose();
      }
      if (_disposed) return;
      if (mounted) setState(() => _loaded = false);
      _scheduleRetry();
    } finally {
      _busy = false;
    }
  }

  void _scheduleRetry() {
    if (_disposed || _scheduled) return;
    _scheduled = true;
    final wait = _retry.nextDelay();
    Future<void>.delayed(wait, () {
      _scheduled = false;
      if (!_disposed && mounted) _load();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    final handle = _handle;
    _handle = null;
    if (handle != null) handle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final handle = _handle;
    return ColoredBox(
      color: AppColors.white,
      child: _loaded && handle != null
          ? Center(child: handle.buildView())
          : const SizedBox.expand(),
    );
  }
}

/// The reserved height without the enabled check, for the ad size fallback.
final Provider<double> adsBannerHeightProvider = Provider<double>((ref) {
  final size = ref.watch(adsRuntimeProvider.select((state) => state.bannerSize));
  return (size?.height ?? 60).toDouble();
});
