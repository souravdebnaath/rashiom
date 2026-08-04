import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'analytics_service.dart';
import '../debug/ad_debug_log.dart';

class AdService {
  AdService._();

  static final instance = AdService._();

  static const interstitialAdUnitId = findRashiInterstitialAdUnitId;
  static const splashInterstitialAdUnitId =
      'ca-app-pub-8613163122451305/9860771626';
  static const findRashiInterstitialAdUnitId =
      'ca-app-pub-8613163122451305/4492216256';

  final Map<String, InterstitialAd> _interstitialCache = {};
  final Map<String, DateTime> _nextInterstitialLoadAfter = {};
  final Set<String> _loadingInterstitials = {};
  final Map<String, int> _transitionCounts = {};
  DateTime? _lastInterstitialShownAt;

  void warmUp() {
    if (!_supportsAds) return;
    unawaited(
      preloadInterstitial(
        adUnitId: splashInterstitialAdUnitId,
        placement: 'splash',
      ),
    );
    unawaited(
      preloadInterstitial(
        adUnitId: findRashiInterstitialAdUnitId,
        placement: 'find_rashi',
      ),
    );
  }

  Future<void> preloadInterstitial({
    required String adUnitId,
    required String placement,
  }) async {
    if (!_supportsAds ||
        _interstitialCache.containsKey(adUnitId) ||
        _loadingInterstitials.contains(adUnitId)) {
      // #region agent log
      AdDebugLog.log(
        hypothesisId: 'H3',
        location: 'ad_service.dart:preloadInterstitial',
        message: 'preload_skipped',
        data: {
          'adUnitId': adUnitId,
          'placement': placement,
          'cached': _interstitialCache.containsKey(adUnitId),
          'loading': _loadingInterstitials.contains(adUnitId),
        },
      );
      // #endregion
      return;
    }

    final nextLoadAfter = _nextInterstitialLoadAfter[adUnitId];
    if (nextLoadAfter != null && DateTime.now().isBefore(nextLoadAfter)) {
      // #region agent log
      AdDebugLog.log(
        hypothesisId: 'H4',
        location: 'ad_service.dart:preloadInterstitial',
        message: 'preload_backoff_active',
        data: {
          'adUnitId': adUnitId,
          'placement': placement,
          'retryAfterMs':
              nextLoadAfter.difference(DateTime.now()).inMilliseconds,
        },
      );
      // #endregion
      return;
    }

    _loadingInterstitials.add(adUnitId);
    unawaited(
      AnalyticsService.instance.logAdEvent(
        event: 'request',
        adFormat: 'interstitial',
        adUnitId: adUnitId,
        placement: placement,
      ),
    );
    await InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitials.remove(adUnitId);
          _nextInterstitialLoadAfter.remove(adUnitId);
          _interstitialCache[adUnitId]?.dispose();
          _interstitialCache[adUnitId] = ad;
          // #region agent log
          AdDebugLog.log(
            hypothesisId: 'H3',
            location: 'ad_service.dart:onAdLoaded',
            message: 'interstitial_loaded',
            data: {'adUnitId': adUnitId, 'placement': placement},
          );
          // #endregion
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'loaded',
              adFormat: 'interstitial',
              adUnitId: adUnitId,
              placement: placement,
            ),
          );
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitials.remove(adUnitId);
          _nextInterstitialLoadAfter[adUnitId] = DateTime.now().add(
            _retryDelay(error.code),
          );
          // #region agent log
          AdDebugLog.log(
            hypothesisId: 'H4',
            location: 'ad_service.dart:onAdFailedToLoad',
            message: 'interstitial_load_failed',
            data: {
              'adUnitId': adUnitId,
              'placement': placement,
              'code': error.code,
              'domain': error.domain,
              'message': error.message,
              'retryDelaySec': _retryDelay(error.code).inSeconds,
            },
          );
          // #endregion
          unawaited(
            AnalyticsService.instance.logAdEvent(
              event: 'failed',
              adFormat: 'interstitial',
              adUnitId: adUnitId,
              placement: placement,
              errorCode: '${error.domain}:${error.code}',
            ),
          );
        },
      ),
    );
  }

  Future<void> showSplashInterstitial({
    required Future<void> Function() onComplete,
  }) {
    return _showInterstitial(
      adUnitId: splashInterstitialAdUnitId,
      onComplete: onComplete,
    );
  }

  bool get hasSplashInterstitialCached =>
      _interstitialCache.containsKey(splashInterstitialAdUnitId);

  Future<void> waitForSplashInterstitial({
    Duration timeout = const Duration(seconds: 7),
  }) async {
    if (!_supportsAds) return;

    final waitStarted = DateTime.now();
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (_interstitialCache.containsKey(splashInterstitialAdUnitId)) {
        // #region agent log
        AdDebugLog.log(
          hypothesisId: 'H3',
          location: 'ad_service.dart:waitForSplashInterstitial',
          message: 'splash_interstitial_ready',
          data: {
            'waitMs': DateTime.now().difference(waitStarted).inMilliseconds,
          },
        );
        // #endregion
        return;
      }
      await preloadInterstitial(
        adUnitId: splashInterstitialAdUnitId,
        placement: 'splash',
      );
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    // #region agent log
    AdDebugLog.log(
      hypothesisId: 'H3',
      location: 'ad_service.dart:waitForSplashInterstitial',
      message: 'splash_interstitial_wait_timeout',
      data: {
        'waitMs': DateTime.now().difference(waitStarted).inMilliseconds,
        'loading': _loadingInterstitials.contains(splashInterstitialAdUnitId),
      },
    );
    // #endregion
  }

  Future<void> showOnboardingInterstitial({
    required Future<void> Function() onComplete,
  }) {
    return _showInterstitial(
      adUnitId: interstitialAdUnitId,
      onComplete: onComplete,
    );
  }

  Future<void> showFindRashiInterstitial({
    required Future<void> Function() onComplete,
  }) {
    return _showInterstitial(
      adUnitId: findRashiInterstitialAdUnitId,
      onComplete: onComplete,
    );
  }

  Future<void> showNaturalBreakInterstitial({
    required String placement,
    required Future<void> Function() onComplete,
    int everyActions = 4,
    Duration minInterval = const Duration(minutes: 2),
  }) async {
    if (!_supportsAds) {
      await onComplete();
      return;
    }

    final count = (_transitionCounts[placement] ?? 0) + 1;
    _transitionCounts[placement] = count;
    final lastShown = _lastInterstitialShownAt;
    final blockedByInterval =
        lastShown != null && DateTime.now().difference(lastShown) < minInterval;
    if (count % everyActions != 0 || blockedByInterval) {
      unawaited(
        preloadInterstitial(
          adUnitId: findRashiInterstitialAdUnitId,
          placement: placement,
        ),
      );
      await onComplete();
      return;
    }

    await _showInterstitial(
      adUnitId: findRashiInterstitialAdUnitId,
      placement: placement,
      onComplete: onComplete,
    );
  }

  Future<void> _showInterstitial({
    required String adUnitId,
    String? placement,
    required Future<void> Function() onComplete,
  }) async {
    if (!_supportsAds) {
      await onComplete();
      return;
    }

    var completed = false;
    Future<void> finishOnce() async {
      if (completed) return;
      completed = true;
      await onComplete();
    }

    final effectivePlacement = placement ?? _placementFor(adUnitId);
    final cachedAd = _interstitialCache.remove(adUnitId);
    // #region agent log
    AdDebugLog.log(
      hypothesisId: 'H3',
      location: 'ad_service.dart:_showInterstitial',
      message: 'interstitial_show_attempt',
      data: {
        'adUnitId': adUnitId,
        'placement': effectivePlacement,
        'hadCachedAd': cachedAd != null,
      },
    );
    // #endregion
    if (cachedAd == null) {
      unawaited(
        preloadInterstitial(adUnitId: adUnitId, placement: effectivePlacement),
      );
      await finishOnce();
      return;
    }

    cachedAd.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        unawaited(
          AnalyticsService.instance.logAdEvent(
            event: 'show',
            adFormat: 'interstitial',
            adUnitId: adUnitId,
            placement: effectivePlacement,
          ),
        );
        _lastInterstitialShownAt = DateTime.now();
      },
      onAdImpression: (ad) {
        unawaited(
          AnalyticsService.instance.logAdEvent(
            event: 'impression',
            adFormat: 'interstitial',
            adUnitId: adUnitId,
            placement: effectivePlacement,
          ),
        );
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        unawaited(
          preloadInterstitial(
            adUnitId: adUnitId,
            placement: effectivePlacement,
          ),
        );
        unawaited(finishOnce());
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        unawaited(
          AnalyticsService.instance.logAdEvent(
            event: 'show_failed',
            adFormat: 'interstitial',
            adUnitId: adUnitId,
            placement: effectivePlacement,
            errorCode: '${error.domain}:${error.code}',
          ),
        );
        unawaited(
          preloadInterstitial(
            adUnitId: adUnitId,
            placement: effectivePlacement,
          ),
        );
        unawaited(finishOnce());
      },
    );
    unawaited(cachedAd.show());
  }

  bool get _supportsAds =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Duration _retryDelay(int errorCode) {
    if (errorCode == 3) return const Duration(minutes: 2);
    return const Duration(seconds: 30);
  }

  String _placementFor(String adUnitId) {
    if (adUnitId == splashInterstitialAdUnitId) return 'splash';
    if (adUnitId == findRashiInterstitialAdUnitId) return 'find_rashi';
    return 'interstitial';
  }
}
