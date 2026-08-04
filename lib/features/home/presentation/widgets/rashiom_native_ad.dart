import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/mobile_ads_init.dart';
import '../../../../core/debug/ad_debug_log.dart';
import '../../../../core/theme/app_colors.dart';

class RashiOmNativeAd extends StatefulWidget {
  final String adUnitId;
  final double height;
  final String layout;

  const RashiOmNativeAd({
    super.key,
    this.adUnitId = topAdUnitId,
    this.height = 156,
    this.layout = 'wide',
  });

  const RashiOmNativeAd.square({super.key})
    : adUnitId = squareAdUnitId,
      height = 292,
      layout = 'square';

  const RashiOmNativeAd.feed({super.key, this.adUnitId = topAdUnitId})
    : height = 304,
      layout = 'feed';

  const RashiOmNativeAd.feedCompact({super.key, this.adUnitId = topAdUnitId})
    : height = 244,
      layout = 'feedCompact';

  const RashiOmNativeAd.panjikaList({
    super.key,
    this.adUnitId = feedRecyclerNativeAdUnitId,
  }) : height = 126,
       layout = 'panjikaList';

  const RashiOmNativeAd.weatherFeed({
    super.key,
    this.adUnitId = weatherHourlyNativeAdUnitId,
  }) : height = 280,
       layout = 'weatherFeed';

  static const topAdUnitId = 'ca-app-pub-8613163122451305/4601927271';
  static const squareAdUnitId = 'ca-app-pub-8613163122451305/1401048869';
  static const recyclerNativeAdUnitId =
      'ca-app-pub-8613163122451305/8769640097';
  static const feedRecyclerNativeAdUnitId = recyclerNativeAdUnitId;
  static const todayBoxNativeAdUnitId =
      'ca-app-pub-8613163122451305/9041230111';
  static const shortsNativeAdUnitId = 'ca-app-pub-8613163122451305/1901226835';
  static const shortsFullScreenNativeAdUnitId =
      'ca-app-pub-8613163122451305/4835787027';
  static const godListNativeAdUnitId = 'ca-app-pub-8613163122451305/2110658555';
  static const homeGridNativeAdUnitId =
      'ca-app-pub-8613163122451305/6533379050';
  static const homeMediumRectangleAdUnitId =
      'ca-app-pub-8613163122451305/1436844908';
  static const weatherHourlyNativeAdUnitId =
      'ca-app-pub-8613163122451305/7146135451';
  static const weatherUvNativeAdUnitId =
      'ca-app-pub-8613163122451305/3203286941';
  static const weatherMediumRectangleAdUnitId = homeMediumRectangleAdUnitId;
  static const rashifalBottomNativeAdUnitId =
      'ca-app-pub-8613163122451305/1428607632';

  @override
  State<RashiOmNativeAd> createState() => _RashiOmNativeAdState();
}

class _RashiOmNativeAdState extends State<RashiOmNativeAd> {
  static final Map<String, DateTime> _nextLoadAfterByUnit = {};
  static int _inflightLoads = 0;
  static const _maxInflightLoads = 3;

