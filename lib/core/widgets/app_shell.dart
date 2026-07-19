import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../localization/app_localizations.dart';
import '../services/ad_service.dart';
import '../theme/app_colors.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/providers/profile_providers.dart';

class AppShell extends ConsumerStatefulWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _splashDone = false;

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/horoscope')) return 1;
    if (location.startsWith('/panchang') || location.startsWith('/calendar')) {
      return 2;
    }
    if (location.startsWith('/kundli')) return 3;
    if (location.startsWith('/remedies')) return 4;
    if (location.startsWith('/profile')) return 5;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final language = profile.language;
    if (!profile.isOnboardingComplete) {
      return const OnboardingScreen();
    }
    if (!_splashDone) {
      return _StartupSplash(
        onFinished: () {
          if (mounted) setState(() => _splashDone = true);
        },
      );
    }

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.96),
          border: Border(
            top: BorderSide(color: AppColors.gold.withValues(alpha: 0.28)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.38),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
            child: BottomNavigationBar(
              currentIndex: _currentIndex(context),
              selectedFontSize: 8,
              unselectedFontSize: 8,
              iconSize: 20,
              onTap: (index) {
                switch (index) {
                  case 0:
                    context.go('/');
                  case 1:
                    context.go('/horoscope');
                  case 2:
                    context.go('/panchang');
                  case 3:
                    context.go('/kundli');
                  case 4:
                    context.go('/remedies');
                  case 5:
                    context.go('/profile');
                }
              },
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_rounded),
                  activeIcon: const Icon(Icons.home_rounded, size: 25),
                  label: AppLocalizations.tr('Home', language),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.auto_awesome_rounded),
                  activeIcon: const Icon(Icons.auto_awesome_rounded, size: 25),
                  label: AppLocalizations.tr('Horoscope', language),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.calendar_month_rounded),
                  activeIcon: const Icon(
                    Icons.calendar_month_rounded,
                    size: 25,
                  ),
                  label: AppLocalizations.tr('Panchang', language),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.donut_large_rounded),
                  activeIcon: const Icon(Icons.donut_large_rounded, size: 25),
                  label: AppLocalizations.tr('Kundli', language),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.self_improvement_rounded),
                  activeIcon: const Icon(
                    Icons.self_improvement_rounded,
                    size: 25,
                  ),
                  label: AppLocalizations.tr('Remedies', language),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_rounded),
                  activeIcon: const Icon(Icons.person_rounded, size: 25),
                  label: AppLocalizations.tr('Profile', language),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StartupSplash extends StatefulWidget {
  final VoidCallback onFinished;

  const _StartupSplash({required this.onFinished});

  @override
  State<_StartupSplash> createState() => _StartupSplashState();
}

class _StartupSplashState extends State<_StartupSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ringController;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showAd());
  }

  Future<void> _showAd() async {
    if (_started) return;
    _started = true;
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    await AdService.instance.showSplashInterstitial(
      onComplete: () async => widget.onFinished(),
    );
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/splsh.png', fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.10),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.26),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final ringSize = (constraints.maxWidth * 0.82).clamp(
                  286.0,
                  304.0,
                );
                final ringTop = (constraints.maxHeight * 0.095).clamp(
                  68.0,
                  82.0,
                );
                return Stack(
                  children: [
                    Positioned(
                      top: ringTop,
                      left: ((constraints.maxWidth - ringSize) / 2) - 10,
                      child: RotationTransition(
                        turns: _ringController,
                        child: Image.asset(
                          'assets/ring_centered.png',
                          width: ringSize,
                          height: ringSize,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SafeArea(
            child: Column(
              children: [Spacer(), _SplashLoader(), SizedBox(height: 34)],
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashLoader extends StatelessWidget {
  const _SplashLoader();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 148,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              minHeight: 4,
              backgroundColor: Color(0x44F7E7B5),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Loading blessings...',
          style: TextStyle(
            color: AppColors.champagne.withValues(alpha: 0.92),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
