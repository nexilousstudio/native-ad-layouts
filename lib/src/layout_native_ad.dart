import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'native_ad_layout.dart';
import 'native_ad_layout_view.dart';
import 'native_ad_style.dart';

/// Loads one native ad, shows it in [layout] and disposes it.
///
/// Call `MobileAds.instance.initialize()` (and collect consent) before the first one is built. While the
/// ad loads, [placeholder] is shown in the ad's place. If no ad comes, or the platform has no layouts,
/// the widget takes no space.
class LayoutNativeAd extends StatefulWidget {
  final String adUnitId;
  final NativeAdLayout layout;
  final NativeAdStyle style;
  final AdRequest request;
  final NativeAdOptions? options;
  final double maxWidth;
  final Widget? placeholder;

  final VoidCallback? onLoaded;
  final ValueChanged<LoadAdError>? onFailed;
  final VoidCallback? onImpression;
  final VoidCallback? onClicked;
  final OnPaidEventCallback? onPaid;

  const LayoutNativeAd({
    super.key,
    required this.adUnitId,
    required this.layout,
    this.style = const NativeAdStyle(),
    this.request = const AdRequest(),
    this.options,
    this.maxWidth = 480,
    this.placeholder,
    this.onLoaded,
    this.onFailed,
    this.onImpression,
    this.onClicked,
    this.onPaid,
  });

  @override
  State<LayoutNativeAd> createState() => _LayoutNativeAdState();
}

enum _Status { loading, loaded, failed }

class _LayoutNativeAdState extends State<LayoutNativeAd> {
  NativeAd? _ad;
  _Status _status = _Status.loading;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(LayoutNativeAd old) {
    super.didUpdateWidget(old);
    // The layout and style are fixed when an ad loads, so another one needs a new ad.
    if (old.adUnitId != widget.adUnitId || old.layout != widget.layout || old.style != widget.style) {
      _ad?.dispose();
      _status = _Status.loading;
      _load();
    }
  }

  @override
  void dispose() {
    _ad?.dispose();
    _ad = null;
    super.dispose();
  }

  void _load() {
    if (!NativeAdLayout.isSupported) {
      _status = _Status.failed;
      return;
    }
    late final NativeAd ad;
    bool isCurrent() => mounted && identical(_ad, ad);
    ad = widget.layout.createAd(
      adUnitId: widget.adUnitId,
      request: widget.request,
      style: widget.style,
      options: widget.options,
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (!isCurrent()) return; // disposed or replaced while it loaded
          setState(() => _status = _Status.loaded);
          widget.onLoaded?.call();
        },
        onAdFailedToLoad: (failed, error) {
          failed.dispose();
          if (!isCurrent()) return;
          setState(() {
            _ad = null;
            _status = _Status.failed;
          });
          widget.onFailed?.call(error);
        },
        onAdImpression: (_) => isCurrent() ? widget.onImpression?.call() : null,
        onAdClicked: (_) => isCurrent() ? widget.onClicked?.call() : null,
        onPaidEvent: (paid, value, precision, currency) {
          if (isCurrent()) widget.onPaid?.call(paid, value, precision, currency);
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    return switch (_status) {
      _Status.loaded when ad != null => NativeAdLayoutView(ad: ad, layout: widget.layout, maxWidth: widget.maxWidth),
      _Status.loading when widget.placeholder != null => NativeAdLayoutBox(
        layout: widget.layout,
        maxWidth: widget.maxWidth,
        child: widget.placeholder!,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
