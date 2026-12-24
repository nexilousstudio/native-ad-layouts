import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'native_ad_layout.dart';
import 'native_ad_layout_view.dart';

/// A screen with a loaded F1, F2 or F3 ad and the app's own button above it.
///
/// The button is outside the ad, as AdMob requires: nothing of the app may cover the ad. The caller
/// disposes [ad] after the screen is closed.
class FullScreenNativeAd extends StatelessWidget {
  final NativeAd ad;
  final NativeAdLayout layout;

  /// The app's button, e.g. "Next" or "Close" in the user's language.
  final String closeLabel;
  final VoidCallback onClose;
  final Color backgroundColor;
  final Color buttonColor;
  final Color buttonTextColor;

  FullScreenNativeAd({
    super.key,
    required this.ad,
    required this.layout,
    required this.closeLabel,
    required this.onClose,
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.buttonColor = const Color(0xFF111827),
    this.buttonTextColor = const Color(0xFFFFFFFF),
  }) : assert(layout.isFullScreen, 'Use F1, F2 or F3 for a full screen ad');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: onClose,
                  style: FilledButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: buttonTextColor,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(closeLabel),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: layout == NativeAdLayout.f1 ? const EdgeInsets.fromLTRB(12, 0, 12, 12) : EdgeInsets.zero,
                child: NativeAdLayoutView(ad: ad, layout: layout),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
