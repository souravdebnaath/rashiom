import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../horoscope/data/models/daily_horoscope.dart';
import '../../horoscope/providers/horoscope_providers.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/data/models/user_profile.dart';
import '../../profile/providers/profile_providers.dart';

class AiJyotishScreen extends ConsumerStatefulWidget {
  const AiJyotishScreen({super.key});

  @override
  ConsumerState<AiJyotishScreen> createState() => _AiJyotishScreenState();
}

class _AiJyotishScreenState extends ConsumerState<AiJyotishScreen> {
  static const _apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AQ.Ab8RN6KZDKQ3Z56pEsnwLNPhu7kNGNM5EfWpVMN6yNxsevY26g',
  );
  static const _rewardedAdUnitId = 'ca-app-pub-8613163122451305/7932612285';
  static const _usagePrefsKey = 'ai_jyotish_sent_count_v1';
  static const _messagesPrefsKey = 'kaal_drishti_messages_v1';
  static const _languagePrefsKey = 'kaal_drishti_language_v1';
  static const _profileImageUrl =
      'https://pub-dcde76b37ea647b6ae57fba75057625f.r2.dev/ChatGPT%20Image%20Jul%2027%2C%202026%20at%2003_49_35%20PM-2.png';

  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <_AiMessage>[];
  bool _sending = false;
  int _sentCount = 0;
  late String _chatLanguage;

  @override
  void initState() {
    super.initState();
    _chatLanguage = ref.read(profileProvider).language;
    _loadChatState();
  }

  Future<void> _loadChatState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString(_languagePrefsKey);
    final rawMessages = prefs.getStringList(_messagesPrefsKey) ?? const [];
    final messages = rawMessages
        .map(_AiMessage.fromJson)
        .whereType<_AiMessage>()
        .toList();
    if (!mounted) return;
    setState(() {
      _sentCount = prefs.getInt(_usagePrefsKey) ?? 0;
      if (savedLanguage != null &&
          AppLocalizations.supportedLanguageCodes.contains(savedLanguage)) {
        _chatLanguage = savedLanguage;
      }
      _messages
        ..clear()
        ..addAll(
          messages.isEmpty
              ? [
                  _AiMessage(
                    role: _AiRole.assistant,
                    text: _welcomeText(_chatLanguage),
                  ),
                ]
              : messages,
        );
    });
    _scrollToBottom();
  }

  Future<void> _saveUsage(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_usagePrefsKey, value);
    if (mounted) setState(() => _sentCount = value);
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _messagesPrefsKey,
      _messages.map((message) => message.toJson()).toList(),
    );
  }

  Future<void> _setChatLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languagePrefsKey, language);
    if (!mounted) return;
    setState(() {
      _chatLanguage = language;
      if (_messages.length == 1 && _messages.first.role == _AiRole.assistant) {
        _messages[0] = _AiMessage(
          role: _AiRole.assistant,
          text: _welcomeText(language),
        );
      }
    });
    await _saveMessages();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _sending) return;

    if (_sentCount >= 1) {
      final allowed = await _showRewardGate(_chatLanguage);
      if (!allowed) return;
    }

    setState(() {
      _messages.add(_AiMessage(role: _AiRole.user, text: question));
      _sending = true;
      _controller.clear();
    });
    await _saveMessages();
    _scrollToBottom();

    final profile = ref.read(profileProvider);
    final horoscope = ref.read(todaysHoroscopeProvider);
    try {
      final answer = await _askGemini(
        question: question,
        language: _chatLanguage,
        profile: profile,
        horoscope: horoscope,
      );
      setState(() {
        _messages.add(_AiMessage(role: _AiRole.assistant, text: answer));
      });
      await _saveMessages();
    } catch (_) {
      final fallback = _localGuidanceFallback(
        question: question,
        language: _chatLanguage,
        profile: profile,
        horoscope: horoscope,
      );
      setState(() {
        _messages.add(_AiMessage(role: _AiRole.assistant, text: fallback));
      });
      await _saveMessages();
    } finally {
      await _saveUsage(_sentCount + 1);
      if (mounted) setState(() => _sending = false);
      _scrollToBottom();
    }
  }

  Future<String> _askGemini({
    required String question,
    required String language,
    required UserProfile profile,
    required DailyHoroscope horoscope,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=$_apiKey',
    );
    final recentContext = _messages
        .where((message) => message.text.trim().isNotEmpty)
        .skip(_messages.length > 8 ? _messages.length - 8 : 0)
        .map(
          (message) =>
              '${message.role == _AiRole.user ? 'User' : 'KaalDrishti'}: ${message.text}',
        )
        .join('\n');
    final profileContext = _profileContext(
      profile: profile,
      horoscope: horoscope,
      language: language,
    );
    final answerStyle = _answerStyleFor(question);
    final systemInstruction =
        '''
You are KaalDrishti, a Hindu astrology guidance assistant for RashiOm.
Reply in the user's selected language code: $language.
If language is bn, write in natural Bengali script. If hi, write in natural Hindi Devanagari. If en, write in simple English.
Your voice must feel like a real, calm Jyotishi speaking personally to the user, not a generic chatbot.
Use the saved birth profile and app astrology API context for personalization.
Do not claim certainty about health, legal, finance, marriage, or fate. Do not invent a guaranteed exact date.
Use Hindu astrology tone: rashi, Chandra rashi, graha, tithi, nakshatra, mantra, puja, muhurat when relevant, but explain in plain language.
Continue the conversation naturally from recent chat history.
For every answer:
- Mention one relevant detail from the user's saved profile or Chandra rashi.
- Give a direct answer first, then the astrological reasoning.
- Include one small remedy or next step.
- End with one short follow-up question only when a missing detail is truly needed.
- Avoid repeating the same opening sentence, list structure, or remedy in every reply.
- Use 2-4 compact paragraphs for most answers. Use bullets only for timing windows or multiple clear points.
- For personal timing questions, give 2-3 likely windows with strong/moderate/needs-refinement confidence.
$answerStyle
''';

    final prompt =
        '''
Saved profile and app API context:
$profileContext

Recent chat:
$recentContext

User question: $question
''';
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {'text': systemInstruction},
              ],
            },
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {'text': prompt},
                ],
              },
            ],
            'generationConfig': {'maxOutputTokens': 900},
          }),
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const FormatException('Gemini request failed');
    }
    final decoded = jsonDecode(response.body);
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw const FormatException('Gemini response empty');
    }
    final parts = candidates.first['content']?['parts'];
    if (parts is! List || parts.isEmpty) {
      throw const FormatException('Gemini text missing');
    }
    return parts
        .map((part) => part is Map ? part['text']?.toString() ?? '' : '')
        .join('\n')
        .trim();
  }

  Future<bool> _showRewardGate(String language) async {
    final agreed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.tr('KaalDrishti', language)),
        content: Text(
          AppLocalizations.tr(
            'First question is free. Please watch a rewarded ad to ask the next question and unlock the full answer.',
            language,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.tr('Cancel', language)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.tr('Watch ad', language)),
          ),
        ],
      ),
    );
    if (agreed != true) return false;
    return _showRewardedAd();
  }

  Future<bool> _showRewardedAd() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return true;
    }
    var rewarded = false;
    final completer = Completer<void>();
    await RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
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
          ad.show(onUserEarnedReward: (_, _) => rewarded = true);
        },
        onAdFailedToLoad: (_) {
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );
    await completer.future.timeout(
      const Duration(seconds: 45),
      onTimeout: () {},
    );
    return rewarded;
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2E7D5),
      body: Column(
        children: [
          _KaalDrishtiHeader(
            language: _chatLanguage,
            imageUrl: _profileImageUrl,
            onLanguageChanged: _setChatLanguage,
            onHistoryTap: _showHistorySheet,
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return const _TypingBubble();
                }
                return _ChatBubble(message: _messages[index]);
              },
            ),
          ),
          SafeArea(
            top: false,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF3),
                border: Border(
                  top: BorderSide(
                    color: const Color(0xFF7A3F16).withValues(alpha: .18),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _KaalDrishtiBannerAd(),
                    const SizedBox(height: 7),
                    Container(
                      height: 4,
                      width: 54,
                      margin: const EdgeInsets.only(bottom: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7A3F16).withValues(alpha: .24),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            decoration: InputDecoration(
                              hintText: AppLocalizations.tr(
                                'Ask KaalDrishti...',
                                _chatLanguage,
                              ),
                              hintStyle: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFFFFCF7),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 11,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(28),
                                borderSide: BorderSide(
                                  color: const Color(
                                    0xFF7A3F16,
                                  ).withValues(alpha: .34),
                                  width: 1.2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(28),
                                borderSide: const BorderSide(
                                  color: Color(0xFF7A3F16),
                                  width: 1.5,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(28),
                                borderSide: BorderSide(
                                  color: const Color(
                                    0xFF7A3F16,
                                  ).withValues(alpha: .34),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FloatingActionButton.small(
                          heroTag: 'kaal_drishti_send',
                          backgroundColor: const Color(0xFF7A3F16),
                          foregroundColor: Colors.white,
                          onPressed: _sending ? null : _send,
                          child: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          AppLocalizations.tr(
                            'Answers are generated by AI. Do not make big decisions based only on these answers.',
                            _chatLanguage,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.black.withValues(alpha: .46),
                            fontSize: 7.5,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final history = _messages.reversed.take(20).toList();
        return SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF3),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .18),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      AppLocalizations.tr('Chat history', _chatLanguage),
                      style: const TextStyle(
                        color: Color(0xFF4B250F),
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _startNewChat();
                      },
                      icon: const Icon(Icons.add_comment_rounded, size: 18),
                      label: Text(
                        AppLocalizations.tr('New chat', _chatLanguage),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: history.length,
                    separatorBuilder: (_, _) => const Divider(height: 12),
                    itemBuilder: (context, index) {
                      final item = history[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          item.role == _AiRole.user
                              ? Icons.person_rounded
                              : Icons.auto_awesome_rounded,
                          color: const Color(0xFF7A3F16),
                        ),
                        title: Text(
                          item.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _startNewChat() async {
    setState(() {
      _messages
        ..clear()
        ..add(
          _AiMessage(
            role: _AiRole.assistant,
            text: _welcomeText(_chatLanguage),
          ),
        );
    });
    await _saveMessages();
    _scrollToBottom();
  }
}

String _welcomeText(String language) {
  return AppLocalizations.tr(
    'Namaste. Ask about career, love, health, rashi, kundli, muhurat, remedies, or daily guidance.',
    language,
  );
}

String _profileContext({
  required UserProfile profile,
  required DailyHoroscope horoscope,
  required String language,
}) {
  final dob = _dateLabel(profile.dateOfBirth);
  final birthTime = profile.birthTimeUnknown || profile.timeOfBirth == null
      ? 'unknown'
      : _timeLabel(profile.timeOfBirth!);
  final place = (profile.placeOfBirth ?? '').trim().isEmpty
      ? 'not provided'
      : profile.placeOfBirth!.trim();
  final name = profile.name.trim().isEmpty ? 'not provided' : profile.name;
  final gender = profile.gender.trim().isEmpty
      ? 'not provided'
      : profile.gender;
  final localizedRashi = AppLocalizations.zodiac(
    profile.zodiacSign.name,
    language,
  );
  final age = _ageYears(profile.dateOfBirth);

  return [
    'Current date: ${_dateLabel(DateTime.now())}',
    'Selected language: $language',
    'Name: $name',
    'Gender: $gender',
    'Date of birth: $dob',
    'Approx age: $age',
    'Birth time: $birthTime',
    'Birth place: $place',
    'Calculated Moon/Chandra Rashi from app API: ${profile.zodiacSign.name} ($localizedRashi)',
    'Today horoscope sign: ${horoscope.sign.name}',
    'Today mood: ${horoscope.mood}',
    'Today lucky number: ${horoscope.luckyNumber}',
    'Today lucky color: ${horoscope.luckyColor}',
    'Today lucky time: ${horoscope.luckyTime}',
    'Today advice: ${horoscope.advice}',
    'Today avoid: ${horoscope.dont}',
    'Today prediction: ${horoscope.prediction}',
  ].join('\n');
}

String _answerStyleFor(String question) {
  final q = question.toLowerCase();
  final marriageWords = [
    'biye',
    'বিয়ে',
    'বিয়ে',
    'shaadi',
    'shadi',
    'marriage',
    'marry',
    'विवाह',
    'शादी',
  ];
  final hasMarriage = marriageWords.any(q.contains);
  if (!hasMarriage) {
    return '''
Answer format:
1. A direct, personal first line.
2. 2-4 short astrology-backed points tied to profile/rashi/today context.
3. One simple remedy or practical next action.
4. If needed, ask for one missing detail.
''';
  }
  return '''
Marriage timing answer format:
- Start warmly and mention the answer is based on saved DOB, birth time/place if available, and Chandra rashi.
- Give 2-3 likely marriage windows by year/season/month range, with confidence level: strong/moderate/needs refinement.
- Never say "your marriage will happen on X date" unless partner details and muhurat request are present.
- Explain why in simple terms using Chandra rashi, graha timing, relationship readiness, and today context.
- If birth time/place or partner details are missing, say exactly which one is missing and why it matters.
- End with one small remedy/practical step, then one short question if needed.
''';
}

String _localGuidanceFallback({
  required String question,
  required String language,
  required UserProfile profile,
  required DailyHoroscope horoscope,
}) {
  final trimmed = question.trim();
  final rashi = AppLocalizations.zodiac(profile.zodiacSign.name, language);
  final birthTimeMissing =
      profile.birthTimeUnknown || profile.timeOfBirth == null;
  final marriageQuestion = _isMarriageQuestion(trimmed);
  if (marriageQuestion && language == 'bn') {
    final windows = _marriageWindows(profile.dateOfBirth);
    return 'আপনার জন্মতথ্য ও চন্দ্র রাশি $rashi ধরে বলছি, বিয়ের যোগ একেবারে বন্ধ নয়, কিন্তু ধীরে ধীরে স্থির হচ্ছে।\n\nসম্ভাবনাময় সময়: ${windows.join(', ')}। এর মধ্যে দ্বিতীয় সময়টা তুলনামূলকভাবে শক্তিশালী দেখাচ্ছে।\n\nকারণ: আজকের রাশি ইঙ্গিত বলছে সিদ্ধান্তে তাড়াহুড়ো না করে পরিবার ও যোগাযোগের দিকটা আগে পরিষ্কার করা দরকার। জন্ম সময়${birthTimeMissing ? ' জানা নেই বলে লগ্ন/সপ্তম ভাব সূক্ষ্মভাবে দেখা যাচ্ছে না' : ' ও জন্মস্থান ধরে চন্দ্র রাশির সঙ্গে সম্পর্ক-যোগ মিলছে'}।\n\nউপায়: শুক্রবার সাদা মিষ্টি বা সাদা ফুল দান করুন, আর ২১ দিন “ওঁ শুক্রায় নমঃ” ১১ বার জপ করুন। নির্দিষ্ট মুহূর্ত চাইলে সঙ্গীর জন্মতারিখ/সময়/স্থান দিন।';
  }
  if (marriageQuestion && language == 'hi') {
    final windows = _marriageWindows(profile.dateOfBirth);
    return 'आपकी जन्म जानकारी और चंद्र राशि $rashi के आधार पर विवाह का योग धीरे-धीरे मजबूत होता दिखता है।\n\nसंभावित समय: ${windows.join(', ')}। इनमें दूसरा समय थोड़ा अधिक मजबूत लगता है।\n\nकारण: आज की राशि ऊर्जा कहती है कि रिश्ते में जल्दबाजी नहीं, बल्कि परिवार और बातचीत को साफ रखना जरूरी है। जन्म समय${birthTimeMissing ? ' न होने से लग्न/सप्तम भाव सूक्ष्म रूप से नहीं दिख रहा' : ' और जन्म स्थान के आधार पर चंद्र राशि से संबंध योग बन रहा है'}।\n\nउपाय: शुक्रवार को सफेद मिठाई या सफेद फूल दान करें और 21 दिन “ॐ शुक्राय नमः” 11 बार जप करें। सटीक मुहूर्त के लिए साथी की जन्मतिथि/समय/स्थान दें।';
  }
  if (marriageQuestion) {
    final windows = _marriageWindows(profile.dateOfBirth);
    return 'Based on your saved birth profile and Chandra Rashi $rashi, marriage energy looks active but gradual.\n\nLikely windows: ${windows.join(', ')}. The second window looks comparatively stronger.\n\nReason: today’s rashi context favors clear communication and family alignment before a final decision. Since birth time ${birthTimeMissing ? 'is missing, lagna and 7th-house timing need refinement' : 'and place are available, the reading can lean more on Chandra rashi timing'}.\n\nRemedy: offer white sweets or white flowers on Friday and chant “Om Shukraya Namah” 11 times for 21 days. For exact muhurat, share partner DOB/time/place.';
  }
  if (language == 'bn') {
    return 'আপনার কথা বুঝলাম। "$trimmed" নিয়ে $rashi রাশির আজকের ইঙ্গিত বলছে শান্তভাবে এগোনো ভালো। শুভ সময় ${horoscope.luckyTime}; বড় সিদ্ধান্তে তাড়াহুড়ো করবেন না। ভোরে বা সন্ধ্যায় ১১ বার ইষ্টমন্ত্র জপ করুন, আর আগামী ২৪ ঘণ্টা কথাবার্তায় নরম থাকুন।';
  }
  if (language == 'hi') {
    return 'मैं आपकी बात समझ रहा हूं। "$trimmed" के लिए $rashi राशि के आज के संकेत कहते हैं कि शांत होकर कदम बढ़ाना बेहतर रहेगा। शुभ समय ${horoscope.luckyTime} है; बड़ा निर्णय जल्दबाजी में न लें। सुबह या शाम 11 बार इष्ट मंत्र का जप करें और बातचीत नरम रखें।';
  }
  return 'I understand. For "$trimmed", today’s signal for $rashi says to move calmly and avoid rushing a major decision. Your better window today is ${horoscope.luckyTime}. A simple remedy: chant your ishta mantra 11 times in the morning or evening, and keep your words gentle for the next 24 hours.';
}

bool _isMarriageQuestion(String question) {
  final q = question.toLowerCase();
  return [
    'biye',
    'বিয়ে',
    'বিয়ে',
    'shaadi',
    'shadi',
    'marriage',
    'marry',
    'wedding',
    'विवाह',
    'शादी',
  ].any(q.contains);
}

List<String> _marriageWindows(DateTime dob) {
  final now = DateTime.now();
  final age = _ageYears(dob);
  final baseYear =
      now.year +
      (age < 23
          ? 2
          : age < 28
          ? 1
          : 0);
  return [
    'Oct-Dec $baseYear',
    'Feb-May ${baseYear + 1}',
    'Nov-Dec ${baseYear + 1}',
  ];
}

int _ageYears(DateTime dob) {
  final now = DateTime.now();
  var age = now.year - dob.year;
  if (DateTime(now.year, dob.month, dob.day).isAfter(now)) age--;
  return age;
}

String _dateLabel(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String _timeLabel(TimeOfDay time) {
  return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}

class _KaalDrishtiHeader extends StatelessWidget {
  final String language;
  final String imageUrl;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onHistoryTap;

  const _KaalDrishtiHeader({
    required this.language,
    required this.imageUrl,
    required this.onLanguageChanged,
    required this.onHistoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(10, top + 6, 10, 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4B250F), Color(0xFF7A3F16)],
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: const Color(0xFFFFE9B4),
            backgroundImage: NetworkImage(imageUrl),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.tr('KaalDrishti', language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  AppLocalizations.tr('Jyotish guidance', language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .76),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(18),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: language,
                dropdownColor: const Color(0xFF5C2D12),
                iconEnabledColor: Colors.white,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                items: [
                  for (final code in AppLocalizations.supportedLanguageCodes)
                    DropdownMenuItem(
                      value: code,
                      child: Text(AppLocalizations.languageName(code)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) onLanguageChanged(value);
                },
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onHistoryTap,
            icon: const Icon(Icons.history_rounded, color: Colors.white),
            tooltip: AppLocalizations.tr('Chat history', language),
          ),
        ],
      ),
    );
  }
}

enum _AiRole { user, assistant }

class _AiMessage {
  final _AiRole role;
  final String text;

  const _AiMessage({required this.role, required this.text});

  String toJson() => jsonEncode({'role': role.name, 'text': text});

  static _AiMessage? fromJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final text = decoded['text']?.toString().trim();
      final roleText = decoded['role']?.toString();
      if (text == null || text.isEmpty) return null;
      final role = roleText == _AiRole.user.name
          ? _AiRole.user
          : _AiRole.assistant;
      return _AiMessage(role: role, text: text);
    } catch (_) {
      return null;
    }
  }
}

class _ChatBubble extends StatelessWidget {
  final _AiMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final user = message.role == _AiRole.user;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .78,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: user ? const Color(0xFF7A3F16) : Colors.white,
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight: user ? const Radius.circular(3) : null,
            bottomLeft: user ? null : const Radius.circular(3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: user ? Colors.white : PanjikaColors.ink,
            fontSize: 14.5,
            height: 1.38,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _KaalDrishtiBannerAd extends StatelessWidget {
  const _KaalDrishtiBannerAd();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFF1F1F4),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          child: RashiOmAdaptiveBannerAd(
            placement: 'kaal_drishti_chat_composer',
            backgroundColor: Color(0xFFF1F1F4),
            useStandardBanner: true,
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}
