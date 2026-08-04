import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/free_astrology_api_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/rashiom_design.dart';
import '../../../horoscope/data/models/daily_horoscope.dart';
import '../../../horoscope/providers/horoscope_providers.dart';
import '../../../profile/providers/profile_providers.dart';
import 'rashiom_native_ad.dart';

/// Hero rashi card shown inside the purple home header, matching the
/// reference: animated ring medallion, gold title + date + summary,
/// and a centered yellow CTA at the bottom.
class HomeHeroCard extends ConsumerStatefulWidget {
  const HomeHeroCard({super.key});

  @override
  ConsumerState<HomeHeroCard> createState() => _HomeHeroCardState();
}

class _HomeHeroCardState extends ConsumerState<HomeHeroCard> {
  final _cardKey = GlobalKey();

  Future<void> _shareRashi({
    required DailyHoroscope horoscope,
    required String language,
    required String title,
  }) async {
    try {
      final box = context.findRenderObject() as RenderBox?;
      final sharePositionOrigin = box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size;
      await SchedulerBinding.instance.endOfFrame;
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      if (boundary.debugNeedsPaint) {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        await SchedulerBinding.instance.endOfFrame;
      }
      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData?.buffer.asUint8List();
      if (bytes == null) return;

      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/rashiom_${horoscope.sign.name.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes, flush: true);

      final prediction = AppLocalizations.tr(horoscope.prediction, language);
      const playStoreLink =
          'https://play.google.com/store/apps/details?id=com.rashiom.dailyrashifal';
      final text =
          '$title\n\n$prediction\n\nGet your Rashi free:\n$playStoreLink';

      final result = await SharePlus.instance.share(
        ShareParams(
          title: 'RashiOm',
          subject: title,
          text: text,
          files: [XFile(file.path, mimeType: 'image/png')],
          fileNameOverrides: ['rashiom_${horoscope.sign.name}.png'],
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        await SharePlus.instance.share(
          ShareParams(
            title: 'RashiOm',
            subject: title,
            text: text,
            sharePositionOrigin: sharePositionOrigin,
          ),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Rashi share failed: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.tr('Unable to share right now', language),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final horoscope = ref.watch(todaysHoroscopeProvider);
    final apiForecast = ref.watch(dailyLuckyForecastProvider).valueOrNull;
    final language = ref.watch(profileProvider).language;
    final dateLabel = DateFormat('d MMMM yyyy, EEEE').format(horoscope.date);
    final title =
        '${AppLocalizations.zodiac(horoscope.sign.name, language)} '
        '${AppLocalizations.tr('Rashi', language)}';
    final predictionText = (apiForecast?.prediction.trim().isNotEmpty == true)
        ? apiForecast!.prediction.trim()
        : horoscope.prediction;

    return RepaintBoundary(
      key: _cardKey,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3A0A66), Color(0xFF1C0338), Color(0xFF2E0754)],
          ),
          border: Border.all(color: AppColors.gold.withValues(alpha: .58)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .30),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Faint zodiac-wheel watermark on the right edge.
              Positioned(
                right: -34,
                bottom: -18,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: .14),
                      width: 14,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 6,
                bottom: 16,
                child: Icon(
                  Icons.auto_awesome,
                  color: AppColors.gold.withValues(alpha: .16),
                  size: 30,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Colors.white.withValues(alpha: .12),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _shareRashi(
                      horoscope: horoscope,
                      language: language,
                      title: title,
                    ),
                    child: const SizedBox.square(
                      dimension: 32,
                      child: Icon(
                        Icons.ios_share_rounded,
                        color: Color(0xFFFFD76A),
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 44, 12),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _Medallion(asset: horoscope.sign.iconAsset),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFFFD76A),
                                  fontSize: 21,
                                  height: 1.05,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                dateLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: .78),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppLocalizations.tr(predictionText, language),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: .90),
                                  fontSize: 11,
                                  height: 1.35,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFE27A),
                                      Color(0xFFFFC229),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFE0A413),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: .22,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => context.go('/horoscope'),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            AppLocalizations.tr(
                                              'Read full horoscope',
                                              language,
                                            ),
                                            style: const TextStyle(
                                              color: rashiOmInk,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: rashiOmInk,
                                            size: 15,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
      ),
    );
  }
}