  NativeAd? _ad;
  bool _loaded = false;
  int _loadAttempt = 0;
  bool _loadScheduled = false;
  Timer? _loadTimer;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      _loadAd();
    }
  }

  void _loadAd() {
    if (_loadScheduled || _loaded) return;
    unawaited(_loadAdAsync());
  }

  Future<void> _loadAdAsync() async {
    if (_loadScheduled || _loaded || !mounted) return;
    await MobileAdsInit.ensureInitialized();
    if (!mounted || _loaded) return;

    final adUnitId = widget.adUnitId;

    final now = DateTime.now();
    final nextLoadAfter = _nextLoadAfterByUnit[adUnitId];
    if (nextLoadAfter != null && now.isBefore(nextLoadAfter)) {
      _scheduleLoad(nextLoadAfter.difference(now));
      return;
    }

    if (_inflightLoads >= _maxInflightLoads) {
      // #region agent log
      AdDebugLog.log(
        hypothesisId: 'H2',
        location: 'rashiom_native_ad.dart:_loadAdAsync',
        message: 'native_throttled_inflight_cap',
        data: {
          'adUnitId': adUnitId,
          'layout': _effectiveLayout,
          'inflightLoads': _inflightLoads,
          'maxInflight': _maxInflightLoads,
        },
      );
      // #endregion
      _scheduleLoad(const Duration(milliseconds: 900));
      return;
    }

    _loadAttempt++;
    _inflightLoads += 1;
    unawaited(
      AnalyticsService.instance.logAdEvent(
        event: 'request',
        adFormat: 'native',
        adUnitId: adUnitId,
        placement: _effectiveLayout,
      ),
    );
    final ad = NativeAd(
      adUnitId: adUnitId,
      factoryId: 'rashiomNative',
      customOptions: {'layout': _effectiveLayout},
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          _inflightLoads = (_inflightLoads - 1).clamp(0, _maxInflightLoads);
          // #region agent log
          AdDebugLog.log(
            hypothesisId: 'H2',
            location: 'rashiom_native_ad.dart:onAdLoaded',
            message: 'native_loaded',
            data: {
              'adUnitId': adUnitId,
              'layout': _effectiveLayout,
              'attempt': _loadAttempt,
            },
          );
          // #endregion
          if (!mounted) {
            ad.dispose();
            return;
          }
          _loadAttempt = 0;
          _nextLoadAfterByUnit.remove(adUnitId);
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'loaded',
              adFormat: 'native',
              adUnitId: adUnitId,
              placement: _effectiveLayout,
            ),
          );
          setState(() {
            _ad?.dispose();
            _ad = ad as NativeAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          _inflightLoads = (_inflightLoads - 1).clamp(0, _maxInflightLoads);
          ad.dispose();
          // #region agent log
          AdDebugLog.log(
            hypothesisId: 'H4',
            location: 'rashiom_native_ad.dart:onAdFailedToLoad',
            message: 'native_load_failed',
            data: {
              'adUnitId': adUnitId,
              'layout': _effectiveLayout,
              'attempt': _loadAttempt,
              'code': error.code,
              'domain': error.domain,
              'message': error.message,
              'retryDelaySec': _retryDelay(error).inSeconds,
            },
          );
          // #endregion
          if (mounted) {
            _debugLogAdFailure(error);
            setState(() {
              _loaded = false;
            });
            final retryDelay = _retryDelay(error);
            _nextLoadAfterByUnit[adUnitId] = DateTime.now().add(retryDelay);
            unawaited(
              AnalyticsService.instance.logAdEvent(
                event: 'failed',
                adFormat: 'native',
                adUnitId: adUnitId,
                placement: _effectiveLayout,
                errorCode: '${error.domain}:${error.code}',
              ),
            );
            if (_loadAttempt < 3) {
              _scheduleLoad(retryDelay);
            }
          }
        },
        onAdImpression: (ad) {
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'impression',
              adFormat: 'native',
              adUnitId: adUnitId,
              placement: _effectiveLayout,
            ),
          );
        },
      ),
    );
    ad.load();
  }

  void _scheduleLoad(Duration delay) {
    _loadScheduled = true;
    _loadTimer?.cancel();
    _loadTimer = Timer(delay, () {
      _loadScheduled = false;
      if (mounted && !_loaded) _loadAd();
    });
  }

  String get _effectiveLayout {
    if (widget.layout == 'weather') return 'weather';
    if (widget.layout == 'weatherFeed') return 'weatherFeed';
    if (widget.height <= 112 && widget.layout == 'wide') return 'compact';
    return widget.layout;
  }

  Duration _retryDelay(LoadAdError error) {
    if (error.code == 3) {
      return Duration(seconds: 45 * _loadAttempt);
    }
    return Duration(seconds: 10 * _loadAttempt);
  }

  void _debugLogAdFailure(LoadAdError error) {
    if (!kDebugMode) return;
    debugPrint(
      'RashiOmNativeAd failed '
      'unit=${widget.adUnitId} '
      'layout=$_effectiveLayout '
      'attempt=$_loadAttempt '
      'code=${error.code} '
      'domain=${error.domain} '
      'message=${error.message}',
    );
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) {
      return _NativeAdSkeleton(height: widget.height, layout: widget.layout);
    }

    if (widget.layout == 'panjikaList') {
      return SizedBox(
        height: widget.height,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AdWidget(ad: _ad!),
        ),
      );
    }

    if (widget.layout == 'lifeCard' ||
        widget.layout == 'panchangBox' ||
        widget.layout == 'todaySlider' ||
        widget.layout == 'shortsFull' ||
        widget.layout == 'shortsFullScreen') {
      return SizedBox(
        height: widget.height,
        width: double.infinity,
        child: ClipRect(child: AdWidget(ad: _ad!)),
      );
    }

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AdWidget(ad: _ad!),
    );
  }
}

