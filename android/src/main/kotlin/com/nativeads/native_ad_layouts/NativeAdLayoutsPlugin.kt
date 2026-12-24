package com.nativeads.native_ad_layouts

import android.app.Activity
import android.content.Context
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin
import java.lang.ref.WeakReference

/**
 * Registers one native ad factory per [NativeAdLayout] with google_mobile_ads.
 *
 * Flutter adds this plugin by itself, so an app needs no code in its MainActivity.
 */
class NativeAdLayoutsPlugin : FlutterPlugin, ActivityAware {
    private var engine: FlutterEngine? = null
    private var appContext: Context? = null
    private var activity: WeakReference<Activity>? = null
    private var registered = false

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        @Suppress("DEPRECATION")
        engine = binding.flutterEngine
        register()
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val engine = engine
        if (registered && engine != null) {
            NativeAdLayout.entries.forEach {
                GoogleMobileAdsPlugin.unregisterNativeAdFactory(engine, it.factoryId)
            }
        }
        registered = false
        this.engine = null
        appContext = null
        activity = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = WeakReference(binding.activity)
        // google_mobile_ads was not there yet if the engine attached it after this plugin.
        register()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onDetachedFromActivity() {
        activity = null
    }

    private fun register() {
        val engine = engine ?: return
        if (registered) return
        if (!engine.plugins.has(GoogleMobileAdsPlugin::class.java)) {
            Log.w(TAG, "google_mobile_ads is not attached yet, the layouts are registered later")
            return
        }
        NativeAdLayout.entries.forEach { layout ->
            GoogleMobileAdsPlugin.registerNativeAdFactory(
                engine,
                layout.factoryId,
                LayoutNativeAdFactory(layout) { activity?.get() ?: appContext },
            )
        }
        registered = true
    }

    private companion object {
        const val TAG = "NativeAdLayouts"
    }
}
