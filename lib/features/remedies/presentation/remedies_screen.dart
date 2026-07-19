import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rashiom_design.dart';
import '../../profile/providers/profile_providers.dart';

class RemediesScreen extends ConsumerWidget {
  const RemediesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    return CreamScaffold(
      child: Column(
        children: [
          RashiOmTopBar(onMenu: () {}, onBell: () => context.go('/profile')),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                children: [
                  OrnateTitle(
                    title: AppLocalizations.tr('Today Remedies', language),
                    subtitle: AppLocalizations.tr(
                      'Small remedies, big changes',
                      language,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DarkAstroPanel(
                    padding: EdgeInsets.zero,
                    child: SizedBox(
                      height: 210,
                      child: Stack(
                        children: [
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Icon(
                              Icons.temple_hindu_rounded,
                              size: 150,
                              color: AppColors.gold.withValues(alpha: 0.18),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.tr(
                                    'Read Hanuman Chalisa',
                                    language,
                                  ),
                                  style: AppTextStyles.heading2(
                                    color: AppColors.gold,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  AppLocalizations.tr(
                                    'Daily prayer helps remove fear, obstacles and negative energy.',
                                    language,
                                  ),
                                  style: AppTextStyles.bodySmall(
                                    color: Colors.white,
                                  ).copyWith(height: 1.4),
                                ),
                                const Spacer(),
                                ElevatedButton(
                                  onPressed: () {},
                                  child: Text(
                                    AppLocalizations.tr(
                                      'Know method',
                                      language,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  OrnateTitle(
                    title: AppLocalizations.tr('Daily Remedies', language),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.94,
                    children: [
                      _RemedyCard(
                        icon: Icons.savings_rounded,
                        color: AppColors.mint,
                        title: AppLocalizations.tr('Money Gain', language),
                        body: AppLocalizations.tr(
                          'Offer water to Peepal and walk around it seven times.',
                          language,
                        ),
                      ),
                      _RemedyCard(
                        icon: Icons.favorite_rounded,
                        color: AppColors.rose,
                        title: AppLocalizations.tr('Love Bond', language),
                        body: AppLocalizations.tr(
                          'Offer Mishri to Lord Krishna in the morning.',
                          language,
                        ),
                      ),
                      _RemedyCard(
                        icon: Icons.work_rounded,
                        color: AppColors.primary,
                        title: AppLocalizations.tr('Career Success', language),
                        body: AppLocalizations.tr(
                          'Wear green on Wednesday and pray to Ganesh ji.',
                          language,
                        ),
                      ),
                      _RemedyCard(
                        icon: Icons.health_and_safety_rounded,
                        color: AppColors.mint,
                        title: AppLocalizations.tr('Health', language),
                        body: AppLocalizations.tr(
                          'Drink water before sunrise and offer arghya to the Sun.',
                          language,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  OrnateTitle(
                    title: AppLocalizations.tr('Gem Suggestions', language),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Expanded(
                        child: _GemCard(
                          title: 'Pushparaj',
                          color: Color(0xFFD99B16),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _GemCard(
                          title: 'Panna',
                          color: Color(0xFF17A35F),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _GemCard(
                          title: 'Manikya',
                          color: Color(0xFFD6284F),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemedyCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _RemedyCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return CreamCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        children: [
          Icon(icon, color: color, size: 46),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              body,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GemCard extends StatelessWidget {
  final String title;
  final Color color;

  const _GemCard({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return CreamCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(Icons.diamond_rounded, color: color, size: 46),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Learn more',
            style: TextStyle(color: rashiOmGold, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
