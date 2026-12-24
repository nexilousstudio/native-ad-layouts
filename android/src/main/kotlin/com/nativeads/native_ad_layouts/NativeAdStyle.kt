package com.nativeads.native_ad_layouts

import android.content.Context
import android.graphics.Color
import androidx.annotation.ColorInt
import androidx.annotation.ColorRes

/** Colours and corners of one ad: what Dart sent in `customOptions`, else the defaults in res/values. */
internal class NativeAdStyle(private val context: Context, private val options: Map<String, Any?>) {
    @get:ColorInt val background get() = color("backgroundColor", R.color.nal_background)
    @get:ColorInt val border get() = color("borderColor", R.color.nal_border)
    @get:ColorInt val title get() = color("titleColor", R.color.nal_title)
    @get:ColorInt val body get() = color("bodyColor", R.color.nal_body)
    @get:ColorInt val rating get() = color("ratingColor", R.color.nal_rating)
    @get:ColorInt val mediaBackground get() = color("mediaBackgroundColor", R.color.nal_media)
    @get:ColorInt val badge get() = color("badgeColor", R.color.nal_badge)
    @get:ColorInt val badgeText get() = color("badgeTextColor", R.color.nal_badge_text)
    @get:ColorInt val cta get() = color("ctaColor", R.color.nal_cta)
    @get:ColorInt val ctaText get() = color("ctaTextColor", R.color.nal_cta_text)

    val cardRadius: Float get() = px((options["cardRadius"] as? Number)?.toFloat() ?: 16f)

    /** Null: each layout keeps its own button corners. */
    val ctaRadius: Float? get() = (options["ctaRadius"] as? Number)?.let { px(it.toFloat()) }

    /** The word on the ad label, e.g. a translation. It must stay "Ad", "Advertisement" or "Sponsored". */
    val badgeLabel: String
        get() = (options["badgeLabel"] as? String)?.takeIf { it.isNotBlank() } ?: context.getString(R.string.nal_ad)

    fun px(dp: Float): Float = dp * context.resources.displayMetrics.density

    /** Dart sends an ARGB int; from 0x80000000 up it arrives as a Long. */
    @ColorInt
    private fun color(key: String, @ColorRes fallback: Int): Int =
        (options[key] as? Number)?.toInt() ?: runCatching { context.getColor(fallback) }.getOrDefault(Color.BLACK)
}
