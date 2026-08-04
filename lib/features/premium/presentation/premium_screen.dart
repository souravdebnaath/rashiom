import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rashiom_design.dart';
import '../../profile/providers/profile_providers.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CreamScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        child: Column(
          children: [
            RashiOmTopBar(onBack: () => Navigator.maybePop(context)),
            const SizedBox(height: 8),
            const OrnateTitle(
              title: 'RashiOm Premium',
              subtitle: 'Unlock all Premium Features',
              icon: Icons.workspace_premium_rounded,
            ),
            const SizedBox(height: 20),
            const _PremiumHero(),
            const SizedBox(height: 16),
            _FeatureBox(),
            const SizedBox(height: 16),
            _PriceBox(),
            const SizedBox(height: 18),
            GoldActionButton(
              label: 'Upgrade Now',
              icon: Icons.workspace_premium_rounded,
              onPressed: () => _handlePurchase(ref, context),
            ),
          ],
        ),
      ),
    );
  }

  void _handlePurchase(WidgetRef ref, BuildContext context) {
    ref.read(profileProvider.notifier).setPremium(true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Welcome to Premium!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _PremiumHero extends StatelessWidget {
  const _PremiumHero();

  @override
  Widget build(BuildContext context) {
    return DarkAstroPanel(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            bottom: -22,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 116,
              color: AppColors.gold.withValues(alpha: 0.12),
            ),
          ),
          const Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.goldLight,
                size: 58,
              ),
              SizedBox(width: 18),
              Expanded(
                child: Text(
                  'Your complete astrology experience',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final features = [
      'Ad-Free Experience',
      'AI Powered Daily Horoscope',
      'Detailed Kundli Report',
      'Advanced Matchmaking',
      'Weekly & Monthly Reports',
      'Festival & Muhurat Alerts',
      'Priority Customer Support',
    ];
    return CreamCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (final feature in features)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(color: rashiOmLine),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: rashiOmGold,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTextStyles.bodySmall(
                        color: rashiOmInk,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CreamCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            '₹399 / Year',
            style: AppTextStyles.heading2(
              color: rashiOmInk,
            ).copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            '(Limited Time Offer)',
            style: AppTextStyles.caption(
              color: rashiOmGold,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
