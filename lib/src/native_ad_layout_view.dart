import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'native_ad_layout.dart';

/// The space [layout] needs, for an ad or for its placeholder.
///
/// The width comes from the parent (at most [maxWidth]); the height follows from it. The full screen
/// layouts fill the parent, so it must have a height.
class NativeAdLayoutBox extends StatelessWidget {
  final NativeAdLayout layout;
  final double maxWidth;
  final Widget child;

  const NativeAdLayoutBox({super.key, required this.layout, required this.child, this.maxWidth = 480});

  @override
  Widget build(BuildContext context) {
    if (layout.isFullScreen) return SizedBox.expand(child: child);
    return LayoutBuilder(
      builder: (context, constraints) {
        assert(
          constraints.hasBoundedWidth,
          'Native ad layout ${layout.name.toUpperCase()} needs a width. In a row that scrolls sideways, put it in a SizedBox.',
        );
        final width = constraints.maxWidth.clamp(0.0, maxWidth);
        assert(
          width >= layout.minWidth,
          'Native ad layout ${layout.name.toUpperCase()} is $width wide, but needs at least ${layout.minWidth}.',
        );
        return Center(
          heightFactor: 1,
          child: SizedBox(width: width, height: layout.heightFor(width), child: child),
        );
      },
    );
  }
}

/// Shows a loaded [ad] that was created with [NativeAdLayout.createAd] for the same [layout].
///
/// The ad stays the caller's: dispose it when this widget is gone.
class NativeAdLayoutView extends StatelessWidget {
  final NativeAd ad;
  final NativeAdLayout layout;
  final double maxWidth;

  NativeAdLayoutView({required this.ad, required this.layout, this.maxWidth = 480})
    : assert(ad.factoryId == layout.factoryId, 'The ad was created for ${ad.factoryId}, not for ${layout.factoryId}'),
      super(key: ObjectKey(ad));

  @override
  Widget build(BuildContext context) => NativeAdLayoutBox(
    layout: layout,
    maxWidth: maxWidth,
    child: AdWidget(ad: ad),
  );
}