class _NativeAdSkeleton extends StatelessWidget {
  final double height;
  final String layout;

  const _NativeAdSkeleton({required this.height, required this.layout});

  @override
  Widget build(BuildContext context) {
    if (layout == 'lifeCard') {
      return SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: _horizontalSkeleton(false),
        ),
      );
    }
    if (layout == 'panchangBox') {
      return SizedBox(height: height, child: _horizontalSkeleton(true));
    }
    if (layout == 'panjikaList') {
      return SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
          child: _horizontalSkeleton(true),
        ),
      );
    }
    if (layout == 'todaySlider') {
      return SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _SkeletonBlock(width: double.infinity, height: 34, radius: 10),
              SizedBox(height: 7),
              _SkeletonBlock(width: 34, height: 13, radius: 99),
              SizedBox(height: 6),
              _SkeletonBlock(width: double.infinity, height: 12),
              SizedBox(height: 5),
              _SkeletonBlock(
                width: 82,
                height: 19,
                radius: 99,
                color: AppColors.goldLight,
              ),
            ],
          ),
        ),
      );
    }
    if (layout == 'shortsFullScreen') {
      return Container(
        height: height,
        color: Colors.black,
        child: const Center(
          child: SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
              color: Colors.white54,
              strokeWidth: 2.5,
            ),
          ),
        ),
      );
    }
    if (layout == 'shortsFull') {
      return Container(
        height: height,
        color: Colors.transparent,
        padding: const EdgeInsets.fromLTRB(18, 120, 18, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Expanded(
              child: _SkeletonBlock(
                width: double.infinity,
                height: double.infinity,
                radius: 22,
                color: Color(0x553B1B70),
              ),
            ),
            SizedBox(height: 16),
            _SkeletonBlock(
              width: 46,
              height: 18,
              radius: 999,
              color: Color(0xFFFFD76A),
            ),
            SizedBox(height: 12),
            _SkeletonBlock(
              width: double.infinity,
              height: 18,
              color: Color(0x66FFFFFF),
            ),
            SizedBox(height: 8),
            _SkeletonBlock(width: 180, height: 14, color: Color(0x44FFFFFF)),
          ],
        ),
      );
    }

    final compact = height <= 140;
    final vertical =
        layout == 'square' ||
        layout == 'feed' ||
        layout == 'feedCompact' ||
        layout == 'weatherFeed';
    final padding = compact ? 10.0 : 14.0;
    return Container(
      height: height,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
      ),
      child: vertical ? _verticalSkeleton() : _horizontalSkeleton(compact),
    );
  }

  Widget _verticalSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Expanded(
          child: _SkeletonBlock(
            width: double.infinity,
            height: double.infinity,
          ),
        ),
        SizedBox(height: 12),
        _SkeletonBlock(width: 48, height: 16, radius: 999),
        SizedBox(height: 10),
        _SkeletonBlock(width: double.infinity, height: 17),
        SizedBox(height: 8),
        _SkeletonBlock(width: 172, height: 13),
        SizedBox(height: 12),
        _SkeletonBlock(
          width: 112,
          height: 34,
          radius: 18,
          color: AppColors.goldLight,
        ),
      ],
    );
  }

  Widget _horizontalSkeleton(bool compact) {
    return Row(
      children: [
        _SkeletonBlock(
          width: compact ? height * 0.46 : height * 0.58,
          height: compact ? height * 0.46 : height * 0.58,
        ),
        SizedBox(width: compact ? 10 : 14),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SkeletonBlock(
                width: compact ? 38 : 44,
                height: compact ? 14 : 18,
                radius: 999,
              ),
              SizedBox(height: compact ? 6 : 10),
              _SkeletonBlock(width: double.infinity, height: compact ? 13 : 16),
              SizedBox(height: compact ? 6 : 8),
              _SkeletonBlock(width: 150, height: compact ? 12 : 14),
              SizedBox(height: compact ? 8 : 14),
              _SkeletonBlock(
                width: compact ? 96 : 112,
                height: compact ? 26 : 34,
                radius: 18,
                color: AppColors.goldLight,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final Color? color;

  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.radius = 12,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? AppColors.primary.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.28)),
      ),
    );
  }
}