class _Medallion extends StatefulWidget {
  final String asset;

  const _Medallion({required this.asset});

  @override
  State<_Medallion> createState() => _MedallionState();
}

class _MedallionState extends State<_Medallion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 94,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _controller,
            child: Image.asset(
              'assets/ring_centered.png',
              width: 94,
              height: 94,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox.square(
            dimension: 66,
            child: ClipOval(
              child: Image.asset(widget.asset, fit: BoxFit.cover),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cream-area sections: key life areas metrics and do/don't guidance.
class DailyHoroscopeCard extends ConsumerWidget {
  const DailyHoroscopeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horoscope = ref.watch(todaysHoroscopeProvider);
    final language = ref.watch(profileProvider).language;
    final apiForecast = ref.watch(dailyLuckyForecastProvider);
    final forecast = apiForecast.valueOrNull;
    final lifeAreas = forecast?.lifeAreas ?? const [];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _LifeMetrics(
            areas: lifeAreas,
            language: language,
            hasError: apiForecast.hasError,
          ),
          const SizedBox(height: 16),
          _GuidancePanels(
            horoscope: horoscope,
            language: language,
            adviceItems: forecast?.adviceItems ?? const [],
            dontItems: forecast?.dontItems ?? const [],
          ),
        ],
      ),
    );
  }
}

class _LifeMetrics extends StatelessWidget {
  final List<LifeAreaForecast> areas;
  final String language;
  final bool hasError;

  const _LifeMetrics({
    required this.areas,
    required this.language,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final cards = areas
        .where((area) => area.detail.trim().isNotEmpty)
        .map((area) => _LifeAreaCardData.fromForecast(area, language))
        .toList();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations.tr('Key Life Areas', language),
                style: const TextStyle(
                  color: rashiOmInk,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.go('/horoscope'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                '${AppLocalizations.tr('See all', language)} →',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth * .72).clamp(228.0, 270.0);
            return SizedBox(
              height: 172,
              child: cards.isEmpty
                  ? _LifeAreaLoadingRow(
                      width: cardWidth,
                      hasError: hasError,
                      language: language,
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      clipBehavior: Clip.none,
                      itemCount: cards.length + (cards.length ~/ 2),
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        if ((index + 1) % 3 == 0) {
                          return SizedBox(
                            width: cardWidth,
                            child: const _LifeAreaNativeAdCard(),
                          );
                        }
                        final cardIndex = index - (index ~/ 3);
                        return SizedBox(
                          width: cardWidth,
                          child: _LifeAreaCard(
                            data: cards[cardIndex],
                            language: language,
                          ),
                        );
                      },
                    ),
            );
          },
        ),
      ],
    );
  }
}

class _LifeAreaCardData {
  final String label;
  final IconData icon;
  final String assetPath;
  final String detail;

  const _LifeAreaCardData({
    required this.label,
    required this.icon,
    required this.assetPath,
    required this.detail,
  });

  factory _LifeAreaCardData.fromForecast(
    LifeAreaForecast forecast,
    String language,
  ) {
    final detail = _localizedLifeAreaDetail(forecast, language);
    return switch (forecast.key) {
      'Career' => _LifeAreaCardData(
        label: 'Career',
        icon: Icons.work_outline_rounded,
        assetPath: 'assets/cards/career.png',
        detail: detail,
      ),
      'Finance' => _LifeAreaCardData(
        label: 'Finance',
        icon: Icons.currency_rupee_rounded,
        assetPath: 'assets/cards/work.png',
        detail: detail,
      ),
      'Love' => _LifeAreaCardData(
        label: 'Love',
        icon: Icons.favorite_rounded,
        assetPath: 'assets/cards/love.png',
        detail: detail,
      ),
      'Health' => _LifeAreaCardData(
        label: 'Health',
        icon: Icons.monitor_heart_outlined,
        assetPath: 'assets/cards/health.png',
        detail: detail,
      ),
      _ => _LifeAreaCardData(
        label: forecast.key,
        icon: Icons.auto_awesome_rounded,
        assetPath: 'assets/cards/career.png',
        detail: detail,
      ),
    };
  }
}

