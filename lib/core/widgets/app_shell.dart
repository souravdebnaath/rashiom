import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../localization/app_localizations.dart';
import '../services/ad_service.dart';
import 'panjika_bottom_bar.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/providers/profile_providers.dart';

class AppShell extends ConsumerStatefulWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/shorts')) return 1;
    if (location.startsWith('/horoscope')) return 2;
    if (location.startsWith('/ai-jyotish')) {
      return 3;
    }
    if (location.startsWith('/panchang') || location.startsWith('/calendar')) {
      return 0;
    }
    if (location.startsWith('/matchmaking')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final language = profile.language;
    if (!profile.isOnboardingComplete) {
      return const OnboardingScreen();
    }

    final currentIndex = _currentIndex(context);
    final onShortsTab = currentIndex == 1;
    final location = GoRouterState.of(context).uri.toString();
    final hideBottomNav =
        location.startsWith('/horoscope') ||
        location.startsWith('/know-your-future') ||
        location.startsWith('/home-menu');

    return Scaffold(
      extendBody: onShortsTab,
      backgroundColor: onShortsTab ? Colors.black : null,
      body: widget.child,
      bottomNavigationBar: hideBottomNav
          ? null
          : PanjikaBottomBar(
              currentIndex: currentIndex,
              language: language,
              immersive: onShortsTab,
              tabs: [
                PanjikaNavTab(
                  label: AppLocalizations.tr('Home', language),
                  icon: Icons.home_rounded,
                ),
                PanjikaNavTab(
                  label: AppLocalizations.tr('Video', language),
                  icon: Icons.play_circle_rounded,
                ),
                PanjikaNavTab(
                  label: AppLocalizations.tr('Rashifal', language),
                  kind: PanjikaNavTabKind.rashifalTile,
                ),
                PanjikaNavTab(
                  label: AppLocalizations.tr('KaalDrishti', language),
                  kind: PanjikaNavTabKind.kaalDrishti,
                ),
                PanjikaNavTab(
                  label: AppLocalizations.tr('Love Match', language),
                  icon: Icons.favorite_rounded,
                ),
              ],
              onTap: (index) {
                final destination = switch (index) {
                  0 => '/',
                  1 => '/shorts',
                  2 => '/horoscope',
                  3 => '/ai-jyotish',
                  4 => '/matchmaking',
                  _ => '/',
                };
                if (location == destination) return;
                AdService.instance.showNaturalBreakInterstitial(
                  placement: 'bottom_nav_$index',
                  everyActions: 5,
                  onComplete: () async {
                    if (context.mounted) context.go(destination);
                  },
                );
              },
            ),
    );
  }
}