class RashiOmMediumRectangleAd extends StatefulWidget {
  final String adUnitId;
  final String placement;

  const RashiOmMediumRectangleAd({
    super.key,
    this.adUnitId = RashiOmNativeAd.homeMediumRectangleAdUnitId,
    this.placement = 'home_grid',
  });

  @override
  State<RashiOmMediumRectangleAd> createState() =>
      _RashiOmMediumRectangleAdState();
}

class _RashiOmMediumRectangleAdState extends State<RashiOmMediumRectangleAd> {
  BannerAd? _bannerAd;
  bool _loaded = false;
  int _loadAttempt = 0;
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    if (kIsWeb ||
        !(defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      return;
    }
    unawaited(_loadBanner());
  }

  Future<void> _loadBanner() async {
    if (!mounted || _loaded) return;
    await MobileAdsInit.ensureInitialized();
    if (!mounted || _loaded) return;

    _loadAttempt++;
    _bannerAd?.dispose();

    final banner = BannerAd(
      adUnitId: widget.adUnitId,
      size: AdSize.mediumRectangle,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'loaded',
              adFormat: 'medium_rectangle',
              adUnitId: widget.adUnitId,
              placement: widget.placement,
            ),
          );
          setState(() {
            _bannerAd = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          _debugLogBannerFailure(error);
          setState(() {
            _loaded = false;
            _bannerAd = null;
          });
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'failed',
              adFormat: 'medium_rectangle',
              adUnitId: widget.adUnitId,
              placement: widget.placement,
              errorCode: '${error.domain}:${error.code}',
            ),
          );
          if (_loadAttempt < 4) {
            _retryTimer?.cancel();
            _retryTimer = Timer(
              Duration(seconds: 8 * _loadAttempt),
              () => unawaited(_loadBanner()),
            );
          }
        },
        onAdImpression: (ad) {
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'impression',
              adFormat: 'medium_rectangle',
              adUnitId: widget.adUnitId,
              placement: widget.placement,
            ),
          );
        },
      ),
    );

    _bannerAd = banner;
    unawaited(
      AnalyticsService.instance.logAdEvent(
        event: 'request',
        adFormat: 'medium_rectangle',
        adUnitId: widget.adUnitId,
        placement: widget.placement,
      ),
    );
    banner.load();
  }

  void _debugLogBannerFailure(LoadAdError error) {
    if (!kDebugMode) return;
    debugPrint(
      'RashiOmMediumRectangleAd failed '
      'unit=${widget.adUnitId} '
      'attempt=$_loadAttempt '
      'code=${error.code} '
      'domain=${error.domain} '
      'message=${error.message}',
    );
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const height = 250.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth >= 300
            ? 300.0
            : constraints.maxWidth.clamp(280.0, 300.0);

        if (_loaded && _bannerAd != null) {
          return Center(
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: AdWidget(ad: _bannerAd!),
            ),
          );
        }

        return Center(
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.22),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: _loadAttempt > 0 && !_loaded
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
          ),
        );
      },
    );
  }
}

