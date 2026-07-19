package com.rashiom.dailyrashifal

import android.content.Context
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import com.google.android.gms.ads.nativead.MediaView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin
import io.flutter.plugins.googlemobileads.NativeAdFactory

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        GoogleMobileAdsPlugin.registerNativeAdFactory(
            flutterEngine,
            "rashiomNative",
            RashiOmNativeAdFactory(this)
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, "rashiomNative")
        super.cleanUpFlutterEngine(flutterEngine)
    }
}

class RashiOmNativeAdFactory(private val context: Context) :
    NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        val layout = customOptions?.get("layout")?.toString() ?: "wide"
        val isSquare = layout == "square"
        val isFeed = layout == "feed" || layout == "feedCompact"
        val isFeedCompact = layout == "feedCompact"
        val isVertical = isSquare || isFeed
        val isCompact = layout == "compact"
        val adView = NativeAdView(context)
        val radius = dp(22)
        val background = GradientDrawable(
            GradientDrawable.Orientation.TL_BR,
            intArrayOf(Color.rgb(36, 16, 79), Color.rgb(18, 10, 50), Color.rgb(8, 5, 30))
        )
        background.cornerRadius = radius.toFloat()
        background.setStroke(dp(1), Color.argb(130, 216, 168, 79))
        adView.background = background
        adView.setPadding(
            dp(if (isCompact) 10 else 12),
            dp(if (isCompact) 8 else 10),
            dp(if (isCompact) 10 else 12),
            dp(if (isCompact) 8 else 10)
        )

        val row = LinearLayout(context).apply {
            orientation = if (isVertical) LinearLayout.VERTICAL else LinearLayout.HORIZONTAL
            gravity = if (isVertical) Gravity.CENTER_HORIZONTAL else Gravity.CENTER_VERTICAL
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
        }

        val media = MediaView(context).apply {
            layoutParams = if (isVertical) {
                LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    dp(if (isFeedCompact) 112 else if (isFeed) 154 else 132)
                ).apply {
                    bottomMargin = dp(if (isFeedCompact) 8 else 10)
                }
            } else {
                LinearLayout.LayoutParams(dp(120), dp(120)).apply {
                    marginEnd = dp(14)
                }
            }
            setBackground(GradientDrawable().apply {
                cornerRadius = dp(18).toFloat()
                setColor(Color.argb(80, 8, 5, 30))
            })
            foreground = GradientDrawable().apply {
                cornerRadius = dp(18).toFloat()
                setStroke(dp(1), Color.argb(90, 216, 168, 79))
            }
            clipToOutline = true
        }
        val icon = ImageView(context).apply {
            layoutParams = LinearLayout.LayoutParams(dp(58), dp(58)).apply {
                marginEnd = dp(10)
            }
            scaleType = ImageView.ScaleType.CENTER_CROP
            setBackground(GradientDrawable().apply {
                cornerRadius = dp(16).toFloat()
                setColor(Color.argb(80, 8, 5, 30))
            })
            clipToOutline = true
        }
        val content = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = if (isVertical) Gravity.TOP else Gravity.CENTER_VERTICAL
            layoutParams = if (isVertical) {
                LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    0,
                    1f
                )
            } else {
                LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, 1f)
            }
        }

        val badgeRow = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = dp(5)
            }
        }
        val adLabel = TextView(context).apply {
            text = "AD"
            textSize = if (isCompact) 8f else 9f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(8, 5, 30))
            setPadding(dp(6), dp(2), dp(6), dp(2))
            setBackground(GradientDrawable().apply {
                cornerRadius = dp(99).toFloat()
                setColor(Color.rgb(216, 168, 79))
            })
        }
        badgeRow.addView(adLabel)

        val advertiser = TextView(context).apply {
            textSize = if (isCompact) 9f else 10f
            setTextColor(Color.argb(220, 247, 231, 181))
            maxLines = 1
            setPadding(dp(7), 0, 0, 0)
            includeFontPadding = false
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        adView.advertiserView = advertiser
        badgeRow.addView(advertiser)

        val headline = TextView(context).apply {
            textSize = if (isVertical) 16f else if (isCompact) 13f else 15f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(255, 248, 231))
            maxLines = if (isVertical) 2 else 1
            includeFontPadding = false
        }
        adView.headlineView = headline

        val body = TextView(context).apply {
            textSize = if (isCompact) 10f else 12f
            setTextColor(Color.rgb(185, 167, 217))
            maxLines = if (isVertical) 2 else 1
            includeFontPadding = false
            setPadding(0, dp(if (isCompact) 2 else 4), 0, 0)
        }
        adView.bodyView = body

        val cta = Button(context).apply {
            textSize = if (isCompact) 10f else 12f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(8, 5, 30))
            minHeight = 0
            minimumHeight = 0
            minWidth = 0
            minimumWidth = 0
            setPadding(dp(if (isCompact) 10 else 14), dp(5), dp(if (isCompact) 10 else 14), dp(5))
            setBackground(GradientDrawable(
                GradientDrawable.Orientation.LEFT_RIGHT,
                intArrayOf(Color.rgb(247, 231, 181), Color.rgb(255, 184, 77))
            ).apply {
                cornerRadius = dp(999).toFloat()
            })
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                dp(if (isCompact || isFeedCompact) 28 else 36)
            ).apply {
                topMargin = dp(if (isCompact || isFeedCompact) 4 else 8)
            }
        }
        adView.callToActionView = cta

        if (isCompact) {
            adView.iconView = icon
            row.addView(icon)
        } else {
            adView.mediaView = media
            row.addView(media)
        }
        content.addView(badgeRow)
        content.addView(headline)
        content.addView(body)
        content.addView(cta)
        row.addView(content)
        adView.addView(row)

        headline.text = nativeAd.headline
        body.text = nativeAd.body
        body.visibility = if (nativeAd.body == null) View.GONE else View.VISIBLE
        cta.text = nativeAd.callToAction
        cta.visibility = if (nativeAd.callToAction == null) View.GONE else View.VISIBLE
        icon.setImageDrawable(nativeAd.icon?.drawable)
        icon.visibility = if (nativeAd.icon == null) View.GONE else View.VISIBLE
        advertiser.text = nativeAd.advertiser ?: "Sponsored"
        adView.setNativeAd(nativeAd)
        return adView
    }

    private fun dp(value: Int): Int {
        return (value * context.resources.displayMetrics.density).toInt()
    }
}
