package com.nativeads.native_ad_layouts

import android.content.Context
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Outline
import android.graphics.drawable.GradientDrawable
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.view.ViewOutlineProvider
import android.widget.Button
import android.widget.ImageView
import android.widget.TextView
import com.google.android.gms.ads.nativead.MediaView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.plugins.googlemobileads.NativeAdFactory
import java.util.Locale

/**
 * Builds the view of one [NativeAdLayout] and fills it from the ad.
 *
 * All layouts use the same view ids, and each one leaves out what it does not show. Only the ad's own
 * assets are handed to the [NativeAdView], so empty space in the card is never clickable.
 */
internal class LayoutNativeAdFactory(
    private val layout: NativeAdLayout,
    private val contextProvider: () -> Context?,
) : NativeAdFactory {

    override fun createNativeAd(nativeAd: NativeAd, customOptions: MutableMap<String, Any>?): NativeAdView {
        val base = checkNotNull(contextProvider()) { "The Flutter engine is gone" }
        val context = fixedFontScale(base)
        val style = NativeAdStyle(context, customOptions.orEmpty())
        val view = LayoutInflater.from(context).inflate(layout.layoutRes, null, false) as NativeAdView
        view.layoutParams = ViewGroup.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT,
        )
        applyStyle(view, style)
        bind(view, nativeAd)
        // Last: from here the SDK handles clicks and impressions on the views given to it above.
        view.setNativeAd(nativeAd)
        return view
    }

    /**
     * Flutter gives the ad a fixed height, so a large system font would push text out of the card and cut
     * the title, which AdMob does not allow. Text therefore keeps the designed size.
     */
    private fun fixedFontScale(base: Context): Context {
        if (base.resources.configuration.fontScale == 1f) return base
        val configuration = Configuration(base.resources.configuration).apply { fontScale = 1f }
        return base.createConfigurationContext(configuration)
    }

    // ── Look ──────────────────────────────────────────────

    private fun applyStyle(view: NativeAdView, style: NativeAdStyle) {
        view.find<View>(R.id.nal_card)?.let { card ->
            val radius = if (layout.framed) style.cardRadius else 0f
            card.background = GradientDrawable().apply {
                setColor(style.background)
                cornerRadius = radius
            }
            card.clipToOutline = true
            // In front of the content, so media that reaches the edge does not hide the border.
            card.foreground = if (!layout.framed) null else GradientDrawable().apply {
                cornerRadius = radius
                setStroke(style.px(1f).toInt().coerceAtLeast(1), style.border)
            }
        }
        view.find<View>(R.id.nal_media_frame)?.let { frame ->
            (frame.background?.mutate() as? GradientDrawable)?.setColor(style.mediaBackground)
            frame.clipToOutline = true
        }
        view.find<TextView>(R.id.nal_badge)?.let { badge ->
            badge.text = style.badgeLabel
            badge.setTextColor(style.badgeText)
            (badge.background?.mutate() as? GradientDrawable)?.setColor(style.badge)
        }
        view.find<Button>(R.id.nal_cta)?.let { cta ->
            cta.setTextColor(style.ctaText)
            cta.compoundDrawableTintList = ColorStateList.valueOf(style.ctaText)
            (cta.background?.mutate() as? GradientDrawable)?.let { shape ->
                shape.setColor(style.cta)
                // A button that is the bottom edge of the card stays square.
                val radius = style.ctaRadius
                if (radius != null && shape.cornerRadius > 0f) shape.cornerRadius = radius
            }
        }
        view.find<ImageView>(R.id.nal_icon)?.let { icon ->
            icon.outlineProvider = IconOutline
            icon.clipToOutline = true
        }
        view.find<TextView>(R.id.nal_headline)?.setTextColor(style.title)
        view.find<TextView>(R.id.nal_rating)?.setTextColor(if (hasStats(view)) style.title else style.rating)
        for (id in STAT_VALUES) view.find<TextView>(id)?.setTextColor(if (hasStats(view)) style.title else style.body)
        for (id in SECONDARY_TEXTS) view.find<TextView>(id)?.setTextColor(style.body)
    }

    /** Layouts L3 and F2 show rating, price and store as three columns with a caption each. */
    private fun hasStats(view: NativeAdView) = view.find<View>(R.id.nal_stats) != null

    private object IconOutline : ViewOutlineProvider() {
        override fun getOutline(view: View, outline: Outline) =
            outline.setRoundRect(0, 0, view.width, view.height, view.width * 0.24f)
    }

    // ── Content ───────────────────────────────────────────

    private fun bind(view: NativeAdView, ad: NativeAd) {
        view.find<TextView>(R.id.nal_headline)?.let {
            it.text = ad.headline
            view.headlineView = it
        }
        view.find<MediaView>(R.id.nal_media)?.let { media ->
            // The whole picture is shown: AdMob does not allow cutting it to the shape of the box.
            media.setImageScaleType(ImageView.ScaleType.FIT_CENTER)
            ad.mediaContent?.let { media.mediaContent = it }
            view.mediaView = media
        }
        view.find<ImageView>(R.id.nal_icon)?.let { icon ->
            val drawable = ad.icon?.drawable
            icon.visibility = if (drawable == null) View.GONE else View.VISIBLE
            if (drawable != null) {
                icon.setImageDrawable(drawable)
                view.iconView = icon
            }
        }

        view.showText(R.id.nal_cta, ad.callToAction) { view.callToActionView = it }
        view.showText(R.id.nal_body, ad.body) { view.bodyView = it }

        val rating = ad.starRating?.takeIf { it > 0 }?.let { String.format(Locale.getDefault(), "★ %.1f", it) }
        if (hasStats(view)) {
            val shown = listOf(
                view.showStat(R.id.nal_stat_rating, R.id.nal_rating, rating) { view.starRatingView = it },
                view.showStat(R.id.nal_stat_price, R.id.nal_price, ad.price) { view.priceView = it },
                view.showStat(R.id.nal_stat_store, R.id.nal_store, ad.store) { view.storeView = it },
            )
            view.find<View>(R.id.nal_stats)?.visibility = if (shown.any { it }) View.VISIBLE else View.GONE
            view.showText(R.id.nal_advertiser, ad.advertiser) { view.advertiserView = it }
            return
        }
        view.showText(R.id.nal_rating, rating) { view.starRatingView = it }
        // One line has room for one name: the advertiser if the ad has one, else the store.
        val advertiser = ad.advertiser?.takeIf { it.isNotBlank() }
        view.showText(R.id.nal_advertiser, advertiser) { view.advertiserView = it }
        view.showText(R.id.nal_store, if (advertiser == null) ad.store else null) { view.storeView = it }
    }

    private inline fun <reified T : View> View.find(id: Int): T? = findViewById<View?>(id) as? T

    /** Shows [text] in the view and hands the view to the ad, or hides it when the ad has no such text. */
    private fun NativeAdView.showText(id: Int, text: String?, assign: (View) -> Unit): Boolean {
        val target = find<TextView>(id) ?: return false
        val visible = !text.isNullOrBlank()
        target.visibility = if (visible) View.VISIBLE else View.GONE
        if (visible) {
            target.text = text
            assign(target)
        }
        return visible
    }

    private fun NativeAdView.showStat(column: Int, id: Int, text: String?, assign: (View) -> Unit): Boolean {
        val visible = showText(id, text, assign)
        find<View>(column)?.visibility = if (visible) View.VISIBLE else View.GONE
        return visible
    }

    private companion object {
        val STAT_VALUES = intArrayOf(R.id.nal_price, R.id.nal_store)
        val SECONDARY_TEXTS = intArrayOf(
            R.id.nal_body,
            R.id.nal_advertiser,
            R.id.nal_label_rating,
            R.id.nal_label_price,
            R.id.nal_label_store,
        )
    }
}