class RashiOmAdaptiveBannerAd extends StatefulWidget {
  final String adUnitId;
  final String placement;
  final Color backgroundColor;
  final bool useStandardBanner;

  const RashiOmAdaptiveBannerAd({
    super.key,
    this.adUnitId = mantraAdaptiveBannerAdUnitId,
    this.placement = 'mantra_player',
    this.backgroundColor = const Color(0xFFF3F3F3),
    this.useStandardBanner = false,
  });

  static const mantraAdaptiveBannerAdUnitId =
      'ca-app-pub-8613163122451305/4990865544';

  @override
  State<RashiOmAdaptiveBannerAd> createState() =>
      _RashiOmAdaptiveBannerAdState();
}

class _RashiOmAdaptiveBannerAdState extends State<RashiOmAdaptiveBannerAd> {
  BannerAd? _bannerAd;
  AdSize? _adSize;
  bool _loaded = false;
  int _loadAttempt = 0;
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    if (kIsWeb ||
        !(defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_loadBanner());
    });
  }

  Future<void> _loadBanner() async {
    if (!mounted) return;
    await MobileAdsInit.ensureInitialized();
    if (!mounted) return;

    final size = widget.useStandardBanner
        ? AdSize.banner
        : await AdSize.getAnchoredAdaptiveBannerAdSize(
                Orientation.portrait,
                MediaQuery.sizeOf(context).width.truncate(),
              ) ??
              AdSize.banner;
    if (!mounted) return;

    _loadAttempt++;
    _bannerAd?.dispose();
    setState(() {
      _loaded = false;
      _adSize = size;
    });

    final banner = BannerAd(
      adUnitId: widget.adUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'loaded',
              adFormat: 'adaptive_banner',
              adUnitId: widget.adUnitId,
              placement: widget.placement,
            ),
          );
          setState(() {
            _bannerAd = ad as BannerAd;
            _adSize = size;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _loaded = false;
            _bannerAd = null;
            _adSize = size;
          });
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'failed',
              adFormat: 'adaptive_banner',
              adUnitId: widget.adUnitId,
              placement: widget.placement,
              errorCode: '${error.domain}:${error.code}',
            ),
          );
          if (_loadAttempt < 4) {
            _retryTimer?.cancel();
            _retryTimer = Timer(
              Duration(seconds: 8 * _loadAttempt),
              () => unawaited(_loadBanner()),
            );
          }
        },
        onAdImpression: (ad) {
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'impression',
              adFormat: 'adaptive_banner',
              adUnitId: widget.adUnitId,
              placement: widget.placement,
            ),
          );
        },
      ),
    );

    _bannerAd = banner;
    unawaited(
      AnalyticsService.instance.logAdEvent(
        event: 'request',
        adFormat: 'adaptive_banner',
        adUnitId: widget.adUnitId,
        placement: widget.placement,
      ),
    );
    banner.load();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adHeight = (_adSize?.height ?? AdSize.banner.height).toDouble();
    final adWidth = (_adSize?.width ?? AdSize.banner.width).toDouble();

    return ColoredBox(
      color: widget.backgroundColor,
      child: SizedBox(
        width: double.infinity,
        height: adHeight + 4,
        child: Center(
          child: _loaded && _bannerAd != null
              ? SizedBox(
                  width: adWidth,
                  height: adHeight,
                  child: AdWidget(ad: _bannerAd!),
                )
              : _loadAttempt > 0 && !_loaded
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary.withValues(alpha: 0.45),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
