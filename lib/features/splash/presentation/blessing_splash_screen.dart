import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/ad_service.dart';
import '../../../core/services/mobile_ads_init.dart';
import '../../../core/debug/ad_debug_log.dart';
import '../../../core/theme/app_colors.dart';

/// App splash: [assets/splsh.png] with animated blessing loader.
class BlessingSplashScreen extends StatefulWidget {
  const BlessingSplashScreen({super.key});

  @override
  State<BlessingSplashScreen> createState() => _BlessingSplashScreenState();
}

class _BlessingSplashScreenState extends State<BlessingSplashScreen>
    with TickerProviderStateMixin {
  static const _assetPath = 'assets/splsh.png';
  static const _minVisible = Duration(milliseconds: 2200);

  late final AnimationController _pulseController;
  late final AnimationController _barController;
  late final Animation<double> _pulse;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _pulse = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
    unawaited(_bootstrap());
  }

  bool _firstFrameReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_firstFrameReady) return;
    _firstFrameReady = true;
    unawaited(_prepareFirstFrame());
  }

  Future<void> _prepareFirstFrame() async {
    final binding = WidgetsFlutterBinding.ensureInitialized();
    try {
      await precacheImage(const AssetImage(_assetPath), context).timeout(
        const Duration(seconds: 2),
      );
    } catch (_) {}
    binding.allowFirstFrame();
  }

  Future<void> _bootstrap() async {
    final started = DateTime.now();
    try {
      await MobileAdsInit.ensureInitialized();
      final initMs = DateTime.now().difference(started).inMilliseconds;
      AdService.instance.warmUp();
      // #region agent log
      AdDebugLog.log(
        hypothesisId: 'H1',
        location: 'blessing_splash_screen.dart:_bootstrap',
        message: 'splash_ads_warmup_started',
        data: {'mobileAdsInitMs': initMs},
      );
      // #endregion
    } catch (e) {
      // #region agent log
      AdDebugLog.log(
        hypothesisId: 'H1',
        location: 'blessing_splash_screen.dart:_bootstrap',
        message: 'splash_ads_init_error',
        data: {'error': e.toString()},
      );
      // #endregion
    }

    final elapsed = DateTime.now().difference(started);
    final remaining = _minVisible - elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
    if (!mounted || _navigated) return;

    await AdService.instance.waitForSplashInterstitial();

    if (!mounted || _navigated) return;
    _navigated = true;

    final hadCachedAd = AdService.instance.hasSplashInterstitialCached;
    // #region agent log
    AdDebugLog.log(
      hypothesisId: 'H3',
      location: 'blessing_splash_screen.dart:_bootstrap',
      message: 'splash_show_interstitial',
      data: {
        'totalSplashMs': DateTime.now().difference(started).inMilliseconds,
        'hadCachedAd': hadCachedAd,
      },
    );
    // #endregion

    await AdService.instance.showSplashInterstitial(
      onComplete: () async {
        if (!mounted) return;
        // #region agent log
        AdDebugLog.log(
          hypothesisId: 'H3',
          location: 'blessing_splash_screen.dart:_bootstrap',
          message: 'splash_navigate_home',
          data: {
            'totalSplashMs':
                DateTime.now().difference(started).inMilliseconds,
            'showedInterstitial': hadCachedAd,
          },
        );
        // #endregion
        context.go('/');
      },
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF170326),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              _assetPath,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
            ),
            Align(
              alignment: Alignment(0, 0.78),
              child: AnimatedBuilder(
                animation: Listenable.merge([_pulse, _barController]),
                builder: (context, _) {
                  return Opacity(
                    opacity: 0.72 + (_pulse.value * 0.28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '🙏',
                          style: TextStyle(
                            fontSize: 28 + (_pulse.value * 4),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Loading blessings...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _BlessingProgressBar(progress: _barController.value),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlessingProgressBar extends StatelessWidget {
  const _BlessingProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    const width = 168.0;
    const height = 4.0;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final travel = constraints.maxWidth * 0.42;
          final left = (constraints.maxWidth + travel) * progress - travel;
          return Stack(
            children: [
              Positioned(
                left: left,
                top: 0,
                bottom: 0,
                width: travel,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.gold.withValues(alpha: 0.15),
                        AppColors.gold,
                        AppColors.goldLight,
                        AppColors.gold.withValues(alpha: 0.15),
                      ],
                      stops: const [0, 0.35, 0.65, 1],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.45),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