String _localizedLifeAreaDetail(LifeAreaForecast forecast, String language) {
  if (language == 'en') return forecast.detail;

  final area = AppLocalizations.tr(forecast.key, language);
  final quality = switch (forecast.score) {
    >= 76 => AppLocalizations.tr('Very good', language),
    >= 56 => AppLocalizations.tr('Good', language),
    _ => AppLocalizations.tr('Average', language),
  };

  return switch (language) {
    'hi' =>
      'आज $area में संकेत $quality हैं। शांत मन से फैसले लें, जरूरी बातचीत साफ रखें और छोटे सुधारों पर ध्यान दें।',
    'bn' =>
      'আজ $area ক্ষেত্রে ইঙ্গিত $quality। শান্তভাবে সিদ্ধান্ত নিন, কথা পরিষ্কার রাখুন এবং ছোট উন্নতির দিকে মন দিন।',
    'mr' =>
      'आज $area मध्ये संकेत $quality आहेत. शांतपणे निर्णय घ्या, संवाद स्पष्ट ठेवा आणि छोट्या सुधारणांवर लक्ष द्या.',
    'gu' =>
      'આજે $area માટે સંકેત $quality છે. શાંતિથી નિર્ણય લો, વાતચીત સ્પષ્ટ રાખો અને નાના સુધારાઓ પર ધ્યાન આપો.',
    'ta' =>
      'இன்று $area பகுதியில் நிலை $quality. அமைதியாக முடிவு செய்து, பேச்சை தெளிவாக வைத்துக் கொண்டு சிறிய முன்னேற்றங்களில் கவனம் கொடுங்கள்.',
    'te' =>
      'ఈ రోజు $area విషయంలో సూచన $quality. ప్రశాంతంగా నిర్ణయాలు తీసుకుని, మాటలను స్పష్టంగా ఉంచి చిన్న మెరుగుదలలపై దృష్టి పెట్టండి.',
    'kn' =>
      'ಇಂದು $area ವಿಷಯದಲ್ಲಿ ಸೂಚನೆ $quality. ಶಾಂತವಾಗಿ ನಿರ್ಧಾರ ಮಾಡಿ, ಮಾತನ್ನು ಸ್ಪಷ್ಟವಾಗಿರಿಸಿ ಸಣ್ಣ ಸುಧಾರಣೆಗಳಿಗೆ ಗಮನ ಕೊಡಿ.',
    'ml' =>
      'ഇന്ന് $area മേഖലയിൽ സൂചന $quality ആണ്. ശാന്തമായി തീരുമാനിച്ച്, സംസാരണം വ്യക്തമായി സൂക്ഷിച്ച് ചെറിയ പുരോഗതികളിൽ ശ്രദ്ധിക്കുക.',
    'pa' =>
      'ਅੱਜ $area ਵਿੱਚ ਸੰਕੇਤ $quality ਹਨ। ਸ਼ਾਂਤੀ ਨਾਲ ਫੈਸਲੇ ਕਰੋ, ਗੱਲਬਾਤ ਸਾਫ ਰੱਖੋ ਅਤੇ ਛੋਟੇ ਸੁਧਾਰਾਂ ਤੇ ਧਿਆਨ ਦਿਓ।',
    'or' =>
      'ଆଜି $area ରେ ସଙ୍କେତ $quality ଅଛି। ଶାନ୍ତ ଭାବେ ନିଷ୍ପତ୍ତି ନିଅନ୍ତୁ, କଥା ସ୍ପଷ୍ଟ ରଖନ୍ତୁ ଓ ଛୋଟ ସୁଧାର ଉପରେ ଧ୍ୟାନ ଦିଅନ୍ତୁ।',
    _ => forecast.detail,
  };
}

const _lifeAreaPlaceholders = [
  _LifeAreaCardData(
    label: 'Career',
    icon: Icons.work_outline_rounded,
    assetPath: 'assets/cards/career.png',
    detail: '',
  ),
  _LifeAreaCardData(
    label: 'Finance',
    icon: Icons.currency_rupee_rounded,
    assetPath: 'assets/cards/work.png',
    detail: '',
  ),
  _LifeAreaCardData(
    label: 'Love',
    icon: Icons.favorite_rounded,
    assetPath: 'assets/cards/love.png',
    detail: '',
  ),
  _LifeAreaCardData(
    label: 'Health',
    icon: Icons.monitor_heart_outlined,
    assetPath: 'assets/cards/health.png',
    detail: '',
  ),
];

