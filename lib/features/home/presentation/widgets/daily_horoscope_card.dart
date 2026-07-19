import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_art.dart';
import '../../../horoscope/data/models/daily_horoscope.dart';
import '../../../horoscope/providers/horoscope_providers.dart';
import '../../../profile/providers/profile_providers.dart';
import 'rashiom_native_ad.dart';

class DailyHoroscopeCard extends ConsumerWidget {
  const DailyHoroscopeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horoscope = ref.watch(todaysHoroscopeProvider);
    final language = ref.watch(profileProvider).language;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          PurpleCosmicPanel(
            height: 184,
            padding: EdgeInsets.zero,
            onTap: () => context.go('/horoscope'),
            child: Stack(
              children: [
                Positioned(
                  right: 0,
                  bottom: -10,
                  child: Opacity(
                    opacity: 0.24,
                    child: SizedBox(
                      width: 220,
                      child: TempleSilhouette(height: 78),
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 22,
                  child: _LiveRashiMedallion(
                    assetPath: horoscope.sign.iconAsset,
                    size: 108,
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 28,
                  child: Opacity(
                    opacity: 0.10,
                    child: ZodiacWheelArt(
                      size: 96,
                      baseColor: Colors.transparent,
                      lineColor: AppColors.gold,
                      symbolColor: AppColors.gold,
                      filled: false,
                    ),
                  ),
                ),
                Positioned(
                  left: 156,
                  right: 18,
                  top: 28,
                  bottom: 22,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.tr('Your Moon Rashi', language),
                          style: AppTextStyles.caption(
                            color: AppColors.gold,
                          ).copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppLocalizations.zodiac(horoscope.sign.name, language),
                        style: AppTextStyles.heading1(
                          color: AppColors.onBackground,
                        ).copyWith(fontSize: 28, height: 1.0),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        horoscope.sign.name,
                        style: AppTextStyles.heading3(color: AppColors.gold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppLocalizations.tr('Birth chart based', language),
                        style: AppTextStyles.bodySmall(
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        height: 1,
                        width: 112,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.gold.withValues(alpha: 0),
                              AppColors.gold,
                              AppColors.gold.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.gold,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              AppLocalizations.tr(horoscope.mood, language),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption(
                                color: Colors.white.withValues(alpha: 0.86),
                              ).copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const RashiOmNativeAd(),
          const SizedBox(height: 14),
          _RashifalSlider(
            horoscope: horoscope,
            language: language,
            prediction: _shortRashifal(horoscope),
            doText: _shortDo(horoscope),
            avoidText: _shortAvoid(horoscope),
          ),
        ],
      ),
    );
  }

  String _shortRashifal(DailyHoroscope horoscope) {
    if (horoscope.sign.name == 'Leo') {
      return 'Move with confidence today. Finish one important task, speak warmly, and avoid ego in any discussion.';
    }
    final firstSentence = horoscope.prediction.split('.').first.trim();
    return '$firstSentence.';
  }

  String _shortDo(DailyHoroscope horoscope) {
    if (horoscope.sign.name == 'Leo') return 'Use confidence with humility.';
    return horoscope.advice.split('.').first.trim();
  }

  String _shortAvoid(DailyHoroscope horoscope) {
    if (horoscope.sign.name == 'Leo') return 'Do not react with ego.';
    return horoscope.dont.split('.').first.trim();
  }
}

class _RashifalSlider extends StatelessWidget {
  final DailyHoroscope horoscope;
  final String language;
  final String prediction;
  final String doText;
  final String avoidText;

  const _RashifalSlider({
    required this.horoscope,
    required this.language,
    required this.prediction,
    required this.doText,
    required this.avoidText,
  });

  @override
  Widget build(BuildContext context) {
    final cards = [
      (
        'Personal',
        _localizedCardText('Personal', language, horoscope, prediction),
        Icons.auto_awesome_rounded,
        AppColors.gold,
      ),
      (
        'Love',
        _localizedCardText('Love', language, horoscope, horoscope.advice),
        Icons.favorite_rounded,
        AppColors.rose,
      ),
      (
        'Career',
        _localizedCardText('Career', language, horoscope, doText),
        Icons.work_rounded,
        AppColors.royalBlue,
      ),
      (
        'Health',
        _localizedCardText(
          'Health',
          language,
          horoscope,
          'Protect your energy.',
        ),
        Icons.health_and_safety_rounded,
        AppColors.mint,
      ),
      (
        'Avoid',
        _localizedCardText('Avoid', language, horoscope, avoidText),
        Icons.block_rounded,
        AppColors.rose,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset('assets/today.png', width: 44, height: 44),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.tr('Today Insights', language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.heading2(
                      color: AppColors.onBackground,
                    ).copyWith(fontSize: 24, height: 1.02),
                  ),
                  const SizedBox(height: 4),
                  const _DateTimeLine(),
                ],
              ),
            ),
            _EnergyBadge(rating: horoscope.rating),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 244,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth * 0.72).clamp(
                252.0,
                278.0,
              );
              final itemCount = cards.length + (cards.length ~/ 2);
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: itemCount,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  if ((index + 1) % 3 == 0) {
                    return SizedBox(
                      width: cardWidth,
                      child: const RashiOmNativeAd.feedCompact(),
                    );
                  }
                  final cardIndex = index - ((index + 1) ~/ 3);
                  final card = cards[cardIndex];
                  return SizedBox(
                    width: cardWidth,
                    child: _RashifalSlideCard(
                      title: AppLocalizations.tr(card.$1, language),
                      text: AppLocalizations.tr(card.$2, language),
                      seeMore: AppLocalizations.tr('See More', language),
                      icon: card.$3,
                      color: card.$4,
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < cards.length; index++)
              Container(
                width: index == 0 ? 28 : 20,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: index == 0
                      ? AppColors.purpleGlow
                      : AppColors.subtitle.withValues(alpha: 0.34),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
          ],
        ),
      ],
    );
  }

  String _localizedCardText(
    String section,
    String language,
    DailyHoroscope horoscope,
    String fallback,
  ) {
    if (language == 'bn') {
      return switch (section) {
        'Personal' =>
          'আজ নিজের সিদ্ধান্তে স্থির থাকুন। গুরুত্বপূর্ণ কথা পরিষ্কারভাবে বললে সম্পর্ক ও কাজে ভালো সাড়া পাবেন।',
        'Love' =>
          'প্রিয় মানুষের সঙ্গে নরমভাবে কথা বলুন। ছোট যত্ন, একটি মেসেজ বা সময় দেওয়া সম্পর্ককে আরও উষ্ণ করবে।',
        'Career' =>
          'কাজে মনোযোগ ধরে রাখুন। অসমাপ্ত একটি কাজ শেষ করলে আত্মবিশ্বাস বাড়বে এবং নতুন সুযোগের দরজা খুলবে।',
        'Health' =>
          'শরীরের শক্তি বাঁচিয়ে চলুন। পর্যাপ্ত জল, হালকা হাঁটা এবং কম চাপ আজ আপনার জন্য শুভ।',
        'Avoid' =>
          'তাড়াহুড়ো করে প্রতিক্রিয়া দেবেন না। অহংকার বা অতিরিক্ত চিন্তা থেকে দূরে থাকলে দিন সহজ হবে।',
        _ => fallback,
      };
    }
    if (language == 'hi') {
      return switch (section) {
        'Personal' =>
          'आज अपने निर्णय पर भरोसा रखें। साफ और शांत बात करने से रिश्तों और काम दोनों में अच्छा असर दिखेगा।',
        'Love' =>
          'प्रिय व्यक्ति से नरमी से बात करें। थोड़ा समय, एक संदेश या छोटी देखभाल संबंधों में गर्माहट लाएगी।',
        'Career' =>
          'काम में ध्यान बनाए रखें। एक अधूरा काम पूरा करने से आत्मविश्वास बढ़ेगा और नया अवसर मिल सकता है।',
        'Health' =>
          'ऊर्जा संभालकर चलें। पानी, हल्की सैर और कम तनाव आज आपके लिए शुभ रहेगा।',
        'Avoid' =>
          'जल्दबाज़ी में प्रतिक्रिया न दें। अहंकार और अधिक सोच से दूर रहेंगे तो दिन सरल रहेगा।',
        _ => fallback,
      };
    }
    return switch (section) {
      'Personal' =>
        '${fallback.replaceAll(RegExp(r'\\s+'), ' ').trim()} Stay steady, speak clearly, and choose one meaningful action before the day ends.',
      'Love' =>
        'Warm words matter today. Make time for one honest conversation and let small gestures do the healing.',
      'Career' =>
        '${fallback.replaceAll(RegExp(r'\\s+'), ' ').trim()} Keep your focus narrow and finish the task that brings the most visible progress.',
      'Health' =>
        'Protect your energy with a calmer rhythm. Hydrate, stretch, and avoid carrying everyone else’s stress as your own.',
      'Avoid' =>
        '${fallback.replaceAll(RegExp(r'\\s+'), ' ').trim()} Pause before reacting, especially if pride or impatience starts guiding the moment.',
      _ => fallback,
    };
  }
}

class _RashifalSlideCard extends StatelessWidget {
  final String title;
  final String text;
  final String seeMore;
  final IconData icon;
  final Color color;

