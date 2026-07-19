import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/free_astrology_api_service.dart';
import '../../../core/services/app_review_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_art.dart';
import '../../../core/widgets/rashiom_design.dart';
import '../../horoscope/data/models/zodiac_sign.dart';
import '../../horoscope/data/zodiac_signs.dart';
import '../../horoscope/services/rashi_calculator.dart';
import '../../notifications/services/notification_service.dart';
import '../../profile/providers/profile_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const _totalPages = 11;

  final _pageController = PageController();
  final _nameController = TextEditingController();
  final _placeController = TextEditingController();
  final _placeFocusNode = FocusNode();
  final _omPlayer = AudioPlayer();
  late final AnimationController _splashRingController;

  int _page = 0;
  String _language = 'en';
  String _gender = 'Male';
  bool _showMoreLanguages = false;
  DateTime? _dateOfBirth;
  TimeOfDay? _timeOfBirth;
  bool _birthTimeUnknown = false;
  bool _birthPlaceUnknown = false;
  ZodiacSign _selectedSign = getZodiacSignByName('Leo');
  String _rashiMethod = 'Add your birth details to calculate your Rashi.';
  bool _manualRashi = false;
  bool _morningNotification = true;
  bool _festivalReminders = true;
  bool _luckyTimeAlerts = false;
  bool _weeklyReport = true;
  bool _saving = false;
  bool _isSearchingPlaces = false;
  bool _reviewRequestScheduled = false;
  Timer? _placeSearchDebounce;
  List<_PlaceSuggestion> _placeSuggestions = const [];

  final List<_LanguageOption> _priorityLanguages = const [
    _LanguageOption('en', 'English', 'English'),
    _LanguageOption('hi', 'Hindi', 'हिन्दी'),
    _LanguageOption('bn', 'Bengali', 'বাংলা'),
  ];

  final List<_LanguageOption> _moreLanguages = const [
    _LanguageOption('mr', 'Marathi', 'मराठी'),
    _LanguageOption('gu', 'Gujarati', 'ગુજરાતી'),
    _LanguageOption('ta', 'Tamil', 'தமிழ்'),
    _LanguageOption('te', 'Telugu', 'తెలుగు'),
    _LanguageOption('kn', 'Kannada', 'ಕನ್ನಡ'),
    _LanguageOption('ml', 'Malayalam', 'മലയാളം'),
    _LanguageOption('pa', 'Punjabi', 'ਪੰਜਾਬੀ'),
    _LanguageOption('or', 'Odia', 'ଓଡ଼ିଆ'),
  ];

  final List<String> _popularCities = const [
    'Kolkata, West Bengal',
    'Mumbai, Maharashtra',
    'Delhi, India',
    'Bengaluru, Karnataka',
    'Chennai, Tamil Nadu',
  ];

  String _tr(String text) => AppLocalizations.tr(text, _language);

  @override
  void initState() {
    super.initState();
    _splashRingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _placeFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
    _omPlayer.setReleaseMode(ReleaseMode.loop);
    WidgetsBinding.instance.addPostFrameCallback((_) => _playOmAudio());
  }

  @override
  void dispose() {
    _omPlayer.dispose();
    _splashRingController.dispose();
    _pageController.dispose();
    _nameController.dispose();
    _placeController.dispose();
    _placeFocusNode.dispose();
    _placeSearchDebounce?.cancel();
    super.dispose();
  }

  Future<void> _playOmAudio() async {
    if (!mounted || _page != 0) return;
    try {
      await _omPlayer.stop();
      await _omPlayer.play(AssetSource('oom.mp3'));
    } catch (_) {
      // Audio should never block onboarding if the device refuses playback.
    }
  }

  Future<void> _stopOmAudio() async {
    try {
      await _omPlayer.stop();
    } catch (_) {}
  }

  void _onPlaceQueryChanged(String value) {
    setState(() {
      _manualRashi = false;
      _isSearchingPlaces = value.trim().length >= 3;
      if (value.trim().length < 3) _placeSuggestions = const [];
    });
    _placeSearchDebounce?.cancel();
    if (value.trim().length < 3) return;
    _placeSearchDebounce = Timer(
      const Duration(milliseconds: 450),
      () => _searchPlaces(value.trim()),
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
            .map(_PlaceSuggestion.fromJson)
            .where((place) => place.title.isNotEmpty)
            .toList();
        _isSearchingPlaces = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSearchingPlaces = false);
    }
  }

  Future<void> _next() async {
    if (!_validateCurrentPage()) return;
    _dismissKeyboard();
    if (_page == 7 && !await _recalculateRashi()) return;
    if (_page == 9) {
      await NotificationService().requestPermissions();
    }
    if (_page == _totalPages - 1) {
      setState(() => _saving = true);
      await _finish();
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_placeFocusNode.hasFocus) _placeFocusNode.unfocus();
  }

  Future<void> _previousPage() async {
    _dismissKeyboard();
    if (_page <= 0) return;
    await _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _handleBackPressed() async {
    if (_page > 0) {
      await _previousPage();
    }
  }

  bool _validateCurrentPage() {
    if (_page == 4 && _nameController.text.trim().isEmpty) {
      _showMessage('Please enter your full name.');
      return false;
    }
    if (_page == 5 && _dateOfBirth == null) {
      _showMessage('Please choose your date of birth.');
      return false;
    }
    if (_page == 6 && !_birthTimeUnknown && _timeOfBirth == null) {
      _showMessage('Please choose your birth time or select unknown.');
      return false;
    }
    return true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _tr(message),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF312E81),
      ),
    );
  }

  Future<void> _finish() async {
    if (_dateOfBirth == null) return;
    await ref
        .read(profileProvider.notifier)
        .completeOnboarding(
          language: _language,
          name: _nameController.text.trim(),
          gender: _gender,
          dateOfBirth: _dateOfBirth!,
          timeOfBirth: _birthTimeUnknown ? null : _timeOfBirth,
          birthTimeUnknown: _birthTimeUnknown,
          placeOfBirth: _birthPlaceUnknown
              ? 'Unknown'
              : _placeController.text.trim(),
          zodiacSignName: _selectedSign.name,
          morningNotification: _morningNotification,
          festivalAlerts: _festivalReminders,
          luckyTimeReminder: _luckyTimeAlerts,
          eveningNotification: _weeklyReport,
        );
    if (mounted) setState(() => _saving = false);
  }

  Future<bool> _recalculateRashi() async {
    if (_manualRashi || _dateOfBirth == null) return true;
    if (_birthPlaceUnknown) {
      setState(() {
        _rashiMethod = 'Selected manually. You can update it anytime.';
      });
      return true;
    }
    try {
      final result = await FreeAstrologyApiService.instance
          .fetchMoonRashiFromFreeAstroApi(
            dateOfBirth: _dateOfBirth!,
            timeOfBirth: _birthTimeUnknown ? null : _timeOfBirth,
            birthTimeUnknown: _birthTimeUnknown,
            placeOfBirth: _birthPlaceUnknown
                ? 'Unknown'
                : _placeController.text.trim(),
          );
      if (!mounted) return false;
      setState(() {
        _selectedSign = result.sign;
        final nakshatra = result.nakshatra == null
            ? ''
            : ' Nakshatra: ${result.nakshatra}${result.pada == null ? '' : ' Pada ${result.pada}'}.';
        _rashiMethod = 'Your Rashi is ready.$nakshatra';
      });
      return true;
    } catch (_) {
      final result = RashiCalculator.verifiedMoonRashiOrNull(
        dateOfBirth: _dateOfBirth!,
        timeOfBirth: _birthTimeUnknown ? null : _timeOfBirth,
        birthTimeUnknown: _birthTimeUnknown,
        placeOfBirth: _birthPlaceUnknown
            ? 'Unknown'
            : _placeController.text.trim(),
      );
      if (!mounted) return false;
      if (result == null) {
        _showMessage('Verified Rashi needs internet/API. Please try again.');
        return false;
      }
      setState(() {
        _selectedSign = result.sign;
        final nakshatra = result.nakshatra == null
            ? ''
            : ' Nakshatra: ${result.nakshatra}${result.pada == null ? '' : ' Pada ${result.pada}'}.';
        _rashiMethod = 'Your Rashi is ready.$nakshatra';
      });
      return true;
    }
  }

  void _changeRashi() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFFD6C7AA),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Text(
                _tr('Change Rashi'),
                style: TextStyle(
                  color: AppColors.onBackground,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'serif',
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: zodiacSigns.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.95,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final sign = zodiacSigns[index];
                    final selected = sign.name == _selectedSign.name;
                    return _RashiChoice(
                      sign: sign,
                      selected: selected,
                      onTap: () {
                        setState(() {
                          _selectedSign = sign;
                          _manualRashi = true;
                          _rashiMethod =
                              'Selected manually. You can update it anytime.';
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _buttonText {
    switch (_page) {
      case 0:
        return 'Get My Daily Horoscope';
      case 1:
      case 2:
        return 'Next';
      case 9:
        return 'Enable Notifications';
      case 10:
        return 'View Full Details';
      default:
        return 'Continue';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: _page == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) unawaited(_handleBackPressed());
        },
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (value) {
            _dismissKeyboard();
            setState(() => _page = value);
            if (value == 0) {
              _playOmAudio();
            } else {
              _stopOmAudio();
            }
            if (value == 8 && !_reviewRequestScheduled) {
              _reviewRequestScheduled = true;
              Future<void>.delayed(const Duration(milliseconds: 1200), () {
                if (mounted && _page == 8) {
                  unawaited(
                    AppReviewService.instance.requestAfterRashiReveal(),
                  );
                }
              });
            }
          },
          children: [
            _splash(),
            _introOne(),
            _introTwo(),
            _languageSelection(),
            _fullName(),
            _dateOfBirthPage(),
            _birthTimePage(),
            _birthPlacePage(),
            _rashiResultPage(),
            _notificationPage(),
            _readySummaryPage(),
          ],
        ),
      ),
    );
  }

  Widget _screen({
    required String title,
    required String subtitle,
    required Widget child,
    bool dark = false,
    bool showButton = true,
    int? pageIndex,
    Widget? topArt,
  }) {
    final lightScreen = pageIndex == 3;
    return Container(
      color: lightScreen ? rashiOmCream : null,
      child: CosmicBackground(
        dark: dark,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
              final locationKeyboardOpen =
                  pageIndex == 7 && (keyboardOpen || _placeFocusNode.hasFocus);
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        28,
                        locationKeyboardOpen ? 8 : (pageIndex == 2 ? 10 : 18),
                        28,
                        locationKeyboardOpen ? 16 : (keyboardOpen ? 96 : 18),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                              constraints.maxHeight -
                              (locationKeyboardOpen
                                  ? 24
                                  : (keyboardOpen ? 92 : 142)),
                        ),
                        child: Column(
                          children: [
                            if (_page > 0)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  onPressed: _previousPage,
                                  icon: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: lightScreen
                                        ? rashiOmInk
                                        : Colors.white,
                                  ),
                                  tooltip: 'Back',
                                ),
                              )
                            else
                              const SizedBox(height: 48),
                            ?topArt,
                            SizedBox(height: locationKeyboardOpen ? 4 : 12),
                            Text(
                              _tr(title),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: lightScreen ? rashiOmInk : Colors.white,
                                fontSize: 26,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'serif',
                              ),
                            ),
                            if (!locationKeyboardOpen) ...[
                              const SizedBox(height: 10),
                              Text(
                                _tr(subtitle),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: lightScreen
                                      ? Colors.black.withValues(alpha: 0.62)
                                      : Colors.white.withValues(alpha: 0.78),
                                  fontSize: 14,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            SizedBox(height: locationKeyboardOpen ? 14 : 28),
                            child,
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (showButton && !locationKeyboardOpen)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 28, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ProgressDots(page: _page, total: _totalPages),
                          const SizedBox(height: 12),
                          _PrimaryButton(
                            text: _tr(_buttonText),
                            busy: _saving,
                            onPressed: _next,
                          ),
                          if (_page == 9)
                            TextButton(
                              onPressed: _next,
                              child: Text(
                                _tr('Skip for now'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _splash() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 700;
        return Container(
          color: rashiOmCream,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 60,
                ),
                child: Column(
                  children: [
                    RashiOmLogo(fontSize: compact ? 52 : 62),
                    const SizedBox(height: 12),
                    Text(
                      'ज्योतिष  •  मार्गदर्शन  •  सकारात्मकता',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: rashiOmInk.withValues(alpha: 0.88),
                        fontSize: compact ? 18 : 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: compact ? 20 : 30),
                    Image.asset(
                      'assets/ring_centered.png',
                      width: compact ? 270 : 340,
                      height: compact ? 270 : 340,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: compact ? 20 : 30),
                    RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        style: TextStyle(
                          color: rashiOmInk,
                          fontSize: 34,
                          height: 1.12,
                          fontWeight: FontWeight.w900,
                        ),
                        children: [
                          TextSpan(text: 'आपका दैनिक '),
                          TextSpan(
                            text: 'राशिफल साथी',
                            style: TextStyle(color: rashiOmGold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'जानें अपना दैनिक राशिफल, विस्तृत पंचांग, शुभ मुहूर्त और असरदार उपाय हर दिन के लिए।',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.72),
                        fontSize: compact ? 16 : 18,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _PrimaryButton(text: _tr(_buttonText), onPressed: _next),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _pageController.animateToPage(
                        3,
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutCubic,
                      ),
                      icon: const Icon(Icons.language_rounded),
                      label: const Text('भाषा चुनें'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        foregroundColor: rashiOmInk,
                        side: const BorderSide(color: rashiOmGold),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: const [
                        Expanded(
                          child: _WelcomeFeature(
                            icon: Icons.auto_awesome_rounded,
                            label: 'दैनिक राशिफल',
                          ),
                        ),
                        Expanded(
                          child: _WelcomeFeature(
                            icon: Icons.calendar_month_rounded,
                            label: 'पंचांग',
                          ),
                        ),
                        Expanded(
                          child: _WelcomeFeature(
                            icon: Icons.schedule_rounded,
                            label: 'शुभ मुहूर्त',
                          ),
                        ),
                        Expanded(
                          child: _WelcomeFeature(
                            icon: Icons.self_improvement_rounded,
                            label: 'सरल उपाय',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _introOne() {
    return _screen(
      title: 'Know Your Day\nBefore It Begins',
      subtitle:
          'Accurate daily horoscope, lucky numbers, and powerful insights.',
      pageIndex: 1,
      topArt: Image.asset('assets/today.png', height: 270, fit: BoxFit.contain),
      child: const SizedBox.shrink(),
    );
  }

  Widget _introTwo() {
    return _screen(
      title: 'Everything You Need',
      subtitle:
          'Daily horoscope, love match, Panchang and festivals in one app.',
      pageIndex: 2,
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.18,
        children: [
          _FeatureCard(
            title: _tr('Horoscope'),
            subtitle: _tr('Today guidance'),
            asset: 'assets/today.png',
            raster: true,
          ),
          _FeatureCard(
            title: _tr('Love Match'),
            subtitle: _tr('Relationship insight'),
            asset: '❤️',
            emoji: true,
          ),
          _FeatureCard(
            title: _tr('Panchang'),
            subtitle: _tr('Tithi & Muhurat'),
            asset: 'assets/panchnag.png',
            raster: true,
          ),
          _FeatureCard(
            title: _tr('Festivals'),
            subtitle: _tr('Sacred dates'),
            asset: 'assets/fes.png',
            raster: true,
            rounded: true,
          ),
        ],
      ),
    );
  }

  Widget _languageSelection() {
    final moreSelected = _moreLanguages.any((item) => item.code == _language);
    return _screen(
      title: 'Choose Your\nLanguage',
      subtitle: "We'll show everything in your preferred language.",
      pageIndex: 3,
      child: Column(
        children: [
          ..._priorityLanguages.map(
            (language) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _LanguageCard(
                option: language,
                selected: _language == language.code,
                onTap: () => setState(() => _language = language.code),
              ),
            ),
          ),
          _GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                InkWell(
                  onTap: () =>
                      setState(() => _showMoreLanguages = !_showMoreLanguages),
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.gold.withValues(alpha: 0.14),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: const Icon(
                            Icons.language_rounded,
                            color: Color(0xFF4F46E5),
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _tr('More Languages'),
                            style: const TextStyle(
                              color: AppColors.onBackground,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (moreSelected)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: const BoxDecoration(
                              color: Color(0xFF4F46E5),
                              shape: BoxShape.circle,
                            ),
                          ),
                        Icon(
                          _showMoreLanguages
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.subtitle,
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _moreLanguages.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.75,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      itemBuilder: (context, index) {
                        final language = _moreLanguages[index];
                        return _CompactLanguageCard(
                          option: language,
                          selected: _language == language.code,
                          onTap: () => setState(() {
                            _language = language.code;
                            _showMoreLanguages = true;
                          }),
                        );
                      },
                    ),
                  ),
                  crossFadeState: _showMoreLanguages
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 260),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fullName() {
    return _screen(
      title: 'What should we\ncall you?',
      subtitle: 'This helps us personalize your experience.',
      pageIndex: 4,
      topArt: const _SoftIcon(icon: Icons.person_outline_rounded),
      child: Column(
        children: [
          _TextInputCard(
            controller: _nameController,
            label: _tr('Full Name'),
            hint: _tr('Enter your full name'),
            icon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 16),
          _GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('Gender'),
                  style: TextStyle(
                    color: AppColors.onBackground,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: ['Male', 'Female', 'Other']
                      .map(
                        (gender) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: _SegmentButton(
                              text: gender,
                              displayText: _tr(gender),
                              selected: _gender == gender,
                              onTap: () => setState(() => _gender = gender),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateOfBirthPage() {
    return _screen(
      title: 'Date of Birth',
      subtitle: 'Your birth date helps reveal your zodiac sign.',
      pageIndex: 5,
      topArt: const _SoftIcon(icon: Icons.calendar_month_rounded),
      child: Column(
        children: [
          _CalendarPreview(
            date: _dateOfBirth,
            dayLabel: 'Day',
            monthLabel: 'Month',
            yearLabel: 'Year',
            onChanged: (date) => setState(() {
              _dateOfBirth = date;
              _manualRashi = false;
            }),
          ),
        ],
      ),
    );
  }

  Widget _birthTimePage() {
    return _screen(
      title: 'Time of Birth',
      subtitle:
          'Birth time fine-tunes your astrological reading and planetary positions.',
      pageIndex: 6,
      topArt: const _SoftIcon(icon: Icons.access_time_rounded),
      child: Column(
        children: [
          _ClockPreview(
            time: _timeOfBirth,
            unknown: _birthTimeUnknown,
            hourLabel: 'Hour',
            minuteLabel: 'Min',
            periodLabel: 'AM/PM',
            onChanged: (time) => setState(() {
              _timeOfBirth = time;
              _birthTimeUnknown = false;
              _manualRashi = false;
            }),
          ),
          const SizedBox(height: 10),
          _UnknownOptionTile(
            selected: _birthTimeUnknown,
            text: _tr("I don't know my birth time"),
            onTap: () => setState(() {
              _birthTimeUnknown = !_birthTimeUnknown;
              if (_birthTimeUnknown) _timeOfBirth = null;
              _manualRashi = false;
            }),
          ),
          if (_birthTimeUnknown) ...[
            const SizedBox(height: 8),
            _HelperCard(
              text: _tr(
                'No worries. General predictions will still work for you.',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _birthPlacePage() {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final searchActive = _placeFocusNode.hasFocus;
    return _screen(
      title: 'Where were\nyou born?',
      subtitle: 'Your birth place fine-tunes your horoscope.',
      pageIndex: 7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TextInputCard(
            controller: _placeController,
            focusNode: _placeFocusNode,
            label: _tr('Birth Place'),
            hint: _tr('Search city or place'),
            icon: Icons.search_rounded,
            onChanged: (value) {
              if (_birthPlaceUnknown) {
                setState(() => _birthPlaceUnknown = false);
              }
              _onPlaceQueryChanged(value);
            },
          ),
          const SizedBox(height: 8),
          _UnknownOptionTile(
            selected: _birthPlaceUnknown,
            text: _tr("I don't know my birth place"),
            onTap: () => setState(() {
              _birthPlaceUnknown = !_birthPlaceUnknown;
              if (_birthPlaceUnknown) {
                _placeController.text = 'Unknown';
                _placeSuggestions = const [];
                _isSearchingPlaces = false;
                _placeSearchDebounce?.cancel();
                _placeFocusNode.unfocus();
              } else if (_placeController.text == 'Unknown') {
                _placeController.clear();
              }
              _manualRashi = false;
            }),
          ),
          if (searchActive) ...[
            const SizedBox(height: 8),
            _PlaceSuggestionPopup(
              searching: _isSearchingPlaces,
              suggestions: _placeSuggestions,
              fallbackCities: _popularCities,
              query: _placeController.text.trim(),
              onSelected: (city) {
                setState(() {
                  _placeController.text = city;
                  _placeController.selection = TextSelection.collapsed(
                    offset: city.length,
                  );
                  _manualRashi = false;
                  _placeSuggestions = const [];
                });
                _placeFocusNode.unfocus();
              },
            ),
          ],
          if (!searchActive) ...[
            const SizedBox(height: 16),
            Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                _placeSuggestions.isNotEmpty || _isSearchingPlaces
                    ? _tr('Search Results')
                    : _tr('Popular Cities'),
                style: TextStyle(
                  color: AppColors.subtitle,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _GlassCard(
              padding: EdgeInsets.zero,
              child: _isSearchingPlaces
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
                  : Column(
                      children:
                          (_placeSuggestions.isNotEmpty
                                  ? _placeSuggestions.map(
                                      (place) => place.label,
                                    )
                                  : _popularCities)
                              .map(
                                (city) => _CityTile(
                                  city: city,
                                  selected:
                                      _placeController.text.trim() == city,
                                  onTap: () => setState(() {
                                    _placeController.text = city;
                                    _manualRashi = false;
                                    _placeSuggestions = const [];
                                  }),
                                ),
                              )
                              .toList(),
                    ),
            ),
          ],
          if (!keyboardOpen) ...[
            const SizedBox(height: 16),
            Stack(
              alignment: Alignment.center,
              children: [
                SvgPicture.asset(
                  'assets/onboarding/india_map_soft.svg',
                  height: 112,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
                const Positioned(
                  right: 56,
                  bottom: 12,
                  child: Icon(
                    Icons.location_pin,
                    color: Color(0xFF7C3AED),
                    size: 38,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _rashiResultPage() {
    return _screen(
      title: 'Your Moon Rashi',
      subtitle: 'Based on your birth details, we found your Chandra Rashi.',
      pageIndex: 8,
      child: Column(
        children: [
          _GlassCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      _rashiArtAsset(_selectedSign),
                      width: 160,
                      height: 160,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${AppLocalizations.zodiac(_selectedSign.name, _language)} (${_selectedSign.nameHindi})',
                  style: const TextStyle(
                    color: AppColors.onBackground,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _tr('Birth chart based'),
                  style: const TextStyle(
                    color: AppColors.subtitle,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _OutlineActionButton(
                  icon: Icons.sync_rounded,
                  text: _tr('Change Rashi'),
                  onTap: _changeRashi,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _HelperCard(text: _tr(_rashiMethod)),
        ],
      ),
    );
  }

  Widget _notificationPage() {
    return _screen(
      title: 'Stay Updated',
      subtitle: 'Get important updates and daily insights.',
      pageIndex: 9,
      topArt: Image.asset('assets/notif.png', height: 132, fit: BoxFit.contain),
      child: _GlassCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            _ToggleTile(
              icon: Icons.wb_sunny_outlined,
              title: _tr('Morning Horoscope'),
              subtitle: _tr('Daily horoscope every morning'),
              value: _morningNotification,
              onChanged: (value) =>
                  setState(() => _morningNotification = value),
            ),
            _ToggleTile(
              icon: Icons.celebration_outlined,
              title: _tr('Festival Reminders'),
              subtitle: _tr('Important festivals and dates'),
              value: _festivalReminders,
              onChanged: (value) => setState(() => _festivalReminders = value),
            ),
            _ToggleTile(
              icon: Icons.alarm_rounded,
              title: _tr('Lucky Time Alerts'),
              subtitle: _tr('Get alerts for lucky times'),
              value: _luckyTimeAlerts,
              onChanged: (value) => setState(() => _luckyTimeAlerts = value),
            ),
            _ToggleTile(
              icon: Icons.auto_awesome_rounded,
              title: _tr('Weekly Horoscope'),
              subtitle: _tr('Weekly predictions and insights'),
              value: _weeklyReport,
              onChanged: (value) => setState(() => _weeklyReport = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readySummaryPage() {
    final language = [..._priorityLanguages, ..._moreLanguages].firstWhere(
      (item) => item.code == _language,
      orElse: () => _priorityLanguages.first,
    );
    return _screen(
      title: 'Your Chart Is Ready',
      subtitle: 'Unlock your personalized RashiOm profile.',
      pageIndex: 10,
      topArt: const Icon(Icons.spa_rounded, color: Color(0xFF7C3AED), size: 42),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 2.4, sigmaY: 2.4),
                child: Opacity(
                  opacity: 0.58,
                  child: _GlassCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _SummaryRow(
                          icon: Icons.person_outline_rounded,
                          label: _tr('Full Name'),
                          value: _nameController.text.trim().isEmpty
                              ? '-'
                              : _nameController.text.trim(),
                        ),
                        _SummaryRow(
                          icon: Icons.language_rounded,
                          label: _tr('Language'),
                          value: language.nativeLabel,
                        ),
                        _SummaryRow(
                          icon: Icons.calendar_month_rounded,
                          label: _tr('Date of Birth'),
                          value: _dateOfBirth == null
                              ? '-'
                              : _formatDate(_dateOfBirth!),
                        ),
                        _SummaryRow(
                          icon: Icons.schedule_rounded,
                          label: _tr('Birth Time'),
                          value: _birthTimeUnknown
                              ? _tr('Unknown')
                              : _timeOfBirth == null
                              ? '-'
                              : _timeOfBirth!.format(context),
                        ),
                        _SummaryRow(
                          icon: Icons.location_city_rounded,
                          label: _tr('Birth Place'),
                          value: _placeController.text.trim().isEmpty
                              ? '-'
                              : _placeController.text.trim(),
                        ),
                        _SummaryRow(
                          icon: Icons.auto_awesome_rounded,
                          label: _tr('Moon Rashi'),
                          value:
                              '${AppLocalizations.zodiac(_selectedSign.name, _language)} (${_selectedSign.nameHindi})',
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.42),
                  ),
                ),
                child: Text(
                  _tr('Tap below to reveal your full details'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.onBackground,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Opacity(
            opacity: 0.8,
            child: SvgPicture.asset(
              'assets/onboarding/zodiac_wheel_sun.svg',
              height: 150,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return MaterialLocalizations.of(context).formatMediumDate(date);
  }
}

class _LanguageOption {
  final String code;
  final String label;
  final String nativeLabel;

  const _LanguageOption(this.code, this.label, this.nativeLabel);
}

class _PlaceSuggestion {
  final String title;
  final String label;

  const _PlaceSuggestion({required this.title, required this.label});

  factory _PlaceSuggestion.fromJson(Map<String, dynamic> json) {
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
    return _PlaceSuggestion(title: city?.toString() ?? label, label: label);
  }
}

class _PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool busy;

  const _PrimaryButton({
    required this.text,
    required this.onPressed,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF7E7B5), Color(0xFFFFB84D)],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40FFB84D),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: busy
              ? null
              : () {
                  HapticFeedback.mediumImpact();
                  onPressed();
                },
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shadowColor: Colors.transparent,
            backgroundColor: Colors.transparent,
            foregroundColor: Color(0xFF08051E),
            disabledBackgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF08051E),
                    ),
                  ),
                )
              : Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF08051E),
                  ),
                ),
        ),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  final int page;
  final int total;

  const _ProgressDots({required this.page, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (index) {
        final active = index == page;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: active ? 18 : 5,
          height: 5,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF4F46E5) : const Color(0xFFD6C7AA),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0x99101833),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66312E81),
            blurRadius: 26,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  final IconData icon;
  final String label;

  const _WelcomeFeature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.56),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: rashiOmLine),
          ),
          child: Icon(icon, color: rashiOmGold, size: 30),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String asset;
  final bool raster;
  final bool emoji;
  final bool rounded;

  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.asset,
    this.raster = false,
    this.emoji = false,
    this.rounded = false,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 58,
            height: 58,
            child: Center(
              child: emoji
                  ? const Text('❤️', style: TextStyle(fontSize: 44))
                  : raster
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(rounded ? 14 : 0),
                      child: Image.asset(asset, fit: BoxFit.contain),
                    )
                  : SvgPicture.asset(asset, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onBackground,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.subtitle,
              fontSize: 10.5,
              height: 1.25,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final _LanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _LanguageBadge(code: option.code),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.nativeLabel,
                      style: const TextStyle(
                        color: AppColors.onBackground,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      option.label,
                      style: const TextStyle(
                        color: AppColors.subtitle,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? const Color(0xFF4F46E5)
                    : const Color(0xFF9CA3AF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactLanguageCard extends StatelessWidget {
  final _LanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  const _CompactLanguageCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.28)
              : AppColors.glassBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFF4F46E5) : const Color(0xFFE8DCC3),
          ),
        ),
        child: Row(
          children: [
            _LanguageBadge(code: option.code, compact: true),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                option.nativeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.onBackground,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageBadge extends StatelessWidget {
  final String code;
  final bool compact;

  const _LanguageBadge({required this.code, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final colors = {
      'en': const Color(0xFF7C3AED),
      'hi': const Color(0xFFF59E0B),
      'bn': const Color(0xFF059669),
      'mr': const Color(0xFF0F766E),
      'gu': const Color(0xFF8B5CF6),
      'ta': const Color(0xFF2563EB),
      'te': const Color(0xFF0284C7),
      'kn': const Color(0xFF0E7490),
      'ml': const Color(0xFFF59E0B),
      'pa': const Color(0xFFEF4444),
      'or': const Color(0xFFF97316),
    };
    final size = compact ? 24.0 : 34.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors[code] ?? const Color(0xFF4F46E5),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        code.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: compact ? 9 : 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _TextInputCard extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  const _TextInputCard({
    required this.controller,
    this.focusNode,
    required this.label,
    required this.hint,
    required this.icon,
    this.textInputAction,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textInputAction: textInputAction,
        onChanged: onChanged,
        decoration: InputDecoration(
          icon: Icon(icon, color: const Color(0xFF7C3AED)),
          labelText: label,
          hintText: hint,
          border: InputBorder.none,
          labelStyle: const TextStyle(
            color: AppColors.subtitle,
            fontWeight: FontWeight.w700,
          ),
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        ),
        style: const TextStyle(
          color: AppColors.onBackground,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String text;
  final String? displayText;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.text,
    this.displayText,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0xFF312E81), Color(0xFF7C3AED)],
                )
              : null,
          color: selected ? null : AppColors.glassBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? Colors.transparent : const Color(0xFFE8DCC3),
          ),
        ),
        child: Text(
          displayText ?? text,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _SoftIcon extends StatelessWidget {
  final IconData icon;

  const _SoftIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.gold.withValues(alpha: 0.14),
        border: Border.all(color: AppColors.gold),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(104),
            painter: StarDustPainter(color: AppColors.gold, opacity: 0.22),
          ),
          Icon(icon, color: const Color(0xFFF59E0B), size: 48),
        ],
      ),
    );
  }
}

class _CalendarPreview extends StatelessWidget {
  final DateTime? date;
  final String dayLabel;
  final String monthLabel;
  final String yearLabel;
  final ValueChanged<DateTime> onChanged;

  const _CalendarPreview({
    required this.date,
    required this.dayLabel,
    required this.monthLabel,
    required this.yearLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final display = date ?? DateTime(1999, 1, 1);
    final today = DateTime.now();
    final years = List.generate(today.year - 1899, (index) => 1900 + index);
    final days = List.generate(
      DateUtils.getDaysInMonth(display.year, display.month),
      (index) => index + 1,
    );
    return _WheelPickerPanel(
      labels: [dayLabel, monthLabel, yearLabel],
      children: [
        _PickerColumn<int>(
          values: days,
          selectedIndex: (display.day - 1).clamp(0, days.length - 1),
          labelBuilder: (day) => '$day',
          onSelected: (day) => onChanged(
            _clampDate(DateTime(display.year, display.month, day), today),
          ),
        ),
        _PickerColumn<int>(
          values: List.generate(12, (index) => index + 1),
          selectedIndex: display.month - 1,
          labelBuilder: shortMonth,
          onSelected: (month) {
            final day = display.day.clamp(
              1,
              DateUtils.getDaysInMonth(display.year, month),
            );
            onChanged(_clampDate(DateTime(display.year, month, day), today));
          },
        ),
        _PickerColumn<int>(
          values: years,
          selectedIndex: (display.year - 1900).clamp(0, years.length - 1),
          labelBuilder: (year) => '$year',
          onSelected: (year) {
            final day = display.day.clamp(
              1,
              DateUtils.getDaysInMonth(year, display.month),
            );
            onChanged(_clampDate(DateTime(year, display.month, day), today));
          },
        ),
      ],
    );
  }

  DateTime _clampDate(DateTime value, DateTime today) {
    final min = DateTime(1900);
    final max = DateTime(today.year, today.month, today.day);
    if (value.isBefore(min)) return min;
    if (value.isAfter(max)) return max;
    return value;
  }

  static String shortMonth(int month) {
    final normalized = ((month - 1) % 12) + 1;
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[normalized];
  }
}

class _ClockPreview extends StatelessWidget {
  final TimeOfDay? time;
  final bool unknown;
  final String hourLabel;
  final String minuteLabel;
  final String periodLabel;
  final ValueChanged<TimeOfDay> onChanged;

  const _ClockPreview({
    required this.time,
    required this.unknown,
    required this.hourLabel,
    required this.minuteLabel,
    required this.periodLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = unknown
        ? const TimeOfDay(hour: 1, minute: 17)
        : time ?? const TimeOfDay(hour: 1, minute: 17);
    final hour = selected.hourOfPeriod == 0 ? 12 : selected.hourOfPeriod;
    final minute = selected.minute;
    final period = selected.period == DayPeriod.am ? 'AM' : 'PM';
    return _WheelPickerPanel(
      labels: [hourLabel, minuteLabel, periodLabel],
      children: [
        _PickerColumn<int>(
          values: List.generate(12, (index) => index + 1),
          selectedIndex: hour - 1,
          labelBuilder: (value) => value.toString().padLeft(2, '0'),
          onSelected: (value) => onChanged(
            TimeOfDay(hour: _to24Hour(value, period), minute: selected.minute),
          ),
        ),
        _PickerColumn<int>(
          values: List.generate(60, (index) => index),
          selectedIndex: minute,
          labelBuilder: (value) => value.toString().padLeft(2, '0'),
          onSelected: (value) =>
              onChanged(TimeOfDay(hour: selected.hour, minute: value)),
        ),
        _PickerColumn<String>(
          values: const ['AM', 'PM'],
          selectedIndex: period == 'AM' ? 0 : 1,
          labelBuilder: (value) => value,
          onSelected: (value) => onChanged(
            TimeOfDay(hour: _to24Hour(hour, value), minute: selected.minute),
          ),
        ),
      ],
    );
  }

  int _to24Hour(int hour, String period) {
    if (period == 'AM') return hour == 12 ? 0 : hour;
    return hour == 12 ? 12 : hour + 12;
  }
}

class _WheelPickerPanel extends StatelessWidget {
  final List<String> labels;
  final List<Widget> children;

  const _WheelPickerPanel({required this.labels, required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 214,
      child: Column(
        children: [
          SizedBox(
            height: 24,
            child: Row(
              children: labels
                  .map(
                    (label) => Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.56),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED).withValues(alpha: 0.30),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFFA855F7).withValues(alpha: 0.42),
                    ),
                  ),
                ),
                Row(
                  children: children
                      .map((child) => Expanded(child: child))
                      .toList(growable: false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerColumn<T> extends StatefulWidget {
  final List<T> values;
  final int selectedIndex;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onSelected;

  const _PickerColumn({
    required this.values,
    required this.selectedIndex,
    required this.labelBuilder,
    required this.onSelected,
  });

  @override
  State<_PickerColumn<T>> createState() => _PickerColumnState<T>();
}

class _PickerColumnState<T> extends State<_PickerColumn<T>> {
  late FixedExtentScrollController _controller;
  int? _lastReportedIndex;

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(
      initialItem: widget.selectedIndex,
    );
  }

  @override
  void didUpdateWidget(covariant _PickerColumn<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.values.length != oldWidget.values.length) {
      _controller.dispose();
      _controller = FixedExtentScrollController(
        initialItem: widget.selectedIndex,
      );
    } else if (widget.selectedIndex != oldWidget.selectedIndex &&
        widget.selectedIndex != _lastReportedIndex &&
        _controller.hasClients &&
        _controller.selectedItem != widget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) {
          _controller.animateToItem(
            widget.selectedIndex,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPicker(
      scrollController: _controller,
      itemExtent: 38,
      diameterRatio: 1.25,
      squeeze: 1.02,
      useMagnifier: true,
      magnification: 1.08,
      backgroundColor: Colors.transparent,
      selectionOverlay: const SizedBox.shrink(),
      changeReportingBehavior: ChangeReportingBehavior.onScrollEnd,
      onSelectedItemChanged: (index) {
        _lastReportedIndex = index;
        widget.onSelected(widget.values[index]);
      },
      children: widget.values
          .map(
            (value) => Center(
              child: Text(
                widget.labelBuilder(value),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _HelperCard extends StatelessWidget {
  final String text;

  const _HelperCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8DCC3)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.onSurface,
          fontSize: 12,
          height: 1.35,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _UnknownOptionTile extends StatelessWidget {
  final bool selected;
  final String text;
  final VoidCallback onTap;

  const _UnknownOptionTile({
    required this.selected,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF4F46E5).withValues(alpha: 0.22)
              : AppColors.surfaceLight.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFF8B5CF6)
                : AppColors.gold.withValues(alpha: 0.22),
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? const Color(0xFFA78BFA) : AppColors.gold,
              size: 21,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceSuggestionPopup extends StatelessWidget {
  final bool searching;
  final List<_PlaceSuggestion> suggestions;
  final List<String> fallbackCities;
  final String query;
  final ValueChanged<String> onSelected;

  const _PlaceSuggestionPopup({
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
                itemBuilder: (context, index) => _CityTile(
                  city: values[index],
                  selected: false,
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

class _CityTile extends StatelessWidget {
  final String city;
  final bool selected;
  final VoidCallback onTap;

  const _CityTile({
    required this.city,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              color: selected
                  ? const Color(0xFF4F46E5)
                  : const Color(0xFFF59E0B),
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
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF4F46E5),
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}

class _OutlineActionButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _OutlineActionButton({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.glassBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE8DCC3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE8DCC3))),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFF59E0B), size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.onBackground,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.subtitle,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF4F46E5),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD6C7AA),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: Color(0xFFE8DCC3)))
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4F46E5), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.onBackground,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.onSurface,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RashiChoice extends StatelessWidget {
  final ZodiacSign sign;
  final bool selected;
  final VoidCallback onTap;

  const _RashiChoice({
    required this.sign,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.28)
              : AppColors.glassBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? const Color(0xFF4F46E5) : const Color(0xFFE8DCC3),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(
              child: Image.asset(
                _rashiArtAsset(sign),
                width: 62,
                height: 62,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              sign.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.onBackground,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _rashiArtAsset(ZodiacSign sign) {
  return sign.iconAsset;
}