class _LifeAreaBackground extends StatelessWidget {
  final String assetPath;

  const _LifeAreaBackground({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 1.12,
      child: Image.asset(assetPath, fit: BoxFit.cover),
    );
  }
}

class _LifeAreaCard extends StatelessWidget {
  final _LifeAreaCardData data;
  final String language;

  const _LifeAreaCard({required this.data, required this.language});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: rashiOmInk.withValues(alpha: .04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _LifeAreaBackground(assetPath: data.assetPath),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .20),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .66),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(data.icon, color: rashiOmInk, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppLocalizations.tr(data.label, language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: rashiOmInk,
                            fontSize: 17,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _AutoFitMultilineText(
                      data.detail,
                      style: const TextStyle(
                        color: rashiOmInk,
                        fontSize: 12.8,
                        height: 1.28,
                        fontWeight: FontWeight.w800,
                        shadows: [
                          Shadow(
                            color: Colors.white,
                            blurRadius: 8,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LifeAreaNativeAdCard extends StatelessWidget {
  const _LifeAreaNativeAdCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: rashiOmInk.withValues(alpha: .04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: const [
            _LifeAreaBackground(assetPath: 'assets/cards/work.png'),
            DecoratedBox(decoration: BoxDecoration(color: Color(0x36FFFFFF))),
            RashiOmNativeAd(
              adUnitId: RashiOmNativeAd.recyclerNativeAdUnitId,
              height: 172,
              layout: 'lifeCard',
            ),
          ],
        ),
      ),
    );
  }
}

class _AutoFitMultilineText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _AutoFitMultilineText(this.text, {required this.style});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.topLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: constraints.maxWidth,
              child: Text(
                text,
                softWrap: true,
                overflow: TextOverflow.clip,
                style: style,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LifeAreaLoadingRow extends StatelessWidget {
  final double width;
  final bool hasError;
  final String language;

  const _LifeAreaLoadingRow({
    required this.width,
    required this.hasError,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      itemCount: _lifeAreaPlaceholders.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final data = _lifeAreaPlaceholders[index];
        return SizedBox(
          width: width,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _LifeAreaBackground(assetPath: data.assetPath),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .32),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .60),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(data.icon, color: rashiOmInk, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppLocalizations.tr(data.label, language),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: rashiOmInk,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GuidancePanels extends StatelessWidget {
  final DailyHoroscope horoscope;
  final String language;
  final List<String> adviceItems;
  final List<String> dontItems;

  const _GuidancePanels({
    required this.horoscope,
    required this.language,
    this.adviceItems = const [],
    this.dontItems = const [],
  });

  List<String> _bullets(String text) {
    final cleaned = AppLocalizations.tr(text, language).trim();
    final parts = cleaned
        .split(RegExp(r'[.।!;]'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return [cleaned];
    return parts.take(4).toList();
  }

  List<String> _items(List<String> apiItems, String fallback) {
    final cleaned = apiItems
        .map((item) => AppLocalizations.tr(item, language).trim())
        .where((item) => item.isNotEmpty)
        .take(4)
        .toList();
    if (cleaned.isNotEmpty) return cleaned;
    return _bullets(fallback);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _GuidanceCard(
            title: AppLocalizations.tr('What to do today', language),
            items: _items(adviceItems, horoscope.advice),
            positive: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _GuidanceCard(
            title: AppLocalizations.tr('What not to do today', language),
            items: _items(dontItems, horoscope.dont),
            positive: false,
          ),
        ),
      ],
    );
  }
}

class _GuidanceCard extends StatelessWidget {
  final String title;
  final List<String> items;
  final bool positive;

  const _GuidanceCard({
    required this.title,
    required this.items,
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    final color = positive ? AppColors.mint : AppColors.rose;
    return Container(
      constraints: const BoxConstraints(minHeight: 134),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: .16), Colors.white],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in items) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  positive ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: color,
                  size: 15,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item,
                    maxLines: 3,
                    overflow: TextOverflow.clip,
                    style: const TextStyle(
                      color: rashiOmInk,
                      fontSize: 11.6,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
          ],
        ],
      ),
    );
  }
}
