# native_ad_layouts

15 AdMob native ad layouts for Flutter apps on Android. The layouts are native (Kotlin and XML); an app
uses them from Dart and needs no Kotlin code of its own.

![All 15 layouts](doc/layouts.png)

| Type | Codes | Height at 353 dp wide |
|---|---|---|
| Small | S1, S2, S3 | 146, 146, 184 |
| Medium | M1, M2, M3 | 272, 313, 246 |
| Large | L1, L2, L3 | 454, 424, 456 |
| Full screen | F1, F2, F3 | fills the parent |
| Tile | T1, T2, T3 | 284, 264 (270 wide), 326 |

## Add it to an app

1. In `pubspec.yaml`, with this folder next to the app's folder:

   ```yaml
   dependencies:
     google_mobile_ads: ^9.1.0
     native_ad_layouts:
       path: ../native_ad_layouts
   ```

   Or from Git:

   ```yaml
     native_ad_layouts:
       git:
         url: <your repository>
         ref: main
   ```

2. Put the app's AdMob app id in its `AndroidManifest.xml`, as google_mobile_ads requires.
3. Run `flutter pub get` and rebuild the app. A hot restart does not add new native code.

Android needs `minSdk` 24. On iOS and web the widgets take no space and request nothing.

## Show an ad

```dart
import 'package:native_ad_layouts/native_ad_layouts.dart';

LayoutNativeAd(
  adUnitId: 'your-native-unit-id',
  layout: NativeAdLayout.m1,
)
```

It loads the ad, sizes it, shows it and disposes it. If no ad comes it takes no space. Optional:
`placeholder` while loading, and `onLoaded`, `onFailed`, `onImpression`, `onClicked`, `onPaid`.

The width comes from the parent. In a row that scrolls sideways, put it in a `SizedBox(width: 270)`.

## With your own ad loading

For an app that keeps ads in a pool or has a waterfall:

```dart
final ad = NativeAdLayout.l1.createAd(adUnitId: id, listener: listener);
await ad.load();
// after onAdLoaded:
NativeAdLayoutView(ad: ad, layout: NativeAdLayout.l1);
// when it is no longer shown:
ad.dispose();
```

A loaded ad belongs to the layout it was created for.

## Full screen

Load an F1, F2 or F3 ad with `createAd`, then open `FullScreenNativeAd(ad: …, layout: …, closeLabel: 'Next',
onClose: …)`. The button is outside the ad, as AdMob requires. `example/lib/main.dart` has the whole flow.

## Colours

```dart
LayoutNativeAd(
  adUnitId: id,
  layout: NativeAdLayout.s1,
  style: const NativeAdStyle(ctaColor: Color(0xFF1A73E8), ctaTextColor: Color(0xFFFFFFFF)),
)
```

- `NativeAdStyle.dark()` is ready for dark screens.
- To change a default for the whole app, declare a colour with the same name as in
  `android/src/main/res/values/nal_colors.xml` in the app's `res/values`.
- `badgeLabel` translates the "Ad" label. "Rating", "Price" and "Store" (L3, F2) are translated by
  declaring `nal_rating`, `nal_price` and `nal_store` in the app's `strings.xml`.

A style is fixed when the ad loads. `LayoutNativeAd` loads a new ad when its style changes.

## AdMob rules the layouts follow

- Media is at least 120 × 120 dp, or video ads are not served. Do not go below `NativeAdLayout.minWidth`.
- The picture is never cut to fit; the space beside it shows `mediaBackgroundColor`.
- The "Ad" label, title, media, app icon and button are in every layout.
- Only the ad's own parts are clickable, not the empty space.
- Text ignores the system font size, because the ad's height is fixed and a cut title is not allowed.

In a release, use the app's own unit ids, one per placement, and test with Google's test ids.

## Add or change a layout

1. `android/src/main/res/layout/nal_<code>.xml`, with the same view ids as the others.
2. An entry in `NativeAdLayout.kt` and in `lib/src/native_ad_layout.dart` (with its height).
3. `flutter test` checks that both sides agree and that the required parts are there.
