import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/panjika_scaffold.dart';
import '../../../core/widgets/rashiom_design.dart';
import '../../profile/providers/profile_providers.dart';

class RemediesScreen extends ConsumerWidget {
  const RemediesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    return PanjikaPageScaffold(
      title: AppLocalizations.tr('Remedies', language),
      showBack: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                  _HanumanHero(language: language),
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
                    childAspectRatio: 0.92,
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
                  const SizedBox(height: 18),
                  _PremiumRemediesPanel(language: language),
                ],
              ),
            ),
    );
  }
}

class _HanumanHero extends StatelessWidget {
  final String language;

  const _HanumanHero({required this.language});

  @override
  Widget build(BuildContext context) {
    return DarkAstroPanel(
      padding: EdgeInsets.zero,
      radius: 24,
      child: SizedBox(
        height: 224,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _TempleGlowPainter()),
              ),
              Positioned(
                right: -8,
                bottom: -12,
                child: Container(
                  width: 154,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.saffron.withValues(alpha: .42),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.temple_hindu_rounded,
                    size: 132,
                    color: AppColors.goldLight,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 132, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: .42),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.tr('TODAY’S REMEDY', language),
                        style: AppTextStyles.caption(color: AppColors.champagne)
                            .copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: .8,
                            ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.tr('Read Hanuman Chalisa', language),
                      style: AppTextStyles.heading2(
                        color: AppColors.goldLight,
                      ).copyWith(height: 1.05),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.tr(
                          'Daily prayer helps remove fear, obstacles and negative energy.',
                          language,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall(
                          color: AppColors.cream,
                        ).copyWith(height: 1.35),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.purpleDeep,
                        backgroundColor: AppColors.goldLight,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(
                        AppLocalizations.tr('Know method', language),
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TempleGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold.withValues(alpha: .12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var radius = 28.0; radius < size.width; radius += 30) {
      canvas.drawCircle(Offset(size.width, 0), radius, paint);
    }
    final star = Paint()..color = AppColors.goldLight.withValues(alpha: .55);
    for (final point in const [
      Offset(.10, .20),
      Offset(.42, .10),
      Offset(.70, .28),
      Offset(.32, .76),
    ]) {
      canvas.drawCircle(
        Offset(size.width * point.dx, size.height * point.dy),
        1.5,
        star,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PremiumRemediesPanel extends StatelessWidget {
  final String language;

  const _PremiumRemediesPanel({required this.language});

  @override
  Widget build(BuildContext context) {
    return DarkAstroPanel(
      radius: 22,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: .16),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold.withValues(alpha: .5)),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.goldLight,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.tr('Personal Remedies', language),
                  style: AppTextStyles.heading3(color: AppColors.cream),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.tr(
                    'Unlock remedies selected from your Kundli.',
                    language,
                  ),
                  style: AppTextStyles.caption(color: AppColors.champagne),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => context.go('/premium'),
            style: IconButton.styleFrom(backgroundColor: AppColors.goldLight),
            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.purpleDeep,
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
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 29),
          ),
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
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Colors.white, color.withValues(alpha: .25)],
              ),
              border: Border.all(color: color.withValues(alpha: .35)),
            ),
            child: Icon(Icons.diamond_rounded, color: color, size: 31),
          ),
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
