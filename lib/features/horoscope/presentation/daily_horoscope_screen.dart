import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/app_review_service.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/utils/bengali_format.dart';
import '../../horoscope/data/models/daily_horoscope.dart';
import '../../horoscope/providers/horoscope_providers.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../panchang/providers/panchang_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../../../core/utils/hindu_calendar_format.dart';
import 'widgets/panjika_zodiac_strip.dart';

final horoscopeDayOffsetProvider = StateProvider<int>((ref) => 0);

class DailyHoroscopeScreen extends ConsumerStatefulWidget {
  const DailyHoroscopeScreen({super.key});

  @override
  ConsumerState<DailyHoroscopeScreen> createState() =>
      _DailyHoroscopeScreenState();
}

class _DailyHoroscopeScreenState extends ConsumerState<DailyHoroscopeScreen> {
  @override
  void initState() {
    super.initState();
    _setFullscreenRashifalMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          AppReviewService.instance.requestAfterRashiReveal();
        }
      });
    });
  }

  @override
  void dispose() {
    _restoreSystemUi();
    super.dispose();
  }

  Future<void> _setFullscreenRashifalMode() async {
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top],
    );
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  Future<void> _restoreSystemUi() async {
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top],
    );
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final selectedSign = ref.watch(selectedSignProvider);
    final dayOffset = ref.watch(horoscopeDayOffsetProvider);
    final horoscope = ref.watch(
      dailyHoroscopeForDateProvider((
        signName: selectedSign.name,
        dayOffset: dayOffset,
      )),
    );
    final luckyAsync = ref.watch(
      dailyLuckyForecastForDateProvider((
        sign: selectedSign,
        locale: language,
        dayOffset: dayOffset,
      )),
    );

    return Scaffold(
      backgroundColor: PanjikaColors.purpleDeep,
      body: Stack(
        children: [
          Column(
            children: [
              _PanjikaHoroscopeAppBar(
                language: language,
                subtitle: _todaySubtitle(ref, language),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 210),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      luckyAsync.when(
                        data: (lucky) => _ScoreHeader(
                          key: ValueKey(
                            'score-${horoscope.sign.name}-$dayOffset',
                          ),
                          horoscope: horoscope,
                          lucky: lucky,
                          language: language,
                        ),
                        loading: () => _ScoreHeader(
                          key: ValueKey(
                            'score-${horoscope.sign.name}-$dayOffset',
                          ),
                          horoscope: horoscope,
                          language: language,
                        ),
                        error: (_, _) => _ScoreHeader(
                          key: ValueKey(
                            'score-${horoscope.sign.name}-$dayOffset',
                          ),
                          horoscope: horoscope,
                          language: language,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _DatePills(
                        language: language,
                        selectedOffset: dayOffset,
                        onChanged: (offset) =>
                            ref
                                    .read(horoscopeDayOffsetProvider.notifier)
                                    .state =
                                offset,
                      ),
                      const SizedBox(height: 10),
                      _PredictionBody(
                        key: ValueKey(
                          'prediction-${horoscope.sign.name}-$dayOffset',
                        ),
                        horoscope: horoscope,
                        luckyAsync: luckyAsync,
                        language: language,
                        dayOffset: dayOffset,
                      ),
                    ],
                  ),
                ),
              ),
              const PanjikaZodiacStrip(),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 92,
            child: const ColoredBox(
              color: Color(0xFFF1F1F4),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: RashiOmAdaptiveBannerAd(
                  placement: 'rashifal_sticky_bottom',
                  backgroundColor: Color(0xFFF1F1F4),
                  useStandardBanner: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _todaySubtitle(WidgetRef ref, String language) {
    final panchang = ref.watch(todaysPanchangFallbackProvider);
    final dayMonth = HinduCalendarFormat.primaryDateDayMonth(
      panchang,
      language,
    );
    final year = HinduCalendarFormat.primaryDateYear(panchang, language);
    return '${AppLocalizations.tr('Today', language)} : $dayMonth $year';
  }
}

class _PanjikaHoroscopeAppBar extends StatelessWidget {
  final String language;
  final String subtitle;

  const _PanjikaHoroscopeAppBar({
    required this.language,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(4, top + 4, 12, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                context.go('/');
              }
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.tr('Horoscope', language),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .82),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

class _ScoreHeader extends StatelessWidget {
  final DailyHoroscope horoscope;
  final DailyLuckyForecast? lucky;
  final String language;

  const _ScoreHeader({
    super.key,
    required this.horoscope,
    required this.language,
    this.lucky,
  });

  @override
  Widget build(BuildContext context) {
    final luckyColor = lucky?.luckyColors.isNotEmpty == true
        ? lucky!.luckyColors.first.label
        : horoscope.luckyColor;
    final luckyColorHex = lucky?.luckyColors.isNotEmpty == true
        ? lucky!.luckyColors.first.hex
        : horoscope.luckyColorHex;
    final luckyNumbers = lucky?.luckyNumbers.isNotEmpty == true
        ? lucky!.luckyNumbers.join(', ')
        : '${horoscope.luckyNumber}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          horoscope.sign.iconAsset,
          width: 44,
          height: 44,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.zodiac(horoscope.sign.name, language),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              _LuckyColorPalette(
                language: language,
                label: luckyColor,
                hex: luckyColorHex,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _MiniInfoPill(
          label: AppLocalizations.tr('Lucky Numbers', language),
          value: language == 'bn'
              ? BengaliFormat.toBnDigits(luckyNumbers)
              : luckyNumbers,
        ),
      ],
    );
  }
}

class _MiniInfoPill extends StatelessWidget {
  final String label;
  final String value;

  const _MiniInfoPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 62),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .72),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePills extends StatelessWidget {
  final String language;
  final int selectedOffset;
  final ValueChanged<int> onChanged;

  const _DatePills({
    required this.language,
    required this.selectedOffset,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final labels = [
      AppLocalizations.tr('Today', language),
      AppLocalizations.tr('Tomorrow', language),
      AppLocalizations.tr('Day after', language),
    ];

    return Row(
      children: List.generate(labels.length, (index) {
        final active = index == selectedOffset;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == labels.length - 1 ? 0 : 8),
            child: InkWell(
              onTap: () => onChanged(index),
              borderRadius: BorderRadius.circular(24),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? PanjikaColors.gold : Colors.white12,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  labels[index],
                  style: TextStyle(
                    color: active ? PanjikaColors.ink : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _PredictionBody extends StatelessWidget {
  final DailyHoroscope horoscope;
  final AsyncValue<DailyLuckyForecast> luckyAsync;
  final String language;
  final int dayOffset;

  const _PredictionBody({
    super.key,
    required this.horoscope,
    required this.luckyAsync,
    required this.language,
    required this.dayOffset,
  });

  @override
  Widget build(BuildContext context) {
    final lucky = luckyAsync.valueOrNull;
    final prediction = lucky?.prediction.trim().isNotEmpty == true
        ? lucky!.prediction
        : horoscope.prediction;
    final advice = lucky?.adviceItems ?? [horoscope.advice];
    final donts = lucky?.dontItems ?? [horoscope.dont];
    final score = lucky != null && lucky.lifeAreas.isNotEmpty
        ? (lucky.lifeAreas.map((e) => e.score).reduce((a, b) => a + b) /
                  lucky.lifeAreas.length)
              .round()
              .clamp(0, 100)
        : (horoscope.rating * 20).round().clamp(0, 100);
    final mainPrediction = _localizedApiText(
      prediction,
      language,
      fallbackKey: _mainRashifalFallback(
        horoscope: horoscope,
        dayOffset: dayOffset,
        language: language,
      ),
    );
    final tabs = _rashifalTabs(
      lucky: lucky,
      horoscope: horoscope,
      prediction: mainPrediction,
      language: language,
      dayOffset: dayOffset,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Divider(color: Colors.white.withValues(alpha: .35)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                AppLocalizations.tr('Horoscope', language),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Divider(color: Colors.white.withValues(alpha: .35)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _MainRashifalCard(
          language: language,
          score: score,
          prediction: mainPrediction,
        ),
        const SizedBox(height: 12),
        Text(
          AppLocalizations.tr('Life Areas', language),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        for (final tab in tabs) ...[
          _LifeAreaCard(tab: tab, language: language),
          const SizedBox(height: 8),
        ],
        if (dayOffset == 0 && advice.isNotEmpty) ...[
          const SizedBox(height: 16),
          _GuidanceBlock(
            title: AppLocalizations.tr('Do', language),
            items: advice,
            language: language,
            fallbackKey:
                'Take steady action and keep your communication calm today.',
            color: PanjikaColors.green,
          ),
        ],
        if (dayOffset == 0 && donts.isNotEmpty) ...[
          const SizedBox(height: 10),
          _GuidanceBlock(
            title: AppLocalizations.tr('Don\'t', language),
            items: donts,
            language: language,
            fallbackKey: 'Avoid hurry, overthinking and unnecessary arguments.',
            color: PanjikaColors.activeOrange,
          ),
        ],
      ],
    );
  }
}

class _MainRashifalCard extends StatelessWidget {
  final String language;
  final int score;
  final String prediction;

  const _MainRashifalCard({
    required this.language,
    required this.score,
    required this.prediction,
  });

  @override
  Widget build(BuildContext context) {
    final scoreText = language == 'bn'
        ? BengaliFormat.toBnDigits('$score')
        : '$score';
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.tr('Today\'s Rashifal', language),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: PanjikaColors.gold,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${AppLocalizations.tr('Score', language)} $scoreText',
                  style: const TextStyle(
                    color: PanjikaColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            prediction,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.42,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LuckyColorPalette extends StatelessWidget {
  final String language;
  final String label;
  final String hex;

  const _LuckyColorPalette({
    required this.language,
    required this.label,
    required this.hex,
  });

  @override
  Widget build(BuildContext context) {
    final color = _colorFromHex(hex);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '${AppLocalizations.tr('Lucky Color', language)}: ${AppLocalizations.tr(label, language)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .9),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _LifeAreaCard extends StatelessWidget {
  final _RashifalTab tab;
  final String language;

  const _LifeAreaCard({required this.tab, required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: PanjikaColors.gold.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(tab.icon, color: PanjikaColors.gold, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tab.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (tab.score > 0)
                      Text(
                        language == 'bn'
                            ? BengaliFormat.toBnDigits('${tab.score}')
                            : '${tab.score}',
                        style: const TextStyle(
                          color: PanjikaColors.gold,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  tab.detail,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .90),
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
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

class _RashifalTab {
  final String key;
  final String label;
  final IconData icon;
  final int score;
  final String detail;

  const _RashifalTab({
    required this.key,
    required this.label,
    required this.icon,
    required this.score,
    required this.detail,
  });
}

List<_RashifalTab> _rashifalTabs({
  required DailyLuckyForecast? lucky,
  required DailyHoroscope horoscope,
  required String prediction,
  required String language,
  required int dayOffset,
}) {
  final areas = lucky?.lifeAreas ?? const <LifeAreaForecast>[];

  LifeAreaForecast? area(String key) {
    for (final item in areas) {
      if (item.key.toLowerCase() == key.toLowerCase()) return item;
    }
    return null;
  }

  String detailFor(String key) {
    final fallback = _areaFallbackDetail(
      area: key,
      horoscope: horoscope,
      dayOffset: dayOffset,
      language: language,
    );
    final detail = area(key)?.detail.trim() ?? '';
    if (detail.isNotEmpty) {
      return _localizedApiText(detail, language, fallbackKey: fallback);
    }
    return _localizedApiText(fallback, language, fallbackKey: fallback);
  }

  final career = area('Career');
  final love = area('Love');
  final health = area('Health');
  final finance = area('Finance');
  final successScore = areas.isEmpty
      ? (horoscope.rating * 20).round()
      : (areas.map((e) => e.score).reduce((a, b) => a + b) / areas.length)
            .round();

  return [
    _RashifalTab(
      key: 'career',
      label: AppLocalizations.tr('Career', language),
      icon: Icons.work_outline_rounded,
      score: career?.score ?? 0,
      detail: detailFor('Career'),
    ),
    _RashifalTab(
      key: 'love',
      label: AppLocalizations.tr('Love', language),
      icon: Icons.favorite_border_rounded,
      score: love?.score ?? 0,
      detail: detailFor('Love'),
    ),
    _RashifalTab(
      key: 'success',
      label: AppLocalizations.tr('Success', language),
      icon: Icons.emoji_events_outlined,
      score: successScore.clamp(0, 100),
      detail: _localizedApiText(
        prediction,
        language,
        fallbackKey: _areaFallbackDetail(
          area: 'Success',
          horoscope: horoscope,
          dayOffset: dayOffset,
          language: language,
        ),
      ),
    ),
    _RashifalTab(
      key: 'health',
      label: AppLocalizations.tr('Health', language),
      icon: Icons.health_and_safety_outlined,
      score: health?.score ?? 0,
      detail: detailFor('Health'),
    ),
    _RashifalTab(
      key: 'finance',
      label: AppLocalizations.tr('Finance', language),
      icon: Icons.account_balance_wallet_outlined,
      score: finance?.score ?? 0,
      detail: detailFor('Finance'),
    ),
  ];
}

String _mainRashifalFallback({
  required DailyHoroscope horoscope,
  required int dayOffset,
  required String language,
}) {
  final sign = AppLocalizations.zodiac(horoscope.sign.name, language);
  final day = _rashifalDayLabel(dayOffset, language);
  final index = _variantIndex(horoscope.sign.name, dayOffset, 'main');
  final lines = switch (language) {
    'bn' => [
      '$day $sign রাশির জন্য সিদ্ধান্ত ধীরে নেওয়া ভালো। কাজ, সম্পর্ক ও শরীরের যত্নে ভারসাম্য রাখলে ফল পরিষ্কারভাবে এগোবে।',
      '$day $sign রাশির ক্ষেত্রে আটকে থাকা একটি বিষয় একটু নরমভাবে সামলালে সুবিধা হবে। তাড়াহুড়ো না করে পরিকল্পনা ধরে এগোন।',
      '$day $sign রাশির ভাগ্যে সহায়তা আছে, তবে কথাবার্তায় সংযম দরকার। ছোট কাজ শেষ করলে বড় চাপ অনেকটাই কমবে।',
    ],
    'hi' => [
      '$day $sign राशि के लिए फैसले शांत मन से लेना बेहतर रहेगा। काम, रिश्ते और सेहत में संतुलन रखेंगे तो परिणाम साफ दिखेगा।',
      '$day $sign राशि में रुका हुआ मामला धीरे-धीरे आगे बढ़ सकता है। जल्दबाजी से बचें और अपनी योजना पर टिके रहें।',
      '$day $sign राशि के लिए सहयोग मिलने की संभावना है, लेकिन बातों में संयम जरूरी रहेगा। छोटे काम पूरे करने से दबाव कम होगा।',
    ],
    _ => [
      '$day brings a practical tone for $sign. Keep work, relationships, and health balanced, and avoid rushing important choices.',
      '$day can move one stuck matter forward for $sign. Stay patient, check details, and keep your plan simple.',
      '$day favors steady action for $sign. Complete small tasks first and use calm words in sensitive conversations.',
    ],
  };
  return lines[index % lines.length];
}

String _areaFallbackDetail({
  required String area,
  required DailyHoroscope horoscope,
  required int dayOffset,
  required String language,
}) {
  final sign = AppLocalizations.zodiac(horoscope.sign.name, language);
  final day = _rashifalDayLabel(dayOffset, language);
  final index = _variantIndex(horoscope.sign.name, dayOffset, area);
  final key = area.toLowerCase();

  List<String> values(List<String> en, List<String> hi, List<String> bn) {
    return switch (language) {
      'bn' => bn,
      'hi' => hi,
      _ => en,
    };
  }

  final lines = switch (key) {
    'career' => values(
      [
        '$day $sign career needs focused execution. Finish one pending task before starting a new discussion.',
        '$day $sign should keep work communication short and clear. A delayed reply or document may need attention.',
        '$day $sign can gain progress by choosing practical steps over big promises. Support may come after you show consistency.',
      ],
      [
        '$day $sign राशि के करियर में फोकस जरूरी रहेगा। नया काम शुरू करने से पहले एक लंबित काम पूरा करें।',
        '$day $sign राशि को काम की बातचीत छोटी और साफ रखनी चाहिए। कोई रुका जवाब या दस्तावेज ध्यान मांग सकता है।',
        '$day $sign राशि को बड़े वादों से ज्यादा व्यावहारिक कदम लाभ देंगे। लगातार प्रयास दिखाने पर सहयोग मिलेगा।',
      ],
      [
        '$day $sign রাশির কর্মক্ষেত্রে মনোযোগ দরকার। নতুন আলোচনা শুরুর আগে একটি বাকি কাজ শেষ করুন।',
        '$day $sign রাশির কাজের কথাবার্তা ছোট ও পরিষ্কার রাখুন। কোনো আটকে থাকা উত্তর বা কাগজে নজর দিতে হতে পারে।',
        '$day $sign রাশির জন্য বড় প্রতিশ্রুতির চেয়ে বাস্তব পদক্ষেপ বেশি ফল দেবে। নিয়মিততা দেখালে সহায়তা আসবে।',
      ],
    ),
    'love' => values(
      [
        '$day $sign love life needs soft words. Listen first, then speak, especially if an old topic returns.',
        '$day $sign relationships improve through appreciation. Avoid testing someone emotionally or stretching a small issue.',
        '$day $sign should give space and warmth together. A simple message can reduce distance.',
      ],
      [
        '$day $sign राशि के प्रेम में नरम शब्द जरूरी रहेंगे। कोई पुरानी बात आए तो पहले सुनें, फिर बोलें।',
        '$day $sign राशि के रिश्ते सराहना से बेहतर होंगे। छोटी बात को भावनात्मक परीक्षा न बनाएं।',
        '$day $sign राशि को रिश्तों में जगह और अपनापन दोनों रखना होगा। एक सरल संदेश दूरी कम कर सकता है।',
      ],
      [
        '$day $sign রাশির প্রেমে নরম কথা জরুরি। পুরনো প্রসঙ্গ এলে আগে শুনুন, তারপর বলুন।',
        '$day $sign রাশির সম্পর্ক প্রশংসা ও যত্নে ভালো হবে। ছোট বিষয়কে আবেগের পরীক্ষা বানাবেন না।',
        '$day $sign রাশির সম্পর্কে জায়গা ও উষ্ণতা দুটোই দরকার। একটি সহজ বার্তা দূরত্ব কমাতে পারে।',
      ],
    ),
    'success' => values(
      [
        '$day $sign success comes through patience and timing. Choose the task that gives the clearest result first.',
        '$day $sign can turn effort into visible progress by avoiding distractions and finishing what is already open.',
        '$day $sign gets better results by trusting facts. A small correction can improve the whole plan.',
      ],
      [
        '$day $sign राशि को सफलता धैर्य और सही समय से मिलेगी। पहले वही काम चुनें जिसका परिणाम साफ हो।',
        '$day $sign राशि खुला काम पूरा करके और ध्यान भटकने से बचकर प्रगति देख सकती है।',
        '$day $sign राशि को तथ्यों पर भरोसा करना चाहिए। छोटी सुधार पूरी योजना को बेहतर कर सकता है।',
      ],
      [
        '$day $sign রাশির সাফল্য ধৈর্য ও সঠিক সময়ে আসবে। আগে সেই কাজ ধরুন যার ফল সবচেয়ে পরিষ্কার।',
        '$day $sign রাশি খোলা কাজ শেষ করলে এবং মনোযোগ ধরে রাখলে উন্নতি দেখবে।',
        '$day $sign রাশির জন্য তথ্যের উপর ভরসা ভালো। ছোট সংশোধন পুরো পরিকল্পনা উন্নত করতে পারে।',
      ],
    ),
    'health' => values(
      [
        '$day $sign health asks for regular food, water, and rest. Do not ignore small tiredness signals.',
        '$day $sign energy improves with lighter routine and short breaks. Avoid pushing the body too hard.',
        '$day $sign should protect sleep and digestion. A calm evening will help recovery.',
      ],
      [
        '$day $sign राशि की सेहत के लिए समय पर भोजन, पानी और आराम जरूरी है। छोटी थकान को नजरअंदाज न करें।',
        '$day $sign राशि की ऊर्जा हल्की दिनचर्या और छोटे ब्रेक से सुधरेगी। शरीर पर ज्यादा दबाव न डालें।',
        '$day $sign राशि को नींद और पाचन का ध्यान रखना चाहिए। शांत शाम से रिकवरी बेहतर होगी।',
      ],
      [
        '$day $sign রাশির স্বাস্থ্যের জন্য সময়মতো খাবার, জল ও বিশ্রাম জরুরি। ছোট ক্লান্তির সংকেত এড়িয়ে যাবেন না।',
        '$day $sign রাশির শক্তি হালকা রুটিন ও ছোট বিরতিতে ভালো হবে। শরীরকে বেশি চাপ দেবেন না।',
        '$day $sign রাশির ঘুম ও হজমের দিকে নজর রাখা দরকার। শান্ত সন্ধ্যা শরীরকে সাহায্য করবে।',
      ],
    ),
    _ => values(
      [
        '$day $sign money matters need a clear limit. Avoid impulse spending and check one detail before payment.',
        '$day $sign should keep budget decisions practical. A delayed expense may need review.',
        '$day $sign finance improves by saving first and spending later. Do not mix emotion with money choices.',
      ],
      [
        '$day $sign राशि के धन मामलों में साफ सीमा जरूरी है। अचानक खर्च से बचें और भुगतान से पहले एक बात जांचें।',
        '$day $sign राशि को बजट फैसले व्यावहारिक रखने चाहिए। कोई रुका खर्च फिर से देखना पड़ सकता है।',
        '$day $sign राशि की आर्थिक स्थिति पहले बचत और फिर खर्च से सुधरेगी। पैसों में भावना न मिलाएं।',
      ],
      [
        '$day $sign রাশির অর্থ বিষয়ে পরিষ্কার সীমা দরকার। হঠাৎ খরচ এড়িয়ে পেমেন্টের আগে একটি তথ্য যাচাই করুন।',
        '$day $sign রাশির বাজেট সিদ্ধান্ত বাস্তব রাখুন। কোনো আটকে থাকা খরচ আবার দেখতে হতে পারে।',
        '$day $sign রাশির অর্থভাগ্য আগে সঞ্চয়, পরে খরচ করলে ভালো থাকবে। টাকার সিদ্ধান্তে আবেগ মেশাবেন না।',
      ],
    ),
  };
  return lines[index % lines.length];
}

String _rashifalDayLabel(int dayOffset, String language) {
  if (language == 'bn') {
    return switch (dayOffset) {
      1 => 'কাল',
      2 => 'পরশু',
      _ => 'আজ',
    };
  }
  if (language == 'hi') {
    return switch (dayOffset) {
      1 => 'कल',
      2 => 'परसों',
      _ => 'आज',
    };
  }
  return switch (dayOffset) {
    1 => 'Tomorrow',
    2 => 'The day after tomorrow',
    _ => 'Today',
  };
}

int _variantIndex(String signName, int dayOffset, String area) {
  final seed = '$signName-$dayOffset-$area'.codeUnits.fold<int>(
    0,
    (sum, code) => sum + code,
  );
  return seed.abs() % 3;
}

Color _colorFromHex(String hex) {
  final clean = hex.trim().replaceFirst('#', '');
  final value = int.tryParse(clean.length == 6 ? 'FF$clean' : clean, radix: 16);
  return value == null ? PanjikaColors.gold : Color(value);
}

String _localizedApiText(
  String text,
  String language, {
  required String fallbackKey,
}) {
  final trimmed = text.trim();
  final localized = AppLocalizations.tr(trimmed, language);
  if (language == 'en') return trimmed.isEmpty ? fallbackKey : trimmed;
  if (trimmed.isEmpty || (localized == trimmed && _looksEnglish(trimmed))) {
    return AppLocalizations.tr(fallbackKey, language);
  }
  return localized;
}

bool _looksEnglish(String text) {
  final letters = RegExp(r'[A-Za-z]').allMatches(text).length;
  if (letters == 0) return false;
  final nonAscii = RegExp(r'[^\x00-\x7F]').allMatches(text).length;
  return letters > nonAscii;
}

class _GuidanceBlock extends StatelessWidget {
  final String title;
  final List<String> items;
  final String language;
  final String fallbackKey;
  final Color color;

  const _GuidanceBlock({
    required this.title,
    required this.items,
    required this.language,
    required this.fallbackKey,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        for (final item in items.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '• ${_localizedApiText(item, language, fallbackKey: fallbackKey)}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: .9),
                fontSize: 14,
                height: 1.35,
              ),
              textScaler: const TextScaler.linear(1.0),
            ),
          ),
      ],
    );
  }
}
