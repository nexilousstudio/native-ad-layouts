import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
// ignore: implementation_imports
import 'package:google_mobile_ads/src/ad_instance_manager.dart';
import 'package:native_ad_layouts/native_ad_layouts.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    instanceManager = AdInstanceManager('plugins.flutter.io/google_mobile_ads');
    binding.defaultBinaryMessenger.setMockMethodCallHandler(instanceManager.channel, (call) async {
      calls.add(call);
      return null;
    });
  });

  Future<void> event(int adId, String name, [Map<String, Object?> more = const {}]) =>
      binding.defaultBinaryMessenger.handlePlatformMessage(
        instanceManager.channel.name,
        instanceManager.channel.codec.encodeMethodCall(
          MethodCall('onAdEvent', {'adId': adId, 'eventName': name, ...more}),
        ),
        (_) {},
      );

  Iterable<MethodCall> of(String method) => calls.where((c) => c.method == method);
  int idOf(MethodCall call) => (call.arguments as Map)['adId'] as int;

  Widget app(Widget child, {double width = 353}) => MaterialApp(
    home: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(width: width, child: child),
    ),
  );

  Widget ad({
    NativeAdLayout layout = NativeAdLayout.m1,
    NativeAdStyle style = const NativeAdStyle(),
    ValueChanged<LoadAdError>? onFailed,
  }) => app(
    LayoutNativeAd(
      adUnitId: 'unit',
      layout: layout,
      style: style,
      onFailed: onFailed,
      placeholder: const Placeholder(),
    ),
  );

  testWidgets(
    'loads with the layout\'s factory, keeps its place, and is disposed',
    (tester) async {
      await tester.pumpWidget(ad(style: const NativeAdStyle(cardRadius: 4)));
      final load = of('loadNativeAd').single;
      expect((load.arguments as Map)['factoryId'], 'native_ad_layouts/m1');
      expect((load.arguments as Map)['customOptions'], {'cardRadius': 4.0});
      expect(tester.getSize(find.byType(Placeholder)), Size(353, NativeAdLayout.m1.heightFor(353)!));

      await event(idOf(load), 'onAdLoaded');
      await tester.pump();
      expect(find.byType(AdWidget), findsOneWidget);
      expect(tester.getSize(find.byType(AdWidget)), Size(353, NativeAdLayout.m1.heightFor(353)!));

      await tester.pumpWidget(const SizedBox());
      expect(of('disposeAd').map(idOf), contains(idOf(load)));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('takes no space when no ad comes', (tester) async {
    LoadAdError? error;
    await tester.pumpWidget(ad(onFailed: (e) => error = e));
    await event(idOf(of('loadNativeAd').single), 'onAdFailedToLoad', {
      'loadAdError': LoadAdError(3, 'domain', 'no fill', null),
    });
    await tester.pump();
    expect(error?.code, 3);
    expect(tester.getSize(find.byType(LayoutNativeAd)).height, 0);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'another layout loads a new ad; a late answer for the old one is ignored',
    (tester) async {
      await tester.pumpWidget(ad());
      final first = idOf(of('loadNativeAd').single);
      await tester.pumpWidget(ad());
      expect(of('loadNativeAd'), hasLength(1), reason: 'an equal rebuild keeps the ad');

      await tester.pumpWidget(ad(layout: NativeAdLayout.l1));
      expect(of('loadNativeAd'), hasLength(2));
      expect(of('disposeAd').map(idOf), contains(first));
      await event(first, 'onAdLoaded');
      await tester.pump();
      expect(find.byType(AdWidget), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('iOS: nothing is requested and no space is taken', (tester) async {
    await tester.pumpWidget(ad());
    expect(of('loadNativeAd'), isEmpty);
    expect(tester.getSize(find.byType(LayoutNativeAd)).height, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a wide screen keeps the ad at the maximum width', (tester) async {
    await tester.pumpWidget(app(const NativeAdLayoutBox(layout: NativeAdLayout.m1, child: Placeholder()), width: 700));
    expect(tester.getSize(find.byType(Placeholder)).width, 480);
  });
}
