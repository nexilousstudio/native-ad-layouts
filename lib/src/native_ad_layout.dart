import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'native_ad_style.dart';

/// The 15 layouts, named by their code on the design sheet.
///
/// The Android side (`NativeAdLayout.kt`) has the same list.
enum NativeAdLayout {
  /// Small: square media at the start, text and button beside it.
  s1(minWidth: 260),

  /// Small: wide media with a narrow column for the title and button.
  s2(minWidth: 250),

  /// Small: title across the top; media, description and button below.
  s3(minWidth: 280),

  /// Medium: media on top and a one-line footer.
  m1(minWidth: 280),

  /// Medium: like a social post, with the button as the bottom edge.
  m2(minWidth: 280),

  /// Medium: tall media beside all the details.
  m3(minWidth: 280),

  /// Large: media, details, button.
  l1(minWidth: 280),

  /// Large: details and button first, media last.
  l2(minWidth: 280),

  /// Large: like a store page, centred.
  l3(minWidth: 280),

  /// Full screen: tall media and a one-line footer.
  f1(minWidth: 300),

  /// Full screen: like a store page.
  f2(minWidth: 300),

  /// Full screen: like a poster, with a big headline.
  f3(minWidth: 300),

  /// Tile for a two-column grid, media on top.
  t1(minWidth: 130),

  /// Card for a row that scrolls sideways.
  t2(minWidth: 240),

  /// Tall tile: title first, button as the bottom edge.
  t3(minWidth: 150);

  const NativeAdLayout({required this.minWidth});

  /// The narrowest this layout can be. Below it the media gets smaller than 120 dp, and AdMob then stops
  /// serving video ads, or the title does not fit.
  final double minWidth;

  /// F1, F2 and F3 take all the height they are given.
  bool get isFullScreen => this == f1 || this == f2 || this == f3;

  /// What [NativeAd.factoryId] must be for this layout.
  String get factoryId => 'native_ad_layouts/$name';

  /// The height that suits [width]; null for the full screen layouts.
  double? heightFor(double width) => switch (this) {
    s1 => 146,
    s2 => ((width - 125) * 9 / 16 + 18).clamp(146, 220).toDouble(),
    s3 => 184,
    m1 => width * 9 / 16 + 73,
    m2 => width * 9 / 16 + 114,
    m3 => 246,
    l1 => width * 3 / 4 + 189,
    l2 => width * 2 / 3 + 189,
    l3 => (width - 24) * 9 / 16 + 271,
    t1 => 284,
    t2 => width * 9 / 16 + 112,
    t3 => 326,
    f1 || f2 || f3 => null,
  };

  /// Whether the layouts exist on this platform.
  static bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// An ad that is drawn with this layout once loaded. Call `load()` on it, show it with
  /// `NativeAdLayoutView`, and `dispose()` it when it is no longer shown.
  NativeAd createAd({
    required String adUnitId,
    required NativeAdListener listener,
    AdRequest request = const AdRequest(),
    NativeAdStyle style = const NativeAdStyle(),
    NativeAdOptions? options,
  }) => NativeAd(
    adUnitId: adUnitId,
    factoryId: factoryId,
    listener: listener,
    request: request,
    nativeAdOptions: options,
    customOptions: style.toOptions(),
  );
}
