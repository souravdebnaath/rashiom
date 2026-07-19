import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_art.dart';
import '../../profile/providers/profile_providers.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.onBackground,
                    ),
                  ),
                ),
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.gold,
                  size: 34,
                ),
                const SizedBox(height: 10),
                Text('RashiOm Premium', style: AppTextStyles.heading2()),
                const SizedBox(height: 6),
                Text(
                  'Unlock all Premium Features',
                  style: AppTextStyles.bodySmall(color: AppColors.subtitle),
                ),
                const SizedBox(height: 22),
                _FeatureBox(),
                const SizedBox(height: 20),
                _PriceBox(),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => _handlePurchase(ref, context),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text('Upgrade Now'),
                ),
              ],
            ),
          ),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (final feature in features)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTextStyles.bodySmall(
                        color: AppColors.onBackground,
                      ),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text('₹399 / Year', style: AppTextStyles.heading3()),
          const SizedBox(height: 4),
          Text(
            '(Limited Time Offer)',
            style: AppTextStyles.caption(color: AppColors.subtitle),
          ),
        ],
      ),
    );
  }
}
