package com.nativeads.native_ad_layouts

import androidx.annotation.LayoutRes

/**
 * The 15 layouts. The codes are the ones on the design sheet; `lib/src/native_ad_layout.dart` lists the
 * same codes, and test/layouts_match_test.dart checks that both sides agree.
 *
 * @property framed whether the ad is a card with a border and round corners, or fills the screen.
 */
enum class NativeAdLayout(
    val code: String,
    @param:LayoutRes @get:LayoutRes val layoutRes: Int,
    val framed: Boolean = true,
) {
    S1("s1", R.layout.nal_s1),
    S2("s2", R.layout.nal_s2),
    S3("s3", R.layout.nal_s3),
    M1("m1", R.layout.nal_m1),
    M2("m2", R.layout.nal_m2),
    M3("m3", R.layout.nal_m3),
    L1("l1", R.layout.nal_l1),
    L2("l2", R.layout.nal_l2),
    L3("l3", R.layout.nal_l3),
    F1("f1", R.layout.nal_f1),
    F2("f2", R.layout.nal_f2, framed = false),
    F3("f3", R.layout.nal_f3, framed = false),
    T1("t1", R.layout.nal_t1),
    T2("t2", R.layout.nal_t2),
    T3("t3", R.layout.nal_t3);

    /** What `NativeAd.factoryId` is on the Dart side. */
    val factoryId: String get() = "native_ad_layouts/$code"
}
