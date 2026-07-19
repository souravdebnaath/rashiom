import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'analytics_service.dart';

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
      return;
    }

    final nextLoadAfter = _nextInterstitialLoadAfter[adUnitId];
    if (nextLoadAfter != null && DateTime.now().isBefore(nextLoadAfter)) {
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

  Future<void> _showInterstitial({
    required String adUnitId,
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

    final placement = _placementFor(adUnitId);
    final cachedAd = _interstitialCache.remove(adUnitId);
    if (cachedAd == null) {
      unawaited(
        preloadInterstitial(adUnitId: adUnitId, placement: placement),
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
            placement: placement,
          ),
        );
      },
      onAdImpression: (ad) {
        unawaited(
          AnalyticsService.instance.logAdEvent(
            event: 'impression',
            adFormat: 'interstitial',
            adUnitId: adUnitId,
            placement: placement,
          ),
        );
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        unawaited(
          preloadInterstitial(adUnitId: adUnitId, placement: placement),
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
            placement: placement,
            errorCode: '${error.domain}:${error.code}',
          ),
        );
        unawaited(
          preloadInterstitial(adUnitId: adUnitId, placement: placement),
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
