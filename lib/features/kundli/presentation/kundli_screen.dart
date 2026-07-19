import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rashiom_design.dart';
import '../../profile/providers/profile_providers.dart';

class KundliScreen extends ConsumerWidget {
  const KundliScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final language = profile.language;
    final dob = profile.dateOfBirth;
    final time = profile.timeOfBirth;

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
                    title: AppLocalizations.tr('My Kundli', language),
                    subtitle: AppLocalizations.tr(
                      'Your birth chart and planet position',
                      language,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: const _ChartBox()),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: CreamCard(
                          padding: const EdgeInsets.all(13),
                          child: Column(
                            children: [
                              ClipOval(
                                child: Image.asset(
                                  profile.zodiacSign.iconAsset,
                                  width: 86,
                                  height: 86,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                AppLocalizations.zodiac(
                                  profile.zodiacSign.name,
                                  language,
                                ),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.heading3(
                                  color: rashiOmInk,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _InfoLine(
                                icon: Icons.calendar_month_rounded,
                                title: AppLocalizations.tr(
                                  'Birth date',
                                  language,
                                ),
                                value: '${dob.day}/${dob.month}/${dob.year}',
                              ),
                              _InfoLine(
                                icon: Icons.schedule_rounded,
                                title: AppLocalizations.tr(
                                  'Birth time',
                                  language,
                                ),
                                value: profile.birthTimeUnknown || time == null
                                    ? AppLocalizations.tr('Unknown', language)
                                    : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                              ),
                              _InfoLine(
                                icon: Icons.location_on_rounded,
                                title: AppLocalizations.tr(
                                  'Birth place',
                                  language,
                                ),
                                value: profile.placeOfBirth ?? 'Kolkata',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SummaryGrid(language: language),
                  const SizedBox(height: 18),
                  OrnateTitle(
                    title: AppLocalizations.tr('Planet Position', language),
                  ),
                  const SizedBox(height: 12),
                  _PlanetRow(language: language),
                  const SizedBox(height: 16),
                  DarkAstroPanel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.donut_large_rounded,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppLocalizations.tr(
                              'View detailed kundli',
                              language,
                            ),
                            style: AppTextStyles.body(
                              color: Colors.white,
                            ).copyWith(fontWeight: FontWeight.w900),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                        ),
                      ],
                    ),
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

class _ChartBox extends ConsumerWidget {
  const _ChartBox();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return CreamCard(
      padding: const EdgeInsets.all(8),
      child: FutureBuilder<String>(
        future: FreeAstrologyApiService.instance.fetchNatalChartSvg(profile),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 244,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.gold),
              ),
            );
          }
          if (snapshot.hasData && snapshot.data!.trim().isNotEmpty) {
            return SizedBox(
              height: 244,
              child: SvgPicture.string(snapshot.data!, fit: BoxFit.contain),
            );
          }
          return SizedBox(
            height: 244,
            child: CustomPaint(
              painter: _NorthIndianChartPainter(),
              child: const Center(
                child: Text(
                  'लग्न',
                  style: TextStyle(
                    color: rashiOmGold,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  final String language;

  const _SummaryGrid({required this.language});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.auto_awesome_rounded, 'Ascendant', 'Mesha'),
      (Icons.wb_sunny_rounded, 'Sun sign', 'Vrishabha'),
      (Icons.dark_mode_rounded, 'Moon sign', 'Makara'),
      (Icons.spa_rounded, 'Nakshatra', 'Krittika'),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(
            child: CreamCard(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
              child: Column(
                children: [
                  Icon(items[i].$1, color: rashiOmGold, size: 30),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.tr(items[i].$2, language),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: rashiOmInk,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.tr(items[i].$3, language),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          if (i != items.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _PlanetRow extends StatelessWidget {
  final String language;

  const _PlanetRow({required this.language});

  @override
  Widget build(BuildContext context) {
    final planets = [
      ('Sun', Icons.wb_sunny_rounded, AppColors.saffron),
      ('Moon', Icons.dark_mode_rounded, AppColors.primary),
      ('Mars', Icons.male_rounded, AppColors.rose),
      ('Mercury', Icons.female_rounded, AppColors.mint),
      ('Jupiter', Icons.auto_awesome_rounded, AppColors.gold),
      ('Venus', Icons.favorite_rounded, Colors.pink),
    ];
    return CreamCard(
      child: Row(
        children: [
          for (var i = 0; i < planets.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  Icon(planets[i].$2, color: planets[i].$3, size: 30),
                  const SizedBox(height: 7),
                  Text(
                    AppLocalizations.tr(planets[i].$1, language),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: rashiOmInk,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text('06° 12\'', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            if (i != planets.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoLine({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, color: rashiOmInk, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$title\n$value',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: rashiOmInk,
                height: 1.25,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NorthIndianChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = rashiOmGold
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(14)),
      paint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 2),
      Offset(2, size.height / 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width / 2, 2),
      Offset(size.width - 2, size.height / 2),
      paint,
    );
    canvas.drawLine(
      Offset(2, size.height / 2),
      Offset(size.width / 2, size.height - 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - 2, size.height / 2),
      Offset(size.width / 2, size.height - 2),
      paint,
    );
    canvas.drawLine(
      Offset(2, 2),
      Offset(size.width - 2, size.height - 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - 2, 2),
      Offset(2, size.height - 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
