import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_art.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../horoscope/data/models/zodiac_sign.dart';
import '../../horoscope/data/zodiac_signs.dart';
import '../../matchmaking/data/models/compatibility.dart';
import '../../matchmaking/data/mock/compatibility_matrix.dart';
import '../../profile/providers/profile_providers.dart';

class MatchmakingScreen extends ConsumerStatefulWidget {
  const MatchmakingScreen({super.key});

  @override
  ConsumerState<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

class _MatchmakingScreenState extends ConsumerState<MatchmakingScreen> {
  final _yourName = TextEditingController();
  final _partnerName = TextEditingController();
  String _yourGender = 'Male';
  String _partnerGender = 'Female';
  ZodiacSign _yourSign = zodiacSigns[4];
  ZodiacSign _partnerSign = zodiacSigns[6];
  Compatibility? _compatibility;
  bool _loading = false;
  bool _earningCoin = false;
  int _coins = 3;
  String? _error;
  String _matchStatus = 'Calculating compatibility';

  static const _coinPrefsKey = 'match_coins';
  static const _matchInterstitialAdUnitId =
      'ca-app-pub-8613163122451305/4492216256';
  static const _rewardedCoinAdUnitId = 'ca-app-pub-8613163122451305/7932612285';

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _yourName.text = profile.name.isEmpty ? 'You' : profile.name;
    _yourGender = profile.gender.isEmpty
        ? 'Male'
        : _normalizeGender(profile.gender);
    _yourSign = profile.zodiacSign;
    _partnerName.text = 'Partner';
    _loadCoins();
  }

  @override
  void dispose() {
    _yourName.dispose();
    _partnerName.dispose();
    super.dispose();
  }

