import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_art.dart';
import '../../horoscope/data/models/daily_horoscope.dart';
import '../../horoscope/data/models/period_horoscope.dart';
import '../../horoscope/providers/horoscope_providers.dart';
import '../../horoscope/services/rashi_calculator.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/providers/profile_providers.dart';
import 'widgets/zodiac_selector.dart';

class DailyHoroscopeScreen extends ConsumerWidget {
  const DailyHoroscopeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horoscope = ref.watch(todaysHoroscopeProvider);
    final profile = ref.watch(profileProvider);
    final language = profile.language;
    final tabIndex = ref.watch(selectedHoroscopeTabProvider);
    final tabs = const ['Today', 'Weekly', 'Monthly', 'Yearly'];
    final period = tabs[tabIndex].toLowerCase();
    final periodHoroscope = ref.watch(
      periodHoroscopeProvider((sign: horoscope.sign.name, period: period)),
    );

    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                _Header(language: language),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.tr('Select Your Zodiac', language),
                  style: const TextStyle(
                    color: AppColors.subtitle,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                const ZodiacSelector(compact: true),
                const SizedBox(height: 6),
                _Tabs(
                  language: language,
                  selectedIndex: tabIndex,
                  onChanged: (index) {
                    ref.read(selectedHoroscopeTabProvider.notifier).state =
                        index;
                  },
                ),
                const SizedBox(height: 12),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: RashiOmNativeAd.feed(),
                ),
                const SizedBox(height: 12),
                if (tabIndex == 0)
                  _MainPrediction(horoscope: horoscope, language: language)
                else
                  _PeriodPrediction(
                    horoscope: periodHoroscope,
                    language: language,
                  ),
                const SizedBox(height: 10),
                _TopicRows(
                  horoscope: horoscope,
                  periodHoroscope: periodHoroscope,
                  tabIndex: tabIndex,
                  language: language,
                ),
                const SizedBox(height: 14),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: RashiOmNativeAd.feed(
                    adUnitId: RashiOmNativeAd.squareAdUnitId,
                  ),
                ),
                const SizedBox(height: 14),
                _BirthChartCard(language: language),
                const SizedBox(height: 14),
                _OtherRashiFinder(language: language),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String language;

  const _Header({required this.language});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.onBackground,
            ),
          ),
          Expanded(
            child: Text(
              AppLocalizations.tr('Horoscope', language),
              textAlign: TextAlign.center,
              style: AppTextStyles.body(
                color: AppColors.onBackground,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            onPressed: () => context.go('/profile'),
            icon: const Icon(
              Icons.person_rounded,
              color: AppColors.onBackground,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  final String language;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _Tabs({
    required this.language,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = ['Today', 'Weekly', 'Monthly', 'Yearly'];
    return Container(
      height: 42,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withValues(alpha: 0.7),
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      AppLocalizations.tr(tabs[i], language),
                      style:
                          AppTextStyles.caption(
                            color: i == selectedIndex
                                ? AppColors.gold
                                : AppColors.subtitle,
                          ).copyWith(
                            fontWeight: i == selectedIndex
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 9),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 2,
                      width: i == selectedIndex ? 34 : 0,
                      color: i == selectedIndex
                          ? AppColors.gold
                          : Colors.transparent,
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

class _PeriodPrediction extends StatelessWidget {
  final PeriodHoroscope horoscope;
  final String language;

  const _PeriodPrediction({required this.horoscope, required this.language});

  @override
  Widget build(BuildContext context) {
    final title = _NativeHoroscopeCopy.periodTitle(horoscope.period, language);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: PurpleCosmicPanel(
        height: 250,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    horoscope.sign.iconAsset,
                    width: 58,
                    height: 58,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.heading2(color: Colors.white),
                  ),
                ),
                Text(
                  AppLocalizations.zodiac(horoscope.sign.name, language),
                  style: AppTextStyles.bodySmall(
                    color: AppColors.gold,
                  ).copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Text(
                _NativeHoroscopeCopy.periodBody(
                  sign: horoscope.sign.name,
                  period: horoscope.period,
                  language: language,
                ),
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall(
                  color: Colors.white,
                ).copyWith(height: 1.45),
              ),
            ),
            Row(
              children: [
                _SignalChip(
                  icon: Icons.work_rounded,
                  label: AppLocalizations.tr('Career', language),
                  color: AppColors.gold,
                ),
                const SizedBox(width: 8),
                _SignalChip(
                  icon: Icons.favorite_rounded,
                  label: AppLocalizations.tr('Love', language),
                  color: AppColors.rose,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SignalChip(
                    icon: Icons.health_and_safety_rounded,
                    label: AppLocalizations.tr('Health', language),
                    color: AppColors.mint,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NativeHoroscopeCopy {
  static String text(String key, String language) {
    const copy = {
      'en': {
        'today_leo':
            'Move with confidence today. Keep your words warm, use the lucky time for important work, and keep ego away from decisions.',
        'today_default':
            'Move calmly today and your work will settle well. Avoid rushing in relationships, work, and money; clear decisions are your strength.',
        'love': 'Give relationships softer words and attention.',
        'career': 'Stay steady at work; results will follow.',
        'health': 'Use your energy with balance.',
        'finance': 'Check the need before spending.',
        'Find another Rashi': 'Find another person\'s rashi',
        'Name': 'Name',
        'Birth date': 'Birth date',
        'Birth time': 'Birth time',
        'Birth place': 'Birth place',
        'I don\'t know': 'I don\'t know',
        'Find Rashi': 'Find Rashi',
        'Select date': 'Select date',
        'Select time': 'Select time',
        'Enter place': 'Enter place',
        'Result': 'Result',
        'Calculating': 'Calculating...',
        'Birth details required': 'Please add birth date and place.',
        'Rashi lookup failed': 'Could not calculate from API. Check details.',
        'Nakshatra': 'Nakshatra',
        'Pada': 'Pada',
        'weekly_title': 'Weekly Horoscope',
        'monthly_title': 'Monthly Horoscope',
        'yearly_title': 'Yearly Horoscope',
        'weekly_body':
            'Move slowly but firmly this week. Responsibility may increase at work, clear communication will reduce misunderstandings, and money matters need planning.',
        'monthly_body':
            'This month supports finishing old work and arranging new plans. Balance family, health, and money to see steady progress.',
        'yearly_body':
            'Patience, learning, and wise decisions are your strongest support this year. Opportunities will grow, but check every major step carefully.',
        'weekly_love':
            'This week favors honest conversations and softer responses.',
        'weekly_career': 'Responsibility may rise; stay visible and organized.',
        'weekly_health': 'Protect sleep and avoid pushing your energy too far.',
        'weekly_finance':
            'Plan expenses carefully and delay impulsive commitments.',
        'monthly_love':
            'Relationships improve through patience, time, and shared plans.',
        'monthly_career':
            'Finish pending work first; new opportunities follow after that.',
        'monthly_health':
            'Build a steady routine instead of sudden extreme changes.',
        'monthly_finance':
            'Review savings, subscriptions, and long-term commitments.',
        'yearly_love':
            'This year rewards mature choices and emotional consistency.',
        'yearly_career':
            'Learning, leadership, and steady effort open bigger doors.',
        'yearly_health':
            'Regular habits will matter more than short bursts of discipline.',
        'yearly_finance':
            'Avoid speculation; long-term planning brings stronger growth.',
      },
      'bn': {
        'today_leo':
            'আজ আত্মবিশ্বাস ধরে এগোন। কথাবার্তায় উষ্ণতা রাখুন, গুরুত্বপূর্ণ কাজ শুভ সময়ে করুন, আর অহংকার দিয়ে সিদ্ধান্ত নেবেন না।',
        'today_default':
            'আজ শান্ত মাথায় এগোলে কাজ গুছবে। সম্পর্ক, কাজ ও অর্থের বিষয়ে তাড়াহুড়ো নয়; পরিষ্কার সিদ্ধান্তই আপনার শক্তি।',
        'love': 'সম্পর্কে কোমল কথা ও মনোযোগ দিন।',
        'career': 'কাজে স্থিরতা রাখুন, ফল আসবে।',
        'health': 'শরীরের শক্তি সামলে ব্যবহার করুন।',
        'finance': 'খরচের আগে প্রয়োজন যাচাই করুন।',
        'Find another Rashi': 'অন্য ব্যক্তির রাশি জানুন',
        'Name': 'নাম',
        'Birth date': 'জন্ম তারিখ',
        'Birth time': 'জন্ম সময়',
        'Birth place': 'জন্মস্থান',
        'I don\'t know': 'জানি না',
        'Find Rashi': 'রাশি দেখুন',
        'Select date': 'তারিখ বাছুন',
        'Select time': 'সময় বাছুন',
        'Enter place': 'স্থান লিখুন',
        'Result': 'ফলাফল',
        'Calculating': 'গণনা হচ্ছে...',
        'Birth details required': 'জন্ম তারিখ ও স্থান দিন।',
        'Rashi lookup failed': 'API থেকে গণনা করা গেল না। তথ্য যাচাই করুন।',
        'Nakshatra': 'নক্ষত্র',
        'Pada': 'পদ',
        'weekly_title': 'সাপ্তাহিক রাশিফল',
        'monthly_title': 'মাসিক রাশিফল',
        'yearly_title': 'বার্ষিক রাশিফল',
        'weekly_body':
            'এই সপ্তাহে ধীরে কিন্তু দৃঢ়ভাবে এগোন। কাজের জায়গায় দায়িত্ব বাড়তে পারে, সম্পর্কের ক্ষেত্রে স্পষ্ট কথা বললে ভুল বোঝাবুঝি কমবে। অর্থের বিষয়ে পরিকল্পনা করে চলুন।',
        'monthly_body':
            'এই মাসে পুরোনো কাজ শেষ করা ও নতুন পরিকল্পনা সাজানোর সময়। পরিবার, স্বাস্থ্য ও অর্থের মধ্যে ভারসাম্য রাখলে উন্নতি পরিষ্কার দেখা যাবে।',
        'yearly_body':
            'এই বছর ধৈর্য, শেখা ও সঠিক সিদ্ধান্ত আপনার সবচেয়ে বড় সহায়। কাজের সুযোগ বাড়বে, কিন্তু প্রতিটি বড় পদক্ষেপ যাচাই করে নেওয়া ভালো।',
        'weekly_love': 'এই সপ্তাহে খোলামেলা কথা ও নরম আচরণ সম্পর্ক ভালো রাখবে।',
        'weekly_career': 'দায়িত্ব বাড়তে পারে; কাজ গুছিয়ে দৃশ্যমান থাকুন।',
        'weekly_health': 'ঘুম ও শক্তি সামলে চলুন, অতিরিক্ত চাপ নেবেন না।',
        'weekly_finance': 'খরচ পরিকল্পনা করে করুন, হঠাৎ সিদ্ধান্ত এড়িয়ে চলুন।',
        'monthly_love': 'ধৈর্য, সময় ও যৌথ পরিকল্পনায় সম্পর্ক গভীর হবে।',
        'monthly_career': 'আগের কাজ শেষ করলে নতুন সুযোগ পরিষ্কার হবে।',
        'monthly_health': 'হঠাৎ বদল নয়, নিয়মিত রুটিন শরীরকে সাহায্য করবে।',
        'monthly_finance': 'সঞ্চয়, সাবস্ক্রিপশন ও বড় প্রতিশ্রুতি আবার দেখুন।',
        'yearly_love': 'এই বছর পরিণত সিদ্ধান্ত ও আবেগের স্থিরতা ফল দেবে।',
        'yearly_career': 'শেখা, নেতৃত্ব ও ধারাবাহিক পরিশ্রম বড় দরজা খুলবে।',
        'yearly_health': 'ছোট কিন্তু নিয়মিত অভ্যাসই সবচেয়ে বেশি কাজে দেবে।',
        'yearly_finance':
            'ঝুঁকিপূর্ণ পথে নয়, দীর্ঘমেয়াদি পরিকল্পনায় উন্নতি হবে।',
      },
      'hi': {
        'today_leo':
            'आज आत्मविश्वास के साथ आगे बढ़ें। बातों में गर्मजोशी रखें, जरूरी काम शुभ समय में करें और अहंकार से निर्णय न लें।',
        'today_default':
            'आज शांत मन से आगे बढ़ने पर काम बेहतर होगा। रिश्ते, काम और धन में जल्दबाजी न करें; स्पष्ट निर्णय आपकी ताकत है।',
        'love': 'रिश्तों में कोमल शब्द और ध्यान रखें।',
        'career': 'काम में स्थिरता रखें, परिणाम मिलेगा।',
        'health': 'ऊर्जा को संतुलित ढंग से उपयोग करें।',
        'finance': 'खर्च से पहले जरूरत जांचें।',
        'Find another Rashi': 'किसी और की राशि जानें',
        'Name': 'नाम',
        'Birth date': 'जन्म तारीख',
        'Birth time': 'जन्म समय',
        'Birth place': 'जन्म स्थान',
        'I don\'t know': 'मुझे नहीं पता',
        'Find Rashi': 'राशि देखें',
        'Select date': 'तारीख चुनें',
        'Select time': 'समय चुनें',
        'Enter place': 'स्थान लिखें',
        'Result': 'परिणाम',
        'Calculating': 'गणना हो रही है...',
        'Birth details required': 'जन्म तारीख और स्थान जोड़ें।',
        'Rashi lookup failed': 'API से गणना नहीं हो सकी। जानकारी जांचें।',
        'Nakshatra': 'नक्षत्र',
        'Pada': 'पद',
        'weekly_title': 'साप्ताहिक राशिफल',
        'monthly_title': 'मासिक राशिफल',
        'yearly_title': 'वार्षिक राशिफल',
        'weekly_body':
            'इस सप्ताह धीरे लेकिन दृढ़ता से आगे बढ़ें। काम में जिम्मेदारी बढ़ सकती है, रिश्तों में साफ बात करने से गलतफहमी घटेगी। धन में योजना जरूरी है।',
        'monthly_body':
            'इस महीने पुराने काम पूरे करने और नई योजना बनाने का समय है। परिवार, स्वास्थ्य और धन में संतुलन रखने से प्रगति दिखेगी।',
        'yearly_body':
            'इस वर्ष धैर्य, सीखना और सही निर्णय आपकी सबसे बड़ी शक्ति रहेंगे। अवसर बढ़ेंगे, पर बड़े कदम सोच-समझकर लें।',
        'weekly_love': 'इस सप्ताह साफ बातचीत और नरम व्यवहार रिश्ते संभालेंगे।',
        'weekly_career':
            'जिम्मेदारी बढ़ सकती है; काम व्यवस्थित और दिखने वाला रखें।',
        'weekly_health': 'नींद और ऊर्जा बचाएं, ज्यादा दबाव न लें।',
        'weekly_finance': 'खर्च योजना से करें, अचानक निर्णय टालें।',
        'monthly_love': 'धैर्य, समय और साझा योजना से रिश्ते गहरे होंगे।',
        'monthly_career': 'पुराने काम पूरे करें, फिर नए अवसर साफ दिखेंगे।',
        'monthly_health': 'अचानक बदलाव नहीं, नियमित दिनचर्या लाभ देगी।',
        'monthly_finance': 'बचत, सब्सक्रिप्शन और बड़े खर्च फिर से जांचें।',
        'yearly_love': 'इस वर्ष परिपक्व निर्णय और भावनात्मक स्थिरता फल देगी।',
        'yearly_career': 'सीखना, नेतृत्व और लगातार मेहनत बड़े अवसर खोलेगी।',
        'yearly_health': 'छोटी लेकिन नियमित आदतें सबसे ज्यादा असर देंगी।',
        'yearly_finance': 'जोखिम से बचें, लंबी योजना से मजबूत वृद्धि होगी।',
      },
    };
    return copy[language]?[key] ??
        copy['en']?[key] ??
        AppLocalizations.tr(key, language);
  }

  static String today(DailyHoroscope horoscope, String language) {
    if (horoscope.sign.name == 'Leo') {
      return text('today_leo', language);
    }
    return text('today_default', language);
  }

  static String periodTitle(String period, String language) {
    return text('${period}_title', language);
  }

  static String periodBody({
    required String sign,
    required String period,
    required String language,
  }) {
    return text('${period}_body', language);
  }

  static String topic({
    required String period,
    required String topic,
    required String language,
    String? fallback,
  }) {
    if (period == 'today') return text(topic, language);
    final key = '${period}_$topic';
    final localized = text(key, language);
    if (localized != key) return localized;
    return fallback ?? localized;
  }
}

class _BirthChartCard extends ConsumerWidget {
  final String language;

  const _BirthChartCard({required this.language});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surfaceLight.withValues(alpha: 0.88),
              AppColors.background.withValues(alpha: 0.74),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.32),
                    ),
                  ),
                  child: const Icon(
                    Icons.donut_large_rounded,
                    color: AppColors.gold,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.tr('Birth Chart', language),
                        style: AppTextStyles.body(
                          color: AppColors.onBackground,
                        ).copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppLocalizations.tr(
                          'Based on your birth details',
                          language,
                        ),
                        style: AppTextStyles.caption(color: AppColors.subtitle),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<String>(
              future: FreeAstrologyApiService.instance.fetchNatalChartSvg(
                profile,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const SizedBox(
                    height: 286,
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.gold),
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.trim().isEmpty) {
                  return _BirthChartFallback(language: language);
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 286,
                    width: double.infinity,
                    color: const Color(0xFF0B0710),
                    child: SvgPicture.string(
                      snapshot.data!,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BirthChartFallback extends StatelessWidget {
  final String language;

  const _BirthChartFallback({required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.44),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.18)),
      ),
      child: Text(
        AppLocalizations.tr('Birth chart is not available right now', language),
        textAlign: TextAlign.center,
        style: AppTextStyles.bodySmall(color: AppColors.onSurface),
      ),
    );
  }
}

class _OtherRashiFinder extends ConsumerStatefulWidget {
  final String language;

  const _OtherRashiFinder({required this.language});

  @override
  ConsumerState<_OtherRashiFinder> createState() => _OtherRashiFinderState();
}

class _OtherRashiFinderState extends ConsumerState<_OtherRashiFinder> {
  final _nameController = TextEditingController();
  final _placeController = TextEditingController();
  final _placeFocusNode = FocusNode();
  Timer? _placeSearchDebounce;
  List<_FinderPlaceSuggestion> _placeSuggestions = const [];
  DateTime? _dob;
  TimeOfDay? _time;
  bool _unknownTime = false;
  RashiCalculationResult? _result;
  bool _loading = false;
  bool _isSearchingPlaces = false;
  String? _error;

  static const _popularCities = [
    'Kolkata, West Bengal',
    'Mumbai, Maharashtra',
    'Delhi, India',
    'Bengaluru, Karnataka',
    'Chennai, Tamil Nadu',
  ];

  @override
  void dispose() {
    _placeSearchDebounce?.cancel();
    _placeFocusNode.dispose();
    _nameController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = widget.language;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surfaceLight.withValues(alpha: 0.84),
              AppColors.purpleMid.withValues(alpha: 0.42),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _NativeHoroscopeCopy.text('Find another Rashi', language),
              style: AppTextStyles.body(
                color: AppColors.onBackground,
              ).copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            _FinderInput(
              controller: _nameController,
              label: _NativeHoroscopeCopy.text('Name', language),
              icon: Icons.person_rounded,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _FinderAction(
                    icon: Icons.calendar_month_rounded,
                    label: _dob == null
                        ? _NativeHoroscopeCopy.text('Birth date', language)
                        : MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(_dob!),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _FinderAction(
                    icon: Icons.schedule_rounded,
                    label: _unknownTime
                        ? _NativeHoroscopeCopy.text('I don\'t know', language)
                        : _time?.format(context) ??
                              _NativeHoroscopeCopy.text('Birth time', language),
                    onTap: _unknownTime ? null : _pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => setState(() => _unknownTime = !_unknownTime),
              child: Row(
                children: [
                  Icon(
                    _unknownTime
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: AppColors.gold,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _NativeHoroscopeCopy.text('I don\'t know', language),
                    style: AppTextStyles.caption(color: AppColors.onSurface),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _FinderInput(
              controller: _placeController,
              focusNode: _placeFocusNode,
              label: _NativeHoroscopeCopy.text('Birth place', language),
              icon: Icons.location_on_rounded,
              onChanged: _onPlaceQueryChanged,
            ),
            if (_placeFocusNode.hasFocus) ...[
              const SizedBox(height: 8),
              _FinderPlaceSuggestionPopup(
                searching: _isSearchingPlaces,
                suggestions: _placeSuggestions,
                fallbackCities: _popularCities,
                query: _placeController.text.trim(),
                onSelected: (place) {
                  setState(() {
                    _placeController.text = place;
                    _placeController.selection = TextSelection.collapsed(
                      offset: place.length,
                    );
                    _placeSuggestions = const [];
                  });
                  _placeFocusNode.unfocus();
                },
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _calculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  _loading
                      ? _NativeHoroscopeCopy.text('Calculating', language)
                      : _NativeHoroscopeCopy.text('Find Rashi', language),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: AppTextStyles.caption(color: AppColors.rose),
              ),
            ],
            if (_result != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.38),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        _result!.sign.iconAsset,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_NativeHoroscopeCopy.text('Result', language)}: ${AppLocalizations.zodiac(_result!.sign.name, language)}',
                            style: AppTextStyles.body(
                              color: AppColors.onBackground,
                            ).copyWith(fontWeight: FontWeight.w900),
                          ),
                          if (_result!.nakshatra != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              '${_NativeHoroscopeCopy.text('Nakshatra', language)}: ${_result!.nakshatra}${_result!.pada == null ? '' : ' • ${_NativeHoroscopeCopy.text('Pada', language)} ${_result!.pada}'}',
                              style: AppTextStyles.caption(
                                color: AppColors.onSurface,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 6, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _onPlaceQueryChanged(String value) {
    final query = value.trim();
    setState(() {
      _isSearchingPlaces = query.length >= 3;
      if (query.length < 3) _placeSuggestions = const [];
    });
    _placeSearchDebounce?.cancel();
    if (query.length < 3) return;
    _placeSearchDebounce = Timer(
      const Duration(milliseconds: 450),
      () => _searchPlaces(query),
    );
  }

  Future<void> _searchPlaces(String query) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': query,
      'format': 'jsonv2',
      'addressdetails': '1',
      'limit': '6',
      'countrycodes': 'in',
    });
    try {
      final response = await http.get(
        uri,
        headers: const {
          'User-Agent': 'RashiOm/1.0 (location search for birth place)',
          'Accept': 'application/json',
        },
      );
      if (!mounted) return;
      if (response.statusCode != 200) {
        setState(() => _isSearchingPlaces = false);
        return;
      }
      final data = jsonDecode(response.body) as List<dynamic>;
      setState(() {
        _placeSuggestions = data
            .whereType<Map<String, dynamic>>()
            .map(_FinderPlaceSuggestion.fromJson)
            .where((place) => place.title.isNotEmpty)
            .toList();
        _isSearchingPlaces = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isSearchingPlaces = false);
    }
  }

  Future<void> _calculate() async {
    final language = widget.language;
    if (_dob == null || _placeController.text.trim().isEmpty) {
      setState(() {
        _error = _NativeHoroscopeCopy.text('Birth details required', language);
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AdService.instance.showFindRashiInterstitial(
        onComplete: () async {},
      );
      final result = await FreeAstrologyApiService.instance
          .fetchMoonRashiFromFreeAstroApi(
            dateOfBirth: _dob!,
            timeOfBirth: _unknownTime ? null : _time,
            birthTimeUnknown: _unknownTime || _time == null,
            placeOfBirth: _placeController.text.trim(),
          );
      if (mounted) setState(() => _result = result);
    } catch (_) {
      if (mounted) {
        final result = RashiCalculator.calculateMoonRashi(
          dateOfBirth: _dob!,
          timeOfBirth: _unknownTime ? null : _time,
          birthTimeUnknown: _unknownTime || _time == null,
          placeOfBirth: _placeController.text.trim(),
        );
        setState(() {
          _result = result;
          _error = null;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}

class _FinderInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final IconData icon;
  final ValueChanged<String>? onChanged;

  const _FinderInput({
    required this.controller,
    this.focusNode,
    required this.label,
    required this.icon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      style: AppTextStyles.bodySmall(color: AppColors.onBackground),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.gold, size: 19),
        labelText: label,
        labelStyle: AppTextStyles.caption(color: AppColors.onSurface),
        filled: true,
        fillColor: AppColors.background.withValues(alpha: 0.30),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.55)),
        ),
      ),
    );
  }
}

class _FinderPlaceSuggestion {
  final String title;
  final String label;

  const _FinderPlaceSuggestion({required this.title, required this.label});

  factory _FinderPlaceSuggestion.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>?;
    final city =
        address?['city'] ??
        address?['town'] ??
        address?['village'] ??
        address?['municipality'] ??
        address?['county'] ??
        json['name'];
    final state = address?['state'];
    final country = address?['country'];
    final parts = [city, state, country]
        .whereType<Object>()
        .map((item) => item.toString())
        .where((item) => item.trim().isNotEmpty)
        .toList();
    final label = parts.isEmpty
        ? json['display_name']?.toString() ?? ''
        : parts.join(', ');
    return _FinderPlaceSuggestion(
      title: city?.toString() ?? label,
      label: label,
    );
  }
}

class _FinderPlaceSuggestionPopup extends StatelessWidget {
  final bool searching;
  final List<_FinderPlaceSuggestion> suggestions;
  final List<String> fallbackCities;
  final String query;
  final ValueChanged<String> onSelected;

  const _FinderPlaceSuggestionPopup({
    required this.searching,
    required this.suggestions,
    required this.fallbackCities,
    required this.query,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final hasQuery = query.length >= 3;
    final values = suggestions.isNotEmpty
        ? suggestions.map((place) => place.label).toList()
        : hasQuery
        ? const <String>[]
        : fallbackCities;
    return Material(
      color: Colors.transparent,
      elevation: 18,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 236),
        decoration: BoxDecoration(
          color: const Color(0xF20B1230),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          boxShadow: const [
            BoxShadow(
              color: Color(0xAA05051A),
              blurRadius: 24,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: searching
            ? const Padding(
                padding: EdgeInsets.all(18),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                ),
              )
            : values.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Text(
                  'No matching city found',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.subtitle,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: values.length,
                itemBuilder: (context, index) => _FinderCityTile(
                  city: values[index],
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    onSelected(values[index]);
                  },
                ),
              ),
      ),
    );
  }
}

class _FinderCityTile extends StatelessWidget {
  final String city;
  final VoidCallback onTap;

  const _FinderCityTile({required this.city, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: Color(0xFFF59E0B),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                city,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinderAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _FinderAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.30),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.18)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.gold, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(
                  color: AppColors.onBackground,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainPrediction extends StatelessWidget {
  final DailyHoroscope horoscope;
  final String language;

  const _MainPrediction({required this.horoscope, required this.language});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: PurpleCosmicPanel(
        height: 230,
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Positioned(
              right: -22,
              top: -18,
              child: Icon(
                Icons.wb_sunny_rounded,
                color: AppColors.gold.withValues(alpha: 0.16),
                size: 132,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        horoscope.sign.iconAsset,
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppLocalizations.tr('Today Insights', language),
                        style: AppTextStyles.heading2(color: Colors.white),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.tr(horoscope.mood, language),
                        style: AppTextStyles.caption(
                          color: AppColors.gold,
                        ).copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _NativeHoroscopeCopy.today(horoscope, language),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall(
                    color: Colors.white,
                  ).copyWith(height: 1.42),
                ),
                const Spacer(),
                Row(
                  children: [
                    _SignalChip(
                      icon: Icons.filter_1_rounded,
                      label: '${horoscope.luckyNumber}',
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 8),
                    _SignalChip(
                      icon: Icons.palette_rounded,
                      label: AppLocalizations.tr(
                        horoscope.luckyColor,
                        language,
                      ),
                      color: AppColors.saffron,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SignalChip(
                        icon: Icons.schedule_rounded,
                        label: horoscope.luckyTime,
                        color: AppColors.royalBlue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SignalChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SignalChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(
                color: Colors.white,
              ).copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicRows extends StatelessWidget {
  final DailyHoroscope horoscope;
  final PeriodHoroscope periodHoroscope;
  final int tabIndex;
  final String language;

  const _TopicRows({
    required this.horoscope,
    required this.periodHoroscope,
    required this.tabIndex,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final period = switch (tabIndex) {
      1 => 'weekly',
      2 => 'monthly',
      3 => 'yearly',
      _ => 'today',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.18,
        children: [
          _TopicTile(
            icon: Icons.favorite_rounded,
            color: AppColors.rose,
            title: AppLocalizations.tr('Love', language),
            subtitle: _NativeHoroscopeCopy.topic(
              period: period,
              topic: 'love',
              language: language,
              fallback: periodHoroscope.lovePrediction,
            ),
          ),
          _TopicTile(
            icon: Icons.work_rounded,
            color: AppColors.primary,
            title: AppLocalizations.tr('Career', language),
            subtitle: _NativeHoroscopeCopy.topic(
              period: period,
              topic: 'career',
              language: language,
              fallback: periodHoroscope.careerPrediction,
            ),
          ),
          _TopicTile(
            icon: Icons.health_and_safety_rounded,
            color: AppColors.mint,
            title: AppLocalizations.tr('Health', language),
            subtitle: _NativeHoroscopeCopy.topic(
              period: period,
              topic: 'health',
              language: language,
              fallback: periodHoroscope.healthPrediction,
            ),
          ),
          _TopicTile(
            icon: Icons.account_balance_wallet_rounded,
            color: AppColors.gold,
            title: AppLocalizations.tr('Finance', language),
            subtitle: _NativeHoroscopeCopy.topic(
              period: period,
              topic: 'finance',
              language: language,
              fallback: periodHoroscope.financePrediction,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _TopicTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.24), AppColors.glassBackground],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -14,
            child: Icon(icon, color: color.withValues(alpha: 0.13), size: 76),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.28)),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const Spacer(),
              Text(
                title,
                style: AppTextStyles.body(
                  color: AppColors.onBackground,
                ).copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(color: AppColors.onSurface),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
