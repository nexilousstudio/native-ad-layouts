import 'package:flutter/widgets.dart';

/// Colours and corners of an ad. What is null keeps the default (`res/values/nal_colors.xml`).
///
/// It is applied when the ad loads: an ad on screen does not change with the app's theme.
@immutable
class NativeAdStyle {
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? titleColor;
  final Color? bodyColor;
  final Color? ratingColor;

  /// Behind the media, where a picture of another shape leaves room.
  final Color? mediaBackgroundColor;
  final Color? badgeColor;
  final Color? badgeTextColor;
  final Color? ctaColor;
  final Color? ctaTextColor;

  /// Corners of the card, in logical pixels. The full screen layouts F2 and F3 have none.
  final double? cardRadius;

  /// Corners of the button. M2 and T3 keep a square one, as it is the edge of the card.
  final double? ctaRadius;

  /// Translation of the "Ad" label. AdMob requires it to say "Ad", "Advertisement" or "Sponsored".
  final String? badgeLabel;

  const NativeAdStyle({
    this.backgroundColor,
    this.borderColor,
    this.titleColor,
    this.bodyColor,
    this.ratingColor,
    this.mediaBackgroundColor,
    this.badgeColor,
    this.badgeTextColor,
    this.ctaColor,
    this.ctaTextColor,
    this.cardRadius,
    this.ctaRadius,
    this.badgeLabel,
  });

  /// For a dark screen.
  const NativeAdStyle.dark({
    this.backgroundColor = const Color(0xFF111827),
    this.borderColor = const Color(0xFF1F2937),
    this.titleColor = const Color(0xFFFFFFFF),
    this.bodyColor = const Color(0xFFCBD5E1),
    this.ratingColor = const Color(0xFFFBBF24),
    this.mediaBackgroundColor = const Color(0xFF1F2937),
    this.badgeColor,
    this.badgeTextColor,
    this.ctaColor,
    this.ctaTextColor,
    this.cardRadius,
    this.ctaRadius,
    this.badgeLabel,
  });

  /// `NativeAd.customOptions`, as `NativeAdStyle.kt` reads them.
  Map<String, Object> toOptions() => {
    'backgroundColor': ?backgroundColor?.toARGB32(),
    'borderColor': ?borderColor?.toARGB32(),
    'titleColor': ?titleColor?.toARGB32(),
    'bodyColor': ?bodyColor?.toARGB32(),
    'ratingColor': ?ratingColor?.toARGB32(),
    'mediaBackgroundColor': ?mediaBackgroundColor?.toARGB32(),
    'badgeColor': ?badgeColor?.toARGB32(),
    'badgeTextColor': ?badgeTextColor?.toARGB32(),
    'ctaColor': ?ctaColor?.toARGB32(),
    'ctaTextColor': ?ctaTextColor?.toARGB32(),
    'cardRadius': ?cardRadius,
    'ctaRadius': ?ctaRadius,
    'badgeLabel': ?badgeLabel,
  };

  List<Object?> get _values => [
    backgroundColor,
    borderColor,
    titleColor,
    bodyColor,
    ratingColor,
    mediaBackgroundColor,
    badgeColor,
    badgeTextColor,
    ctaColor,
    ctaTextColor,
    cardRadius,
    ctaRadius,
    badgeLabel,
  ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NativeAdStyle) return false;
    final a = _values, b = other._values;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_values);
}
