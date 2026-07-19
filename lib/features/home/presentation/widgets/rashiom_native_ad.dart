import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../../core/services/analytics_service.dart';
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

  static const topAdUnitId = 'ca-app-pub-8613163122451305/4601927271';
  static const squareAdUnitId = 'ca-app-pub-8613163122451305/1401048869';

  @override
  State<RashiOmNativeAd> createState() => _RashiOmNativeAdState();
}

class _RashiOmNativeAdState extends State<RashiOmNativeAd> {
  static final Map<String, DateTime> _nextLoadAfterByUnit = {};
  static final Set<String> _loadingUnits = {};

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
    if (_loadScheduled) return;
    final adUnitId = widget.adUnitId;
    if (_loadingUnits.contains(adUnitId)) {
      _scheduleLoad(const Duration(seconds: 3));
      return;
    }

    final now = DateTime.now();
    final nextLoadAfter = _nextLoadAfterByUnit[adUnitId];
    if (nextLoadAfter != null && now.isBefore(nextLoadAfter)) {
      _scheduleLoad(nextLoadAfter.difference(now));
      return;
    }

    _loadAttempt++;
    _loadingUnits.add(adUnitId);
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
          if (!mounted) {
            _loadingUnits.remove(adUnitId);
            ad.dispose();
            return;
          }
          _loadingUnits.remove(adUnitId);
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
          _loadingUnits.remove(adUnitId);
          ad.dispose();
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

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceLight.withValues(alpha: 0.92),
            AppColors.purpleMid.withValues(alpha: 0.76),
            AppColors.purpleDeep.withValues(alpha: 0.84),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.34)),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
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
    final compact = height <= 140;
    final vertical =
        layout == 'square' || layout == 'feed' || layout == 'feedCompact';
    final padding = compact ? 10.0 : 14.0;
    return Container(
      height: height,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceLight.withValues(alpha: 0.78),
            AppColors.purpleMid.withValues(alpha: 0.62),
            AppColors.purpleDeep.withValues(alpha: 0.82),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.22)),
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
        _SkeletonBlock(width: 112, height: 34, radius: 999),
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
                radius: 999,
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

  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.champagne.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.08)),
      ),
    );
  }
}
