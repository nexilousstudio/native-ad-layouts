import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:native_ad_layouts/native_ad_layouts.dart';

const _kotlin = 'android/src/main/kotlin/com/nativeads/native_ad_layouts';
String _xml(NativeAdLayout l) => File('android/src/main/res/layout/nal_${l.name}.xml').readAsStringSync();

/// The Dart and Android sides must agree, and every layout must have what AdMob requires.
void main() {
  test('Kotlin has the same 15 layouts and factory ids', () {
    final source = File('$_kotlin/NativeAdLayout.kt').readAsStringSync();
    final codes = RegExp(r'\("(\w+)", R\.layout\.nal_(\w+)').allMatches(source).map((m) {
      expect(m[1], m[2]);
      return m[1];
    }).toList();
    expect(codes, NativeAdLayout.values.map((l) => l.name));
    expect(codes, hasLength(15));
    expect(source, contains(r'"native_ad_layouts/$code"'));
    expect(NativeAdLayout.s1.factoryId, 'native_ad_layouts/s1');
  });

  test('Kotlin reads every style option Dart sends', () {
    final source = File('$_kotlin/NativeAdStyle.kt').readAsStringSync();
    final dart = File('lib/src/native_ad_style.dart').readAsStringSync();
    final keys = RegExp(r"^    '(\w+)': \?", multiLine: true).allMatches(dart).map((m) => m[1]!).toSet();
    expect(keys, hasLength(13));
    expect(keys.where((k) => !source.contains('"$k"')), isEmpty);
  });

  for (final layout in NativeAdLayout.values) {
    test('${layout.name}: required assets are there, once', () {
      final xml = _xml(layout);
      for (final id in ['card', 'media_frame', 'media', 'icon', 'headline', 'badge', 'cta']) {
        expect('@+id/nal_$id"'.allMatches(xml), hasLength(1), reason: id);
      }
    });

    test('${layout.name}: media is at least 120 x 120 at the narrowest width', () {
      final width = layout.minWidth;
      final height = layout.heightFor(width) ?? 600;
      // Everything around the media, from the layout file.
      final (double w, double h) = switch (layout) {
        NativeAdLayout.s1 => (120, height - 24),
        NativeAdLayout.s2 => (width - 125, height - 18),
        NativeAdLayout.s3 => ((width - 36) / 2, height - 62),
        NativeAdLayout.m1 => (width, height - 73),
        NativeAdLayout.m2 => (width, height - 114),
        NativeAdLayout.m3 => ((width - 36) / 2, height - 24),
        NativeAdLayout.l1 || NativeAdLayout.l2 => (width, height - 200),
        NativeAdLayout.l3 => (width - 24, height - 271),
        NativeAdLayout.f1 => (width, height - 86),
        NativeAdLayout.f2 => (width - 40, height - 340),
        NativeAdLayout.f3 => (width, height - 330),
        NativeAdLayout.t1 => (width, height - 134),
        NativeAdLayout.t2 => (width, height - 112),
        NativeAdLayout.t3 => (width - 20, height - 140),
      };
      expect(w, greaterThanOrEqualTo(120));
      expect(h, greaterThanOrEqualTo(120));
    });
  }

  test('style: only what is set is sent, and equal styles do not reload the ad', () {
    expect(const NativeAdStyle().toOptions(), isEmpty);
    expect(const NativeAdStyle(cardRadius: 8, badgeLabel: 'Anzeige').toOptions(), {
      'cardRadius': 8.0,
      'badgeLabel': 'Anzeige',
    });
    expect(const NativeAdStyle.dark().toOptions()['titleColor'], 0xFFFFFFFF);
    // ignore: prefer_const_constructors
    expect(NativeAdStyle.dark(), NativeAdStyle.dark());
    expect(const NativeAdStyle.dark(), isNot(const NativeAdStyle()));
  });
}