  Future<void> _loadCoins() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(_coinPrefsKey);
    if (!mounted) return;
    setState(() => _coins = value ?? 3);
    if (value == null) {
      await prefs.setInt(_coinPrefsKey, 3);
    }
  }

  Future<void> _saveCoins(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_coinPrefsKey, value);
  }

  Future<void> _startMatchRequest() async {
    if (_loading) return;
    if (_coins <= 0) {
      setState(() {
        _error = _t('Coins finished. Watch one ad to unlock another match.');
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _matchStatus = 'Processing your match';
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await _showMatchInterstitial();
    if (!mounted) return;
    await _calculate();
  }

  Future<void> _calculate() async {
    setState(() {
      _loading = true;
      _error = null;
      _matchStatus = 'Calculating compatibility';
    });
    Compatibility result;
    try {
      result = await FreeAstrologyApiService.instance.fetchRashiCompatibility(
        person1Sign: _yourSign,
        person2Sign: _partnerSign,
        person1Name: _yourName.text,
        person2Name: _partnerName.text,
      );
    } catch (_) {
      result = getCompatibility(_yourSign, _partnerSign);
    }
    if (!mounted) return;
    final nextCoins = (_coins - 1).clamp(0, 999);
    await _saveCoins(nextCoins);
    if (!mounted) return;
    setState(() {
      _coins = nextCoins;
      _compatibility = result;
      _loading = false;
    });
  }

  Future<void> _showMatchInterstitial() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }

    final completer = Completer<void>();
    await InterstitialAd.load(
      adUnitId: _matchInterstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
            },
          );
          unawaited(ad.show());
        },
        onAdFailedToLoad: (error) {
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );
    await completer.future.timeout(
      const Duration(seconds: 12),
      onTimeout: () {},
    );
  }

  Future<void> _earnCoin() async {
    if (_earningCoin) return;
    setState(() {
      _earningCoin = true;
      _error = null;
    });

    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      await _addRewardCoin();
      if (mounted) setState(() => _earningCoin = false);
      return;
    }

    var rewarded = false;
    final completer = Completer<void>();
    await RewardedAd.load(
      adUnitId: _rewardedCoinAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
            },
          );
          ad.show(
            onUserEarnedReward: (ad, reward) {
              rewarded = true;
            },
          );
        },
        onAdFailedToLoad: (error) {
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );
    await completer.future.timeout(
      const Duration(seconds: 45),
      onTimeout: () {},
    );
    if (rewarded) {
      await _addRewardCoin();
    } else if (mounted) {
      setState(() => _error = _t('Reward not completed. Coin not added.'));
    }
    if (mounted) setState(() => _earningCoin = false);
  }

  Future<void> _addRewardCoin() async {
    final nextCoins = (_coins + 1).clamp(0, 999);
    await _saveCoins(nextCoins);
    if (!mounted) return;
    setState(() {
      _coins = nextCoins;
      _error = null;
    });
  }

  String get _language => ref.watch(profileProvider).language;
  String _t(String text) => AppLocalizations.tr(text, _language);
  String _z(String name) => AppLocalizations.zodiac(name, _language);

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppLocalizations.fontFamilyFor(_language);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: DefaultTextStyle.merge(
        style: TextStyle(fontFamily: fontFamily),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF08051E), Color(0xFF120A32), Color(0xFF24104F)],
            ),
          ),
          child: SafeArea(
            child: ListView(
              key: const PageStorageKey('matchmaking_screen_v4'),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                _Header(
                  title: _t('Compatibility'),
                  coins: _coins,
                  coinLabel: _t('Coins'),
                  earnLabel: _t('Earn'),
                  earning: _earningCoin,
                  onEarn: _earnCoin,
                ),
                const SizedBox(height: 12),
                _PeopleForm(
                  yourName: _yourName,
                  partnerName: _partnerName,
                  yourGender: _yourGender,
                  partnerGender: _partnerGender,
                  yourSign: _yourSign,
                  partnerSign: _partnerSign,
                  language: _language,
                  onYourGender: (value) => setState(() => _yourGender = value),
                  onPartnerGender: (value) =>
                      setState(() => _partnerGender = value),
                  onYourSign: (value) => setState(() => _yourSign = value),
                  onPartnerSign: (value) =>
                      setState(() => _partnerSign = value),
                  tr: _t,
                ),
                const SizedBox(height: 14),
                _CalculateButton(
                  loading: _loading,
                  label: _coins <= 0
                      ? _t('Watch ad +1 coin')
                      : '${_t('Calculate')} • 1 ${_t('Coin')}',
                  onTap: _coins <= 0 ? _earnCoin : _startMatchRequest,
                ),
                const SizedBox(height: 16),
                if (_error != null) _ErrorCard(text: _error!),
                if (_loading && _compatibility == null)
                  _LoadingCard(text: _t(_matchStatus)),
                if (_compatibility != null) ...[
                  _PairHeader(
                    compatibility: _compatibility!,
                    yourCaption: _t('You'),
                    partnerCaption: _t('Partner'),
                    language: _language,
                  ),
                  const SizedBox(height: 12),
                  _ScoreCard(
                    compatibility: _compatibility!,
                    label: _t('Compatibility Score'),
                    language: _language,
                  ),
                  const SizedBox(height: 12),
                  const RashiOmNativeAd(height: 132),
                  const SizedBox(height: 12),
                  _Breakdown(compatibility: _compatibility!, tr: _t),
                  const SizedBox(height: 12),
                  _Summary(
                    compatibility: _compatibility!,
                    text: _summaryText(_compatibility!),
                    title: _t('Summary'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _summaryText(Compatibility compatibility) {
    final s1 = _z(compatibility.sign1.name);
    final s2 = _z(compatibility.sign2.name);
    if (_language == 'bn') {
      if (compatibility.overallScore >= 65) {
        return '$s1-$s2: বোঝাপড়া ভালো, ধৈর্য ও পরিষ্কার কথায় সম্পর্ক এগোবে।';
      }
      if (compatibility.overallScore >= 45) {
        return '$s1-$s2: সম্ভাবনা আছে, মতের অমিল হলে শান্তভাবে কথা বলুন।';
      }
      return '$s1-$s2: কিছু সতর্কতা আছে, বড় সিদ্ধান্তের আগে বিস্তারিত মিলান করুন।';
    }
    if (_language == 'hi' || _language == 'mr') {
      if (compatibility.overallScore >= 65) {
        return '$s1-$s2: समझ अच्छी है, धैर्य और साफ बातचीत से रिश्ता आगे बढ़ेगा।';
      }
      if (compatibility.overallScore >= 45) {
        return '$s1-$s2: संभावना है, मतभेद में शांत बातचीत जरूरी रहेगी।';
      }
      return '$s1-$s2: कुछ सावधानियां हैं, बड़े निर्णय से पहले विस्तृत मिलान करें।';
    }
    if (compatibility.overallScore >= 65) {
      return '$s1-$s2: supportive match. Clear, patient communication will help.';
    }
    if (compatibility.overallScore >= 45) {
      return '$s1-$s2: workable chemistry, but handle differences calmly.';
    }
    return '$s1-$s2: needs extra care before any serious decision.';
  }

  static String _normalizeGender(String value) {
    final lower = value.toLowerCase();
    if (lower.contains('female') || lower.contains('woman')) return 'Female';
    if (lower.contains('other')) return 'Other';
    return 'Male';
  }
}

class _Header extends StatelessWidget {
  final String title;
  final int coins;
  final String coinLabel;
  final String earnLabel;
  final bool earning;
  final VoidCallback onEarn;

  const _Header({
    required this.title,
    required this.coins,
    required this.coinLabel,
    required this.earnLabel,
    required this.earning,
    required this.onEarn,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(
            Icons.chevron_left_rounded,
            color: AppColors.cream,
            size: 30,
          ),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading2(
              color: AppColors.cream,
            ).copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        _CoinPill(
          coins: coins,
          coinLabel: coinLabel,
          earnLabel: earnLabel,
          earning: earning,
          onEarn: onEarn,
        ),
      ],
    );
  }
}

class _CoinPill extends StatelessWidget {
  final int coins;
  final String coinLabel;
  final String earnLabel;
  final bool earning;
  final VoidCallback onEarn;

  const _CoinPill({
    required this.coins,
    required this.coinLabel,
    required this.earnLabel,
    required this.earning,
    required this.onEarn,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: earning ? null : onEarn,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.46)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.monetization_on_rounded,
              color: AppColors.gold,
              size: 17,
            ),
            const SizedBox(width: 5),
            Text(
              '$coins',
              style: AppTextStyles.bodySmall(
                color: AppColors.cream,
              ).copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(width: 4),
            Text(
              coins <= 0 ? earnLabel : coinLabel,
              style: AppTextStyles.caption(
                color: AppColors.gold,
              ).copyWith(fontWeight: FontWeight.w800),
            ),
            if (earning) ...[
              const SizedBox(width: 6),
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.gold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PeopleForm extends StatefulWidget {
  final TextEditingController yourName;
  final TextEditingController partnerName;
  final String yourGender;
  final String partnerGender;
  final ZodiacSign yourSign;
  final ZodiacSign partnerSign;
  final String language;
  final ValueChanged<String> onYourGender;
  final ValueChanged<String> onPartnerGender;
  final ValueChanged<ZodiacSign> onYourSign;
  final ValueChanged<ZodiacSign> onPartnerSign;
  final String Function(String) tr;

  const _PeopleForm({
    required this.yourName,
    required this.partnerName,
    required this.yourGender,
    required this.partnerGender,
    required this.yourSign,
    required this.partnerSign,
    required this.language,
    required this.onYourGender,
    required this.onPartnerGender,
    required this.onYourSign,
    required this.onPartnerSign,
    required this.tr,
  });

  @override
  State<_PeopleForm> createState() => _PeopleFormState();
}

class _PeopleFormState extends State<_PeopleForm> {
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.yourName.addListener(_refreshTabs);
    widget.partnerName.addListener(_refreshTabs);
  }

  @override
  void dispose() {
    widget.yourName.removeListener(_refreshTabs);
    widget.partnerName.removeListener(_refreshTabs);
    super.dispose();
  }

  void _refreshTabs() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _PersonTab(
                  selected: _activeIndex == 0,
                  title: widget.tr('You'),
                  name: widget.yourName.text,
                  gender: widget.yourGender,
                  sign: widget.yourSign,
                  language: widget.language,
                  onTap: () => setState(() => _activeIndex = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PersonTab(
                  selected: _activeIndex == 1,
                  title: widget.tr('Partner'),
                  name: widget.partnerName.text,
                  gender: widget.partnerGender,
                  sign: widget.partnerSign,
                  language: widget.language,
                  onTap: () => setState(() => _activeIndex = 1),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const RashiOmNativeAd(height: 132),
        const SizedBox(height: 10),
        _ActivePersonEditor(
          nameController: _activeIndex == 0
              ? widget.yourName
              : widget.partnerName,
          gender: _activeIndex == 0 ? widget.yourGender : widget.partnerGender,
          sign: _activeIndex == 0 ? widget.yourSign : widget.partnerSign,
          language: widget.language,
          onGender: _activeIndex == 0
              ? widget.onYourGender
              : widget.onPartnerGender,
          onSign: _activeIndex == 0 ? widget.onYourSign : widget.onPartnerSign,
          tr: widget.tr,
        ),
      ],
    );
  }
}

class _PersonTab extends StatelessWidget {
  final bool selected;
  final String title;
  final String name;
  final String gender;
  final ZodiacSign sign;
  final String language;
  final VoidCallback onTap;

  const _PersonTab({
    required this.selected,
    required this.title,
    required this.name,
    required this.gender,
    required this.sign,
    required this.language,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 82,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold.withValues(alpha: 0.16)
              : AppColors.purpleDeep.withValues(alpha: 0.56),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.gold.withValues(alpha: 0.68)
                : AppColors.gold.withValues(alpha: 0.16),
          ),
        ),
        child: Row(
          children: [
            _ZodiacAvatar(sign: sign, size: 42),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(
                      color: selected ? AppColors.gold : AppColors.subtitle,
                    ).copyWith(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    name.trim().isEmpty ? title : name.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall(
                      color: AppColors.cream,
                    ).copyWith(fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${AppLocalizations.zodiac(sign.name, language)} • $gender',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(
                      color: AppColors.champagne.withValues(alpha: 0.82),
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

class _ActivePersonEditor extends StatelessWidget {
  final TextEditingController nameController;
  final String gender;
  final ZodiacSign sign;
  final String language;
  final ValueChanged<String> onGender;
  final ValueChanged<ZodiacSign> onSign;
  final String Function(String) tr;

  const _ActivePersonEditor({
    required this.nameController,
    required this.gender,
    required this.sign,
    required this.language,
    required this.onGender,
    required this.onSign,
    required this.tr,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TextField(controller: nameController, label: tr('Name')),
          const SizedBox(height: 8),
          _GenderSelector(
            label: tr('Gender'),
            value: gender,
            tr: tr,
            onChanged: onGender,
          ),
          const SizedBox(height: 8),
          _RashiSelector(
            label: tr('Rashi'),
            value: sign,
            language: language,
            onChanged: onSign,
          ),
        ],
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const _TextField({required this.controller, required this.label});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: AppTextStyles.body(color: AppColors.cream),
      decoration: _inputDecoration(label),
    );
  }
}

class _GenderSelector extends StatelessWidget {
  final String label;
  final String value;
  final String Function(String) tr;
  final ValueChanged<String> onChanged;

  const _GenderSelector({
    required this.label,
    required this.value,
    required this.tr,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const values = ['Male', 'Female', 'Other'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption(color: AppColors.subtitle)),
        const SizedBox(height: 7),
        Row(
          children: [
            for (final item in values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _ChoicePill(
                    label: tr(item),
                    selected: value == item,
                    onTap: () => onChanged(item),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _RashiSelector extends StatelessWidget {
  final String label;
  final ZodiacSign value;
  final String language;
  final ValueChanged<ZodiacSign> onChanged;

  const _RashiSelector({
    required this.label,
    required this.value,
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption(color: AppColors.subtitle)),
        const SizedBox(height: 8),
        SizedBox(
          height: 62,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: zodiacSigns.length,
            separatorBuilder: (context, index) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final sign = zodiacSigns[index];
              final selected = value.name == sign.name;
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onChanged(sign),
                child: Container(
                  width: 64,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.gold.withValues(alpha: 0.18)
                        : AppColors.purpleDeep.withValues(alpha: 0.58),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected
                          ? AppColors.gold.withValues(alpha: 0.72)
                          : AppColors.gold.withValues(alpha: 0.20),
                    ),
                  ),
                  child: Column(
                    children: [
                      _ZodiacAvatar(sign: sign, size: 30),
                      const SizedBox(height: 3),
                      Text(
                        AppLocalizations.zodiac(sign.name, language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption(
                          color: selected ? AppColors.gold : AppColors.cream,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold.withValues(alpha: 0.20)
              : AppColors.purpleDeep.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.gold.withValues(alpha: 0.72)
                : AppColors.gold.withValues(alpha: 0.22),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption(
            color: selected ? AppColors.gold : AppColors.cream,
          ).copyWith(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final String text;

  const _LoadingCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.26)),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.3,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(width: 12),
          Text(text, style: AppTextStyles.bodySmall(color: AppColors.cream)),
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration(String label) {
  return InputDecoration(
    labelText: label,
    labelStyle: AppTextStyles.caption(color: AppColors.subtitle),
    filled: true,
    fillColor: AppColors.purpleDeep.withValues(alpha: 0.55),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.24)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.24)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.72)),
    ),
  );
}

class _CalculateButton extends StatelessWidget {
  final bool loading;
  final String label;
  final VoidCallback onTap;

  const _CalculateButton({
    required this.loading,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.purpleDeep,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.purpleDeep,
                ),
              )
            : Text(label, style: AppTextStyles.button()),
      ),
    );
  }
}

class _PairHeader extends StatelessWidget {
  final Compatibility compatibility;
  final String yourCaption;
  final String partnerCaption;
  final String language;

  const _PairHeader({
    required this.compatibility,
    required this.yourCaption,
    required this.partnerCaption,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return PurpleCosmicPanel(
      height: 134,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: _SignColumn(
              sign: compatibility.sign1,
              caption: yourCaption,
              language: language,
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.rose.withValues(alpha: 0.16),
              border: Border.all(color: AppColors.rose.withValues(alpha: 0.42)),
            ),
            child: const Icon(Icons.favorite_rounded, color: AppColors.rose),
          ),
          Expanded(
            child: _SignColumn(
              sign: compatibility.sign2,
              caption: partnerCaption,
              language: language,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignColumn extends StatelessWidget {
  final ZodiacSign sign;
  final String caption;
  final String language;

  const _SignColumn({
    required this.sign,
    required this.caption,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ZodiacAvatar(sign: sign, size: 58),
        const SizedBox(height: 7),
        Text(
          AppLocalizations.zodiac(sign.name, language),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body(
            color: AppColors.cream,
          ).copyWith(fontWeight: FontWeight.w800),
        ),
        Text(caption, style: AppTextStyles.caption(color: AppColors.subtitle)),
      ],
    );
  }
}

class _ZodiacAvatar extends StatelessWidget {
  final ZodiacSign sign;
  final double size;

  const _ZodiacAvatar({required this.sign, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.07),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.gold.withValues(alpha: 0.34),
            AppColors.purpleMid,
            AppColors.purpleDeep,
          ],
        ),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
      ),
      child: ClipOval(
        child: Image.asset(
          sign.iconAsset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              Icon(sign.elementIcon, color: AppColors.gold, size: size * 0.44),
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final Compatibility compatibility;
  final String label;
  final String language;

  const _ScoreCard({
    required this.compatibility,
    required this.label,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.36)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: compatibility.overallScore / 100,
                  strokeWidth: 8,
                  color: AppColors.gold,
                  backgroundColor: AppColors.gold.withValues(alpha: 0.16),
                ),
                Text(
                  '${compatibility.overallScore}',
                  style: AppTextStyles.heading2(
                    color: AppColors.cream,
                  ).copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.heading3(
                    color: AppColors.cream,
                  ).copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(
                  _scoreLabel(compatibility, language),
                  style: AppTextStyles.bodySmall(color: AppColors.gold),
                ),
                const SizedBox(height: 5),
                Text(
                  _matchBasis(language),
                  style: AppTextStyles.caption(color: AppColors.subtitle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _scoreLabel(Compatibility compatibility, String language) {
    if (language == 'bn') {
      if (compatibility.overallScore >= 80) return 'চমৎকার মিল';
      if (compatibility.overallScore >= 65) return 'ভালো মিল';
      if (compatibility.overallScore >= 50) return 'মাঝারি ভালো মিল';
      if (compatibility.overallScore >= 35) return 'সতর্ক মিল';
      return 'কমজোরি মিল';
    }
    if (language == 'hi' || language == 'mr') {
      if (compatibility.overallScore >= 80) return 'उत्तम मिलान';
      if (compatibility.overallScore >= 65) return 'अच्छा मिलान';
      if (compatibility.overallScore >= 50) return 'सामान्य मिलान';
      if (compatibility.overallScore >= 35) return 'सावधानी वाला मिलान';
      return 'कमजोर मिलान';
    }
    return compatibility.scoreLabel;
  }

  static String _matchBasis(String language) {
    if (language == 'bn') return 'অষ্টকূট ভিত্তিক মিলান';
    if (language == 'hi' || language == 'mr') {
      return 'अष्टकूट आधारित मिलान';
    }
    return 'Ashtakoota based matching';
  }
}

class _Breakdown extends StatelessWidget {
  final Compatibility compatibility;
  final String Function(String) tr;

  const _Breakdown({required this.compatibility, required this.tr});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.26)),
      ),
      child: Column(
        children: [
          _Meter(
            label: tr('Love'),
            value: compatibility.loveScore,
            color: AppColors.rose,
            icon: Icons.favorite_rounded,
          ),
          _Meter(
            label: tr('Friendship'),
            value: compatibility.friendshipScore,
            color: AppColors.royalBlue,
            icon: Icons.handshake_rounded,
          ),
          _Meter(
            label: tr('Marriage'),
            value: compatibility.marriageScore,
            color: AppColors.gold,
            icon: Icons.diamond_rounded,
          ),
          _Meter(
            label: tr('Communication'),
            value: compatibility.communicationScore,
            color: AppColors.mint,
            icon: Icons.chat_bubble_rounded,
          ),
          _Meter(
            label: tr('Trust'),
            value: compatibility.trustScore,
            color: AppColors.champagne,
            icon: Icons.star_rounded,
          ),
        ],
      ),
    );
  }
}

class _Meter extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const _Meter({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 9),
          SizedBox(
            width: 106,
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall(
                color: AppColors.cream,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: LinearProgressIndicator(
                minHeight: 8,
                value: value / 100,
                color: color,
                backgroundColor: color.withValues(alpha: 0.16),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 34,
            child: Text(
              '$value%',
              textAlign: TextAlign.right,
              style: AppTextStyles.caption(
                color: AppColors.champagne,
              ).copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final Compatibility compatibility;
  final String title;
  final String text;

  const _Summary({
    required this.compatibility,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.purpleMid.withValues(alpha: 0.88),
            AppColors.purpleDeep.withValues(alpha: 0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.heading3(
              color: AppColors.cream,
            ).copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(text, style: AppTextStyles.body(color: AppColors.champagne)),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String text;

  const _ErrorCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.rose.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.rose.withValues(alpha: 0.35)),
      ),
      child: Text(text, style: AppTextStyles.bodySmall(color: AppColors.cream)),
    );
  }
}
