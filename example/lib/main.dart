import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:native_ad_layouts/native_ad_layouts.dart';

/// Google's public test units: they always serve sample ads.
const _imageUnit = 'ca-app-pub-3940256099942544/2247696110';
const _videoUnit = 'ca-app-pub-3940256099942544/1044960115';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(debugShowCheckedModeBanner: false, title: 'Native ad layouts', home: LayoutListScreen());
}

class LayoutListScreen extends StatefulWidget {
  const LayoutListScreen({super.key});

  @override
  State<LayoutListScreen> createState() => _LayoutListScreenState();
}

class _LayoutListScreenState extends State<LayoutListScreen> {
  bool _dark = false;
  bool _video = false;

  NativeAdStyle get _style => _dark ? const NativeAdStyle.dark() : const NativeAdStyle();
  String get _unit => _video ? _videoUnit : _imageUnit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _dark ? const Color(0xFF0B1120) : const Color(0xFFE9ECEF),
      appBar: AppBar(
        title: const Text('Native ad layouts'),
        actions: [
          IconButton(
            tooltip: _video ? 'Show image ads' : 'Show video ads',
            icon: Icon(_video ? Icons.image_outlined : Icons.videocam_outlined),
            onPressed: () => setState(() => _video = !_video),
          ),
          IconButton(
            tooltip: _dark ? 'Light' : 'Dark',
            icon: Icon(_dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => setState(() => _dark = !_dark),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: NativeAdLayout.values.length,
        itemBuilder: (_, i) => _item(NativeAdLayout.values[i]),
      ),
    );
  }

  Widget _item(NativeAdLayout layout) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            layout.name.toUpperCase(),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _dark ? Colors.white : Colors.black),
          ),
          const SizedBox(height: 8),
          if (layout.isFullScreen)
            FilledButton(onPressed: () => _openFullScreen(layout), child: const Text('Open full screen'))
          else
            SizedBox(width: _width(layout), child: _ad(layout)),
        ],
      ),
    );
  }

  /// T1 and T3 are half a two-column grid wide, T2 is one card of a sideways row.
  double _width(NativeAdLayout layout) {
    final full = MediaQuery.sizeOf(context).width - 40;
    return switch (layout) {
      NativeAdLayout.t1 || NativeAdLayout.t3 => (full - 11) / 2,
      NativeAdLayout.t2 => 270,
      _ => full,
    };
  }

  Widget _ad(NativeAdLayout layout) => LayoutNativeAd(
    adUnitId: _unit,
    layout: layout,
    style: _style,
    placeholder: DecoratedBox(
      decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(16)),
      child: const Center(child: Text('Loading')),
    ),
    onFailed: (error) => debugPrint('${layout.name}: $error'),
  );

  /// The ad is loaded first and the screen opens only when there is something to show.
  void _openFullScreen(NativeAdLayout layout) {
    layout
        .createAd(
          adUnitId: _unit,
          style: _style,
          listener: NativeAdListener(
            onAdLoaded: (ad) async {
              if (mounted) {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => FullScreenNativeAd(
                      ad: ad as NativeAd,
                      layout: layout,
                      closeLabel: 'Next',
                      onClose: () => Navigator.of(context).pop(),
                      backgroundColor: _dark ? const Color(0xFF111827) : Colors.white,
                      buttonColor: _dark ? Colors.white : const Color(0xFF111827),
                      buttonTextColor: _dark ? const Color(0xFF111827) : Colors.white,
                    ),
                  ),
                );
              }
              await ad.dispose();
            },
            onAdFailedToLoad: (ad, error) {
              ad.dispose();
              debugPrint('${layout.name}: $error');
            },
          ),
        )
        .load();
  }
}
