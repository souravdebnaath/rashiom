package com.rashiom.dailyrashifal

import android.content.Context
import android.content.ComponentName
import android.content.Intent
import android.graphics.BitmapFactory
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.app.WallpaperManager
import android.media.MediaPlayer
import android.provider.CalendarContract
import android.service.wallpaper.WallpaperService
import android.view.SurfaceHolder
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
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin
import io.flutter.plugins.googlemobileads.NativeAdFactory

class MainActivity : FlutterActivity() {
    private var routeChannel: MethodChannel? = null

    override fun getInitialRoute(): String? {
        return routeFromIntent(intent) ?: super.getInitialRoute()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        routeFromIntent(intent)?.let { route ->
            routeChannel?.invokeMethod("openRoute", route)
        }
    }

    private fun routeFromIntent(intent: Intent?): String? {
        val directRoute = intent?.getStringExtra("route")
        if (!directRoute.isNullOrBlank()) return directRoute
        val data = intent?.data ?: return null
        if (data.scheme != "rashiom") return null
        val target = when {
            data.host?.isNotBlank() == true -> data.host
            data.pathSegments.isNotEmpty() -> data.pathSegments.first()
            else -> null
        } ?: return null
        return when (target.lowercase().replace("-", "_")) {
            "home" -> "/"
            "weather", "weather_alert" -> "/weather"
            "rashifal", "horoscope", "daily_horoscope" -> "/horoscope"
            "panchang" -> "/panchang"
            "calendar" -> "/calendar"
            "puja", "festival" -> "/puja"
            "purnima" -> "/purnima"
            "amavasya" -> "/amavasya"
            "ekadashi" -> "/ekadashi"
            "kundli", "kundali" -> "/kundli"
            "matchmaking", "love_match" -> "/matchmaking"
            "kaaldrishti" -> "/ai-jyotish"
            "shorts", "video" -> "/shorts"
            "notifications", "notification" -> "/notifications"
            "live_wallpaper" -> "/live-wallpaper"
            "know_your_future", "future_cards" -> "/know-your-future"
            "hanuman_chalisa" -> "/mantra/hanuman-chalisa"
            "mahamrityunjaya", "mahamrityunjaya_mantra" -> "/mantra/maha-mrityunjaya"
            else -> null
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        GoogleMobileAdsPlugin.registerNativeAdFactory(
            flutterEngine,
            "rashiomNative",
            RashiOmNativeAdFactory(this)
        )
        routeChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "rashiom/deeplink"
        )
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "rashiom/wallpaper"
        ).setMethodCallHandler { call, result ->
            if (call.method == "setLiveWallpaper") {
                val path = call.argument<String>("path")
                if (path.isNullOrBlank()) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                try {
                    getSharedPreferences("rashiom_wallpaper", Context.MODE_PRIVATE)
                        .edit()
                        .putString("video_path", path)
                        .apply()
                    val intent = Intent(WallpaperManager.ACTION_CHANGE_LIVE_WALLPAPER).apply {
                        putExtra(
                            WallpaperManager.EXTRA_LIVE_WALLPAPER_COMPONENT,
                            ComponentName(this@MainActivity, RashiOmLiveWallpaperService::class.java)
                        )
                    }
                    startActivity(intent)
                    result.success(true)
                } catch (_: Exception) {
                    try {
                        startActivity(Intent(WallpaperManager.ACTION_LIVE_WALLPAPER_CHOOSER))
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
            } else if (call.method == "setWallpaper") {
                val path = call.argument<String>("path")
                if (path.isNullOrBlank()) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                try {
                    val bitmap = BitmapFactory.decodeFile(path)
                    if (bitmap == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val wallpaperManager = WallpaperManager.getInstance(this)
                    wallpaperManager.setBitmap(bitmap)
                    result.success(true)
                } catch (_: Exception) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "rashiom/panjika_events"
        ).setMethodCallHandler { call, result ->
            if (call.method == "addCalendarEvent") {
                val title = call.argument<String>("title") ?: "RashiOm Event"
                val description = call.argument<String>("description") ?: ""
                val startMillis = call.argument<Long>("startMillis")
                val endMillis = call.argument<Long>("endMillis")
                if (startMillis == null || endMillis == null) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                try {
                    val intent = Intent(Intent.ACTION_INSERT).apply {
                        data = CalendarContract.Events.CONTENT_URI
                        putExtra(CalendarContract.Events.TITLE, title)
                        putExtra(CalendarContract.Events.DESCRIPTION, description)
                        putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, startMillis)
                        putExtra(CalendarContract.EXTRA_EVENT_END_TIME, endMillis)
                        putExtra(CalendarContract.Events.ALL_DAY, false)
                    }
                    startActivity(intent)
                    result.success(true)
                } catch (_: Exception) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        routeChannel = null
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, "rashiomNative")
        super.cleanUpFlutterEngine(flutterEngine)
    }
}

class RashiOmLiveWallpaperService : WallpaperService() {
    override fun onCreateEngine(): Engine = VideoWallpaperEngine()

    inner class VideoWallpaperEngine : Engine() {
        private var mediaPlayer: MediaPlayer? = null
        private var visible = false

        override fun onSurfaceCreated(holder: SurfaceHolder) {
            super.onSurfaceCreated(holder)
            startPlayer(holder)
        }

        override fun onVisibilityChanged(visible: Boolean) {
            this.visible = visible
            mediaPlayer?.let {
                if (visible) {
                    if (!it.isPlaying) it.start()
                } else if (it.isPlaying) {
                    it.pause()
                }
            }
        }

        override fun onSurfaceDestroyed(holder: SurfaceHolder) {
            releasePlayer()
            super.onSurfaceDestroyed(holder)
        }

        override fun onDestroy() {
            releasePlayer()
            super.onDestroy()
        }

        private fun startPlayer(holder: SurfaceHolder) {
            releasePlayer()
            val path = getSharedPreferences("rashiom_wallpaper", Context.MODE_PRIVATE)
                .getString("video_path", null)
            if (path.isNullOrBlank()) return
            try {
                mediaPlayer = MediaPlayer().apply {
                    setDataSource(path)
                    setSurface(holder.surface)
                    isLooping = true
                    setVolume(0f, 0f)
                    setOnPreparedListener { player ->
                        if (visible || isVisible) player.start()
                    }
                    prepareAsync()
                }
            } catch (_: Exception) {
                releasePlayer()
            }
        }

        private fun releasePlayer() {
            mediaPlayer?.setOnPreparedListener(null)
            mediaPlayer?.release()
            mediaPlayer = null
        }
    }
}

class RashiOmNativeAdFactory(private val context: Context) :
    NativeAdFactory {
    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        val layout = customOptions?.get("layout")?.toString() ?: "wide"
        val isLifeCard = layout == "lifeCard"
        val isPanchangBox = layout == "panchangBox"
        val isPanjikaList = layout == "panjikaList"
        val isTodaySlider = layout == "todaySlider"
        val isShortsFull = layout == "shortsFull"
        val isShortsFullScreen = layout == "shortsFullScreen"
        val isSquare = layout == "square"
        val isFeed = layout == "feed" || layout == "feedCompact"
        val isFeedCompact = layout == "feedCompact"
        val isWeather = layout == "weather"
        val isWeatherFeed = layout == "weatherFeed"
        val isVertical = isSquare || isFeed || isShortsFull || isShortsFullScreen || isTodaySlider || isWeatherFeed
        val isCompact = layout == "compact" || isPanchangBox || isPanjikaList || isWeather
        val adView = NativeAdView(context)
        val radius = dp(if (isShortsFullScreen) 0 else if (isShortsFull) 24 else 16)
        val background = GradientDrawable().apply {
            setColor(
                when {
                    isLifeCard -> Color.TRANSPARENT
                    isPanjikaList -> Color.TRANSPARENT
                    isShortsFullScreen -> Color.TRANSPARENT
                    isShortsFull -> Color.argb(178, 14, 6, 31)
                    else -> Color.rgb(255, 250, 241)
                }
            )
        }
        background.cornerRadius = radius.toFloat()
        if (!isLifeCard && !isPanjikaList && !isShortsFull && !isShortsFullScreen) {
            background.setStroke(dp(1), Color.argb(if (isPanchangBox || isTodaySlider) 45 else 70, 111, 33, 183))
        } else if (isShortsFull) {
            background.setStroke(dp(1), Color.argb(72, 255, 215, 106))
        }
        adView.background = background
        val padX = when {
            isShortsFullScreen -> 0
            isPanchangBox -> 4
            isPanjikaList -> 14
            isShortsFull || isLifeCard -> 14
            isCompact || isTodaySlider -> 8
            isWeather -> 8
            isWeatherFeed -> 10
            else -> 10
        }
        val padY = when {
            isShortsFullScreen -> 0
            isPanchangBox -> 4
            isPanjikaList -> 12
            isShortsFull || isLifeCard -> 14
            isCompact || isTodaySlider -> 7
            isWeather -> 6
            isWeatherFeed -> 9
            else -> 9
        }
        adView.setPadding(dp(padX), dp(padY), dp(padX), dp(padY))

        if (isShortsFullScreen) {
            return createShortsFullScreenNativeAd(nativeAd, adView)
        }

        val row = LinearLayout(context).apply {
            orientation = if (isVertical) LinearLayout.VERTICAL else LinearLayout.HORIZONTAL
            gravity = if (isVertical) Gravity.CENTER_HORIZONTAL else Gravity.CENTER_VERTICAL
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
        }

        val mediaHeightDp = when {
            isShortsFull -> 340
            isTodaySlider -> 34
            isFeedCompact -> 112
            isFeed || isWeatherFeed -> 154
            else -> 132
        }
        val mediaWidthDp = if (isLifeCard) 92 else 132
        val mediaOuterParams = if (isVertical) {
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(mediaHeightDp)
            ).apply {
                bottomMargin = dp(
                    when {
                        isShortsFull -> 16
                        isTodaySlider -> 5
                        isFeedCompact -> 8
                        isWeatherFeed -> 10
                        else -> 10
                    }
                )
            }
        } else {
            LinearLayout.LayoutParams(
                dp(mediaWidthDp),
                LinearLayout.LayoutParams.MATCH_PARENT
            ).apply {
                marginStart = dp(if (isLifeCard) 8 else 12)
            }
        }
        val mediaContainer = createExtendedMediaContainer(
            outerLayoutParams = mediaOuterParams,
            bannerHeightDp = if (isTodaySlider) 4 else if (isCompact) 8 else 10,
            cornerRadiusDp = if (isShortsFullScreen) 0 else 8,
            isShortsStyle = isShortsFull || isShortsFullScreen,
        )
        val media = mediaContainer.mediaView
        val icon = ImageView(context).apply {
            layoutParams = LinearLayout.LayoutParams(dp(58), dp(58)).apply {
                marginEnd = dp(10)
            }
            scaleType = ImageView.ScaleType.CENTER_CROP
            setBackground(GradientDrawable().apply {
                cornerRadius = dp(16).toFloat()
                setColor(Color.rgb(239, 231, 248))
            })
            clipToOutline = true
        }
        val content = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = if (isVertical || isLifeCard || isPanchangBox || isPanjikaList || isShortsFull || isShortsFullScreen || isTodaySlider) Gravity.TOP else Gravity.CENTER_VERTICAL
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
            textSize = if (isCompact || isTodaySlider) 8f else 9f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(if (isShortsFull || isShortsFullScreen) Color.rgb(22, 0, 46) else Color.WHITE)
            setPadding(dp(5), dp(1), dp(5), dp(1))
            setBackground(GradientDrawable().apply {
                cornerRadius = dp(4).toFloat()
                setColor(if (isShortsFull || isShortsFullScreen) Color.rgb(255, 215, 106) else Color.rgb(111, 33, 183))
            })
        }
        badgeRow.addView(adLabel)

        val advertiser = TextView(context).apply {
            textSize = if (isCompact || isTodaySlider) 9f else 10f
            setTextColor(if (isShortsFull || isShortsFullScreen) Color.argb(210, 255, 255, 255) else Color.rgb(118, 108, 120))
            maxLines = 1
            setPadding(dp(7), 0, 0, 0)
            includeFontPadding = false
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        adView.advertiserView = advertiser
        badgeRow.addView(advertiser)

        val headline = TextView(context).apply {
            textSize = if (isShortsFullScreen) 16f else if (isShortsFull) 18f else if (isTodaySlider) 11f else if (isVertical) 16f else if (isCompact || isLifeCard || isWeather || isPanjikaList) 13f else 15f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(if (isShortsFull || isShortsFullScreen) Color.WHITE else Color.rgb(68, 57, 72))
            maxLines = if (isTodaySlider || isWeather) 1 else if (isVertical) 2 else if (isLifeCard) 2 else 2
            includeFontPadding = false
        }
        adView.headlineView = headline

        val body = TextView(context).apply {
            textSize = if (isShortsFullScreen) 12f else if (isShortsFull) 13f else if (isCompact || isLifeCard || isTodaySlider || isWeather || isPanjikaList) 10f else 14f
            setTextColor(if (isShortsFull || isShortsFullScreen) Color.argb(220, 255, 255, 255) else Color.rgb(86, 78, 88))
            maxLines = if (isShortsFullScreen) 2 else if (isShortsFull) 3 else if (isLifeCard) 3 else if (isTodaySlider || isWeather) 1 else if (isVertical) 2 else 2
            includeFontPadding = false
            setPadding(0, dp(if (isCompact || isTodaySlider) 2 else 3), 0, 0)
        }
        adView.bodyView = body

        val cta = Button(context).apply {
            textSize = if (isCompact || isTodaySlider) 11f else 13f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(32, 9, 66))
            includeFontPadding = false
            minHeight = 0
            minimumHeight = 0
            minWidth = 0
            minimumWidth = 0
            gravity = Gravity.CENTER
            setAllCaps(false)
            setPadding(dp(if (isCompact || isTodaySlider) 18 else 24), 0, dp(if (isCompact || isTodaySlider) 18 else 24), 0)
            setBackground(GradientDrawable(
                GradientDrawable.Orientation.LEFT_RIGHT,
                intArrayOf(Color.rgb(255, 216, 107), Color.rgb(255, 181, 30))
            ).apply {
                cornerRadius = dp(18).toFloat()
            })
            layoutParams = LinearLayout.LayoutParams(
                if (isVertical || isLifeCard || isShortsFull || isShortsFullScreen || isTodaySlider) LinearLayout.LayoutParams.WRAP_CONTENT else dp(150),
                dp(if (isTodaySlider) 30 else if (isCompact || isFeedCompact || isLifeCard || isWeather) 36 else 42)
            ).apply {
                topMargin = dp(if (isTodaySlider) 4 else if (isCompact || isFeedCompact || isLifeCard || isWeather) 4 else if (isShortsFull || isShortsFullScreen) 10 else 8)
            }
        }
        adView.callToActionView = cta

        if (isCompact) {
            adView.iconView = icon
            row.addView(icon)
        } else if (isVertical) {
            adView.mediaView = media
            row.addView(mediaContainer.root)
        }
        if (isShortsFullScreen) {
            content.layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            content.setPadding(dp(14), dp(10), dp(14), dp(14))
            content.setBackground(GradientDrawable().apply {
                setColor(Color.argb(222, 0, 0, 0))
            })
        }
        if (isShortsFullScreen) {
            adView.iconView = icon
            val textColumn = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER_VERTICAL
                layoutParams = LinearLayout.LayoutParams(
                    0,
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                    1f
                )
            }
            val infoRow = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
                )
            }
            textColumn.addView(badgeRow)
            textColumn.addView(headline)
            textColumn.addView(body)
            textColumn.addView(cta)
            infoRow.addView(icon)
            infoRow.addView(textColumn)
            content.addView(infoRow)
        } else {
            content.addView(badgeRow)
            content.addView(headline)
            content.addView(body)
            content.addView(cta)
        }
        row.addView(content)
        if (!isCompact && !isVertical) {
            adView.mediaView = media
            row.addView(mediaContainer.root)
        }
        adView.addView(row)

        headline.text = nativeAd.headline
        body.text = nativeAd.body
        body.visibility = if (nativeAd.body == null) View.GONE else View.VISIBLE
        cta.text = nativeAd.callToAction
        cta.visibility = if (nativeAd.callToAction == null) View.GONE else View.VISIBLE
        icon.setImageDrawable(nativeAd.icon?.drawable)
        icon.visibility = if (nativeAd.icon == null) View.GONE else View.VISIBLE
        advertiser.text = nativeAd.advertiser ?: ""
        advertiser.visibility = if (nativeAd.advertiser == null) View.GONE else View.VISIBLE
        adView.setNativeAd(nativeAd)
        return adView
    }

    private fun createShortsFullScreenNativeAd(
        nativeAd: NativeAd,
        adView: NativeAdView
    ): NativeAdView {
        val root = FrameLayout(context).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
        }

        val mediaContainer = createExtendedMediaContainer(
            outerLayoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            ),
            bannerHeightDp = 0,
            cornerRadiusDp = 0,
            isShortsStyle = true,
            fullBleed = true,
        )
        val media = mediaContainer.mediaView.apply {
            setBackgroundColor(Color.BLACK)
        }
        adView.mediaView = media
        root.addView(mediaContainer.root)

        val icon = ImageView(context).apply {
            layoutParams = LinearLayout.LayoutParams(dp(46), dp(46)).apply {
                bottomMargin = dp(16)
            }
            scaleType = ImageView.ScaleType.CENTER_CROP
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.rgb(239, 231, 248))
                setStroke(dp(1), Color.argb(130, 255, 255, 255))
            }
            clipToOutline = true
        }
        adView.iconView = icon

        val adLabel = TextView(context).apply {
            text = "AD"
            textSize = 9f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(22, 0, 46))
            setPadding(dp(5), dp(1), dp(5), dp(1))
            background = GradientDrawable().apply {
                cornerRadius = dp(4).toFloat()
                setColor(Color.rgb(255, 215, 106))
            }
        }

        val advertiser = TextView(context).apply {
            textSize = 11f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.argb(225, 255, 255, 255))
            maxLines = 1
            setPadding(dp(7), 0, 0, 0)
            setShadowLayer(4f, 0f, 1f, Color.argb(190, 0, 0, 0))
            includeFontPadding = false
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        adView.advertiserView = advertiser

        val badgeRow = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = dp(5)
            }
            addView(adLabel)
            addView(advertiser)
        }

        val headline = TextView(context).apply {
            textSize = 16f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            maxLines = 2
            setShadowLayer(5f, 0f, 2f, Color.argb(210, 0, 0, 0))
            includeFontPadding = false
        }
        adView.headlineView = headline

        val body = TextView(context).apply {
            textSize = 13f
            setTextColor(Color.argb(224, 255, 255, 255))
            maxLines = 2
            includeFontPadding = false
            setPadding(0, dp(4), 0, 0)
            setShadowLayer(4f, 0f, 1f, Color.argb(200, 0, 0, 0))
        }
        adView.bodyView = body

        val cta = Button(context).apply {
            textSize = 13f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(32, 9, 66))
            includeFontPadding = false
            minHeight = 0
            minimumHeight = 0
            minWidth = 0
            minimumWidth = 0
            gravity = Gravity.CENTER
            setAllCaps(false)
            setPadding(dp(18), 0, dp(18), 0)
            background = GradientDrawable(
                GradientDrawable.Orientation.LEFT_RIGHT,
                intArrayOf(Color.rgb(255, 216, 107), Color.rgb(255, 181, 30))
            ).apply {
                cornerRadius = dp(22).toFloat()
            }
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                dp(42)
            ).apply {
                topMargin = dp(10)
            }
        }
        adView.callToActionView = cta

        val textColumn = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.BOTTOM
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM
            ).apply {
                leftMargin = dp(14)
                rightMargin = dp(88)
                bottomMargin = dp(86)
            }
            addView(badgeRow)
            addView(headline)
            addView(body)
            addView(cta)
        }

        val sideRail = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            layoutParams = FrameLayout.LayoutParams(
                dp(74),
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM
            ).apply {
                gravity = Gravity.BOTTOM or Gravity.RIGHT
                rightMargin = dp(2)
                bottomMargin = dp(88)
            }
            addView(icon)
        }
        root.addView(sideRail)
        root.addView(textColumn)
        adView.addView(root)

        headline.text = nativeAd.headline
        body.text = nativeAd.body
        body.visibility = if (nativeAd.body == null) View.GONE else View.VISIBLE
        cta.text = nativeAd.callToAction
        cta.visibility = if (nativeAd.callToAction == null) View.GONE else View.VISIBLE
        icon.setImageDrawable(nativeAd.icon?.drawable)
        icon.visibility = if (nativeAd.icon == null) View.GONE else View.VISIBLE
        advertiser.text = nativeAd.advertiser ?: ""
        advertiser.visibility = if (nativeAd.advertiser == null) View.GONE else View.VISIBLE
        adView.setNativeAd(nativeAd)
        return adView
    }

    private data class ExtendedMediaContainer(
        val root: View,
        val mediaView: MediaView
    )

    /**
     * Wraps [MediaView] with branded top/bottom strips so letterbox gaps read as
     * intentional extended media chrome instead of black bars.
     */
    private fun createExtendedMediaContainer(
        outerLayoutParams: LinearLayout.LayoutParams,
        bannerHeightDp: Int,
        cornerRadiusDp: Int,
        isShortsStyle: Boolean,
        fullBleed: Boolean = false,
    ): ExtendedMediaContainer {
        val radius = dp(cornerRadiusDp).toFloat()
        val borderColor = if (isShortsStyle) {
            Color.argb(74, 255, 215, 106)
        } else {
            Color.argb(70, 111, 33, 183)
        }

        val frame = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = outerLayoutParams
            clipToOutline = cornerRadiusDp > 0
            if (cornerRadiusDp > 0) {
                background = GradientDrawable().apply {
                    cornerRadius = radius
                    setStroke(dp(1), borderColor)
                    setColor(Color.TRANSPARENT)
                }
            }
        }

        val media = MediaView(context).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                0,
                1f
            )
            setImageScaleType(ImageView.ScaleType.CENTER_CROP)
            setBackgroundColor(Color.TRANSPARENT)
        }

        if (fullBleed || bannerHeightDp <= 0) {
            frame.addView(
                media,
                LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.MATCH_PARENT
                )
            )
            return ExtendedMediaContainer(frame, media)
        }

        frame.addView(createMediaBannerStrip(bannerHeightDp, isTop = true, isShortsStyle, radius))
        frame.addView(media)
        frame.addView(createMediaBannerStrip(bannerHeightDp, isTop = false, isShortsStyle, radius))
        return ExtendedMediaContainer(frame, media)
    }

    private fun createExtendedMediaContainer(
        outerLayoutParams: FrameLayout.LayoutParams,
        bannerHeightDp: Int,
        cornerRadiusDp: Int,
        isShortsStyle: Boolean,
        fullBleed: Boolean = false,
    ): ExtendedMediaContainer {
        val linearParams = LinearLayout.LayoutParams(
            outerLayoutParams.width,
            outerLayoutParams.height
        )
        return createExtendedMediaContainer(
            outerLayoutParams = linearParams,
            bannerHeightDp = bannerHeightDp,
            cornerRadiusDp = cornerRadiusDp,
            isShortsStyle = isShortsStyle,
            fullBleed = fullBleed,
        )
    }

    private fun createMediaBannerStrip(
        heightDp: Int,
        isTop: Boolean,
        isShortsStyle: Boolean,
        cornerRadius: Float,
    ): View {
        val colors = if (isShortsStyle) {
            intArrayOf(
                Color.argb(220, 22, 0, 46),
                Color.argb(150, 111, 33, 183),
                Color.argb(210, 255, 181, 30),
            )
        } else {
            intArrayOf(
                Color.rgb(111, 33, 183),
                Color.rgb(156, 78, 214),
                Color.rgb(255, 216, 107),
            )
        }
        return View(context).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(heightDp)
            )
            background = GradientDrawable(
                if (isTop) GradientDrawable.Orientation.LEFT_RIGHT
                else GradientDrawable.Orientation.RIGHT_LEFT,
                colors
            ).apply {
                if (cornerRadius > 0f) {
                    val radii = if (isTop) {
                        floatArrayOf(
                            cornerRadius, cornerRadius,
                            cornerRadius, cornerRadius,
                            0f, 0f,
                            0f, 0f
                        )
                    } else {
                        floatArrayOf(
                            0f, 0f,
                            0f, 0f,
                            cornerRadius, cornerRadius,
                            cornerRadius, cornerRadius
                        )
                    }
                    cornerRadii = radii
                }
            }
        }
    }

    private fun dp(value: Int): Int {
        return (value * context.resources.displayMetrics.density).toInt()
    }
}