  const _RashifalSlideCard({
    required this.title,
    required this.text,
    required this.seeMore,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceLight.withValues(alpha: 0.96),
            AppColors.purpleMid.withValues(alpha: 0.92),
            AppColors.background.withValues(alpha: 0.96),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.38)),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.12),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 34,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -22,
            top: -26,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color.withValues(alpha: 0.22),
                    AppColors.gold.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            color.withValues(alpha: 0.95),
                            AppColors.champagne.withValues(alpha: 0.84),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.18),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(icon, color: AppColors.background, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.heading2(
                          color: AppColors.onBackground,
                        ).copyWith(fontSize: 21, height: 1.05),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 7,
                    overflow: TextOverflow.ellipsis,
                    style:
                        AppTextStyles.body(
                          color: AppColors.cream.withValues(alpha: 0.92),
                        ).copyWith(
                          fontSize: 14,
                          height: 1.24,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => GoRouter.of(context).go('/horoscope'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.gold,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                    label: Text(
                      seeMore,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(color: AppColors.gold).copyWith(
                        fontWeight: FontWeight.w900,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.gold,
                      ),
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

class _LiveRashiMedallion extends StatefulWidget {
  final String assetPath;
  final double size;

  const _LiveRashiMedallion({required this.assetPath, required this.size});

  @override
  State<_LiveRashiMedallion> createState() => _LiveRashiMedallionState();
}

class _LiveRashiMedallionState extends State<_LiveRashiMedallion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size + 34,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipOval(
              child: Image.asset(
                widget.assetPath,
                width: widget.size - 34,
                height: widget.size - 34,
                fit: BoxFit.cover,
              ),
            ),
            RotationTransition(
              turns: _controller,
              child: Image.asset(
                'assets/ring_home_circle.png',
                width: widget.size + 34,
                height: widget.size + 34,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTimeLine extends StatefulWidget {
  const _DateTimeLine();

  @override
  State<_DateTimeLine> createState() => _DateTimeLineState();
}

class _DateTimeLineState extends State<_DateTimeLine> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context).formatMediumDate(_now);
    final time = TimeOfDay.fromDateTime(_now).format(context);
    return Row(
      children: [
        Icon(
          Icons.calendar_month_rounded,
          color: AppColors.subtitle.withValues(alpha: 0.92),
          size: 13,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '$date • $time',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(
              color: AppColors.subtitle,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _EnergyBadge extends StatelessWidget {
  final double rating;

  const _EnergyBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    final percent = (rating / 5).clamp(0.0, 1.0);
    final color = percent >= 0.75
        ? AppColors.mint
        : percent >= 0.45
        ? AppColors.saffron
        : AppColors.rose;
    return SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: percent,
            strokeWidth: 5,
            backgroundColor: Colors.white.withValues(alpha: 0.13),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          Text(
            '${(percent * 100).round()}',
            style: AppTextStyles.caption(
              color: AppColors.onBackground,
            ).copyWith(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
