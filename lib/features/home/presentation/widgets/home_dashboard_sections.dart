import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/rashiom_design.dart';
import '../../../horoscope/providers/horoscope_providers.dart';
import '../../../profile/providers/profile_providers.dart';
import '../../../shorts/data/god_profile_images.dart';
import '../../../shorts/data/short_social_service.dart';
import '../../../shorts/data/short_video_service.dart';
import '../../../shorts/presentation/shorts_screen.dart';
import '../../../shorts/presentation/widgets/feed_video_player.dart';
import '../../../shorts/presentation/widgets/short_video_thumbnail.dart';
import 'rashiom_native_ad.dart';

final homeShortVideosProvider = FutureProvider.autoDispose<List<ShortVideo>>((
  ref,
) {
  return ShortVideoService.instance.fetchShortVideos();
});

int _godShortFeedItemCount(int postCount) => postCount + (postCount ~/ 2);

bool _isGodShortFeedAdItem(int index) => (index + 1) % 3 == 0;

int _godShortPostIndexForFeed(int index) => index - ((index + 1) ~/ 3);

/// Tracks scroll state for lazy thumbnails in home/post feeds.
class GodShortsFeedScrollState {
  final bool isScrolling;
  final double scrollOffset;

  const GodShortsFeedScrollState({
    this.isScrolling = false,
    this.scrollOffset = 0,
  });
}

enum GodShortsFeedMode { home, postTab }

List<Widget> godShortsFeedSlivers({
  required String language,
  required List<ShortVideo> videos,
  bool showHeader = true,
  GodShortsFeedScrollState scrollState = const GodShortsFeedScrollState(),
  void Function(int videoId)? onOpenVideo,
  GodShortsFeedMode mode = GodShortsFeedMode.home,
  bool loadFeedAds = true,
}) {
  if (videos.isEmpty) return const [];

  final itemCount = _godShortFeedItemCount(videos.length);
  final slivers = <Widget>[];

  if (showHeader) {
    slivers.add(
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          child: Text(
            _serviceText('Bhakti Shorts', language),
            style: const TextStyle(
              color: rashiOmInk,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  final adDelayBase = mode == GodShortsFeedMode.postTab ? 1800 : 500;
  final adDelayStep = mode == GodShortsFeedMode.postTab ? 1400 : 900;

  slivers.add(
    SliverList.builder(
      itemCount: itemCount,
      addAutomaticKeepAlives: mode == GodShortsFeedMode.home,
      addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        final child = _isGodShortFeedAdItem(index)
            ? loadFeedAds
                  ? _FeedRecyclerNativeAd(
                      key: ValueKey('home_short_ad_$index'),
                      slot: index ~/ 3,
                      loadDelay: Duration(
                        milliseconds: adDelayBase + (index ~/ 3) * adDelayStep,
                      ),
                      throttleLoads: mode == GodShortsFeedMode.postTab,
                    )
                  : const SizedBox(height: 158)
            : _buildFeedPostSlot(
                context: context,
                index: index,
                videos: videos,
                language: language,
                scrollState: scrollState,
                onOpenVideo: onOpenVideo,
              );

        if (index == 0) return child;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1, thickness: 1, color: Color(0xFFECE4F2)),
            child,
          ],
        );
      },
    ),
  );

  return slivers;
}

class _FeedAdLoadGate {
  static int _inflight = 0;
  static const _maxInflight = 1;

  static bool canLoad() => _inflight < _maxInflight;

  static void acquire() {
    _inflight++;
  }

  static void release() {
    if (_inflight > 0) _inflight--;
  }
}

class _FeedRecyclerNativeAd extends StatefulWidget {
  final int slot;
  final Duration loadDelay;
  final bool throttleLoads;

  const _FeedRecyclerNativeAd({
    super.key,
    required this.slot,
    this.loadDelay = Duration.zero,
    this.throttleLoads = false,
  });

  @override
  State<_FeedRecyclerNativeAd> createState() => _FeedRecyclerNativeAdState();
}

class _FeedRecyclerNativeAdState extends State<_FeedRecyclerNativeAd>
    with AutomaticKeepAliveClientMixin {
  static const _verticalPad = 8.0;
  bool _shouldLoad = false;
  bool _gateHeld = false;

  @override
  bool get wantKeepAlive => _shouldLoad;

  @override
  void initState() {
    super.initState();
    unawaited(_armLoad());
  }

  @override
  void dispose() {
    if (_gateHeld) {
      _FeedAdLoadGate.release();
      _gateHeld = false;
    }
    super.dispose();
  }

  Future<void> _armLoad() async {
    await Future<void>.delayed(widget.loadDelay);
    if (!mounted) return;
    if (widget.throttleLoads) {
      while (mounted && !_FeedAdLoadGate.canLoad()) {
        await Future<void>.delayed(const Duration(milliseconds: 450));
      }
      if (!mounted) return;
      _FeedAdLoadGate.acquire();
      _gateHeld = true;
    }
    if (mounted) setState(() => _shouldLoad = true);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (!_shouldLoad) {
      return const SizedBox(height: 332);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: _verticalPad,
        horizontal: 0,
      ),
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppColors.gold, AppColors.primary],
                      ),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sponsored',
                          style: TextStyle(
                            color: rashiOmInk,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'RashiOm',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.mutedInk,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            RashiOmNativeAd(
              key: ValueKey('feed_recycler_ad_${widget.slot}'),
              adUnitId: RashiOmNativeAd.feedRecyclerNativeAdUnitId,
              height: 304,
              layout: 'feed',
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildFeedPostSlot({
  required BuildContext context,
  required int index,
  required List<ShortVideo> videos,
  required String language,
  required GodShortsFeedScrollState scrollState,
  void Function(int videoId)? onOpenVideo,
}) {
  final video = videos[_godShortPostIndexForFeed(index)];

  return RepaintBoundary(
    child: _GodShortRow(
      key: ValueKey('home_short_${video.id}'),
      video: video,
      language: language,
      lazyThumbnail: scrollState.isScrolling,
      onOpenVideo: onOpenVideo,
    ),
  );
}

/// Home + Post tab scroll feed. Videos play only when opened in the reel viewer.
class GodShortsFeedView extends ConsumerStatefulWidget {
  final String language;
  final List<Widget> prefixSlivers;
  final List<Widget> suffixSlivers;
  final GodShortsFeedMode mode;
  final bool showFeedHeader;
  final bool deferFeedAds;
  final double cacheExtent;
  final void Function(int videoId)? onOpenVideo;

  const GodShortsFeedView({
    super.key,
    required this.language,
    this.prefixSlivers = const [],
    this.suffixSlivers = const [],
    this.mode = GodShortsFeedMode.home,
    this.showFeedHeader = true,
    this.deferFeedAds = false,
    this.cacheExtent = 400,
    this.onOpenVideo,
  });

  @override
  ConsumerState<GodShortsFeedView> createState() => _GodShortsFeedViewState();
}

/// Post tab wrapper around [GodShortsFeedView].
class GodShortsSection extends ConsumerWidget {
  final String language;

  const GodShortsSection({super.key, required this.language});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GodShortsFeedView(
      language: language,
      mode: GodShortsFeedMode.postTab,
      showFeedHeader: false,
      deferFeedAds: true,
      cacheExtent: 320,
      suffixSlivers: const [SliverToBoxAdapter(child: SizedBox(height: 24))],
    );
  }
}

class _GodShortsFeedViewState extends ConsumerState<GodShortsFeedView> {
  final _scrollController = ScrollController();
  Timer? _scrollIdleTimer;
  bool _isScrolling = false;
  bool _feedAdsReady = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollIdleTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    _scrollIdleTimer?.cancel();
    if (!_isScrolling && mounted) {
      setState(() => _isScrolling = true);
    }
    _scrollIdleTimer = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      setState(() => _isScrolling = false);
    });
  }

  void _onScrollSettled() {
    if (widget.deferFeedAds && !_feedAdsReady && mounted) {
      setState(() => _feedAdsReady = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final videosAsync = ref.watch(homeShortVideosProvider);
    final videos = videosAsync.valueOrNull?.isNotEmpty == true
        ? videosAsync.valueOrNull!
        : ShortVideoService.fallbackVideos;

    final scrollState = GodShortsFeedScrollState(
      isScrolling: _isScrolling,
      scrollOffset: _scrollController.hasClients ? _scrollController.offset : 0,
    );

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification ||
            notification is ScrollStartNotification) {
          _onScroll();
        } else if (notification is ScrollEndNotification) {
          _onScrollSettled();
        }
        return false;
      },
      child: CustomScrollView(
        controller: _scrollController,
        cacheExtent: widget.cacheExtent,
        slivers: [
          ...widget.prefixSlivers,
          ...godShortsFeedSlivers(
            language: widget.language,
            videos: videos,
            showHeader: widget.showFeedHeader,
            scrollState: scrollState,
            mode: widget.mode,
            loadFeedAds: !widget.deferFeedAds || _feedAdsReady,
            onOpenVideo:
                widget.onOpenVideo ??
                (id) {
                  AdService.instance.showNaturalBreakInterstitial(
                    placement: 'home_short_open',
                    everyActions: 5,
                    onComplete: () async {
                      if (!context.mounted) return;
                      openGodShortReel(
                        context,
                        videos: videos,
                        videoId: id,
                        language: widget.language,
                      );
                    },
                  );
                },
          ),
          ...widget.suffixSlivers,
        ],
      ),
    );
  }
}

class HomeBottomFeatureRow extends ConsumerWidget {
  const HomeBottomFeatureRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final horoscope = ref.watch(todaysHoroscopeProvider);
    final isPremium = ref.watch(profileProvider).isPremium;

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: HomeServicesSection(),
        ),
        const SizedBox(height: 12),
        GodShortsSection(language: language),
        if (!isPremium) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: HomePremiumCard(language: language),
          ),
        ],
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            AppLocalizations.tr(horoscope.affirmation, language),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.mutedInk,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class HomeServicesSection extends ConsumerWidget {
  const HomeServicesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    const services = [
      _Service(
        'Kundli',
        '/kundli',
        Icons.donut_large_rounded,
        Color(0xFF7341C4),
      ),
      _Service(
        'Matchmaking',
        '/matchmaking',
        Icons.favorite_rounded,
        AppColors.rose,
      ),
      _Service(
        'Muhurat',
        '/panchang',
        Icons.schedule_rounded,
        AppColors.saffron,
      ),
      _Service(
        'Tarot',
        '/horoscope',
        Icons.auto_awesome_rounded,
        AppColors.gold,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x22D99A24)),
        boxShadow: [
          BoxShadow(
            color: rashiOmInk.withValues(alpha: .04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _serviceText('Special Services', language),
            style: const TextStyle(
              color: rashiOmInk,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            itemCount: services.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisExtent: 58,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemBuilder: (context, index) {
              final service = services[index];
              return InkWell(
                onTap: () {
                  AdService.instance.showNaturalBreakInterstitial(
                    placement: 'home_service_${service.label}',
                    everyActions: 4,
                    onComplete: () async {
                      if (context.mounted) context.go(service.path);
                    },
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: service.color.withValues(alpha: .12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(service.icon, color: service.color, size: 17),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _serviceText(service.label, language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: rashiOmInk,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

String _deityName(String deity, String language) {
  final value = deity.trim();
  if (value.isEmpty) return _serviceText('Bhakti', language);
  return _serviceText(value, language);
}

String _serviceText(String text, String language) {
  const values = {
    'hi': {
      'Special Services': 'विशेष सेवाएं',
      'Kundli': 'कुंडली',
      'Matchmaking': 'मिलान',
      'Muhurat': 'मुहूर्त',
      'Tarot': 'टैरो',
      'God Shorts': 'देव शॉर्ट्स',
      'Bhakti Shorts': 'भक्ति शॉर्ट्स',
      'Watch now': 'अभी देखें',
      'Like': 'लाइक',
      'Comment': 'टिप्पणी',
      'Share': 'शेयर',
      'Comments': 'टिप्पणियाँ',
      'RashiOm': 'राशिओम',
      'Mahadev': 'महादेव',
      'Shiva': 'शिव',
      'Krishna Radha': 'कृष्ण राधा',
      'Krishna': 'कृष्ण',
      'Ganesh': 'गणेश',
      'Ganesha': 'गणेश',
      'Hanuman': 'हनुमान',
      'Durga Maa': 'दुर्गा माँ',
      'Shri Ram': 'श्री राम',
      'Bhakti': 'भक्ति',
      '2 hours ago': '२ घंटे पहले',
      'Write a comment...': 'टिप्पणी लिखें...',
    },
    'bn': {
      'Special Services': 'বিশেষ পরিষেবা',
      'Kundli': 'কুণ্ডলী',
      'Matchmaking': 'মিলন',
      'Muhurat': 'মুহূর্ত',
      'Tarot': 'ট্যারট',
      'God Shorts': 'দেব শর্টস',
      'Bhakti Shorts': 'ভক্তি শর্টস',
      'Watch now': 'এখন দেখুন',
      'Like': 'লাইক',
      'Comment': 'মন্তব্য',
      'Share': 'শেয়ার',
      'Comments': 'মন্তব্য',
      'RashiOm': 'রাশিওম',
      'Mahadev': 'মহাদেব',
      'Shiva': 'শিব',
      'Krishna Radha': 'কৃষ্ণ রাধা',
      'Krishna': 'কৃষ্ণ',
      'Ganesh': 'গণেশ',
      'Ganesha': 'গণেশ',
      'Hanuman': 'হনুমান',
      'Durga Maa': 'দুর্গা মা',
      'Shri Ram': 'শ্রী রাম',
      'Bhakti': 'ভক্তি',
      '2 hours ago': '২ ঘণ্টা আগে',
      'Write a comment...': 'মন্তব্য লিখুন...',
    },
    'mr': {
      'Special Services': 'विशेष सेवा',
      'Kundli': 'कुंडली',
      'Matchmaking': 'जोडी जुळवा',
      'Muhurat': 'मुहूर्त',
      'Tarot': 'टॅरो',
      'God Shorts': 'देव शॉर्ट्स',
      'Watch now': 'आता पहा',
    },
    'gu': {
      'Special Services': 'વિશેષ સેવાઓ',
      'Kundli': 'કુંડળી',
      'Matchmaking': 'મિલાન',
      'Muhurat': 'મુહૂર્ત',
      'Tarot': 'ટેરોટ',
      'God Shorts': 'દેવ શોર્ટ્સ',
      'Watch now': 'હમણાં જુઓ',
    },
    'ta': {
      'Special Services': 'சிறப்பு சேவைகள்',
      'Kundli': 'ஜாதகம்',
      'Matchmaking': 'பொருத்தம்',
      'Muhurat': 'முகூர்த்தம்',
      'Tarot': 'டாரோ',
      'God Shorts': 'தெய்வ குறும்படங்கள்',
      'Watch now': 'இப்போது பார்க்க',
    },
    'te': {
      'Special Services': 'ప్రత్యేక సేవలు',
      'Kundli': 'కుండలి',
      'Matchmaking': 'మ్యాచ్ మేకింగ్',
      'Muhurat': 'ముహూర్తం',
      'Tarot': 'టారో',
      'God Shorts': 'దేవుడి షార్ట్స్',
      'Watch now': 'ఇప్పుడే చూడండి',
    },
    'kn': {
      'Special Services': 'ವಿಶೇಷ ಸೇವೆಗಳು',
      'Kundli': 'ಕುಂಡಲಿ',
      'Matchmaking': 'ಹೊಂದಾಣಿಕೆ',
      'Muhurat': 'ಮುಹೂರ್ತ',
      'Tarot': 'ಟ್ಯಾರೋ',
      'God Shorts': 'ದೇವ ಶಾರ್ಟ್ಸ್',
      'Watch now': 'ಈಗ ನೋಡಿ',
    },
    'ml': {
      'Special Services': 'പ്രത്യേക സേവനങ്ങൾ',
      'Kundli': 'കുണ്ടലി',
      'Matchmaking': 'മാച്ച്മേക്കിംഗ്',
      'Muhurat': 'മുഹൂർത്തം',
      'Tarot': 'ടാരോ',
      'God Shorts': 'ദൈവ ഷോർട്സ്',
      'Watch now': 'ഇപ്പോൾ കാണുക',
    },
    'pa': {
      'Special Services': 'ਖਾਸ ਸੇਵਾਵਾਂ',
      'Kundli': 'ਕੁੰਡਲੀ',
      'Matchmaking': 'ਮਿਲਾਨ',
      'Muhurat': 'ਮੁਹੂਰਤ',
      'Tarot': 'ਟੈਰੋ',
      'God Shorts': 'ਦੇਵ ਸ਼ਾਰਟਸ',
      'Watch now': 'ਹੁਣ ਵੇਖੋ',
    },
    'or': {
      'Special Services': 'ବିଶେଷ ସେବା',
      'Kundli': 'କୁଣ୍ଡଳୀ',
      'Matchmaking': 'ମ୍ୟାଚମେକିଂ',
      'Muhurat': 'ମୁହୂର୍ତ୍ତ',
      'Tarot': 'ଟାରୋ',
      'God Shorts': 'ଦେବ ଶର୍ଟସ୍',
      'Watch now': 'ଏବେ ଦେଖନ୍ତୁ',
    },
  };
  return values[language]?[text] ?? text;
}

class _GodShortRow extends StatefulWidget {
  final ShortVideo video;
  final String language;
  final bool lazyThumbnail;
  final void Function(int videoId)? onOpenVideo;

  const _GodShortRow({
    super.key,
    required this.video,
    required this.language,
    this.lazyThumbnail = false,
    this.onOpenVideo,
  });

  @override
  State<_GodShortRow> createState() => _GodShortRowState();
}

class _GodShortRowState extends State<_GodShortRow> {
  late int _likes = widget.video.likesCount;
  late int _saves = widget.video.savesCount;
  late int _comments = widget.video.commentsCount;
  bool _liked = false;
  bool _autoPlayActive = false;
  ScrollPosition? _scrollPosition;
  Timer? _visibilityTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateVisibility());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextPosition = Scrollable.maybeOf(context)?.position;
    if (identical(nextPosition, _scrollPosition)) return;
    _scrollPosition?.removeListener(_handleScrollPositionChanged);
    _scrollPosition = nextPosition;
    _scrollPosition?.addListener(_handleScrollPositionChanged);
  }

  @override
  void didUpdateWidget(covariant _GodShortRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.id != widget.video.id) {
      _likes = widget.video.likesCount;
      _saves = widget.video.savesCount;
      _comments = widget.video.commentsCount;
      _liked = false;
      _autoPlayActive = false;
    }
    if (oldWidget.lazyThumbnail != widget.lazyThumbnail ||
        oldWidget.video.id != widget.video.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateVisibility());
    }
  }

  @override
  void dispose() {
    _visibilityTimer?.cancel();
    _scrollPosition?.removeListener(_handleScrollPositionChanged);
    super.dispose();
  }

  void _handleScrollPositionChanged() {
    if (_autoPlayActive && mounted) {
      setState(() => _autoPlayActive = false);
    }
    _visibilityTimer?.cancel();
    _visibilityTimer = Timer(
      const Duration(milliseconds: 260),
      () => _updateVisibility(),
    );
  }

  void _updateVisibility() {
    if (!mounted || widget.lazyThumbnail) {
      if (_autoPlayActive && mounted) setState(() => _autoPlayActive = false);
      return;
    }
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;
    final top = renderObject.localToGlobal(Offset.zero).dy;
    final height = renderObject.size.height;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final bottom = top + height;
    final visibleTop = top.clamp(0.0, screenHeight);
    final visibleBottom = bottom.clamp(0.0, screenHeight);
    final visibleHeight = (visibleBottom - visibleTop).clamp(0.0, height);
    final visibleFraction = height <= 0 ? 0.0 : visibleHeight / height;
    final center = top + (height / 2);
    final targetCenter = screenHeight * .52;
    final centerDistance = (center - targetCenter).abs();
    final shouldPlay =
        visibleFraction >= .62 && centerDistance < screenHeight * .30;
    if (shouldPlay != _autoPlayActive && mounted) {
      setState(() => _autoPlayActive = shouldPlay);
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final language = widget.language;
    final title = _postTitle(video, language);
    final deityName = _deityName(video.deity, language);
    final timeAgo = _serviceText('2 hours ago', language);

    return ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                GodProfileAvatar(deity: video.deity, size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deityName,
                        style: const TextStyle(
                          color: rashiOmInk,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '$deityName · $timeAgo',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.mutedInk,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.public_rounded,
                            color: AppColors.mutedInk,
                            size: 14,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (title.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: rashiOmInk,
                  fontSize: 16,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          GestureDetector(
            onTap: () {
              final open = widget.onOpenVideo;
              if (open != null) {
                open(video.id);
              } else {
                context.go('/shorts?video=${video.id}');
              }
            },
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ShortVideoThumbnail(
                    video: video,
                    deferLoad: widget.lazyThumbnail,
                    fallback: const _GodShortFallbackThumb(),
                  ),
                  FeedVideoPlayer(
                    video: video,
                    active: _autoPlayActive && !widget.lazyThumbnail,
                    fallback: const SizedBox.shrink(),
                  ),
                  if (!_autoPlayActive)
                    const Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0x99000000),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 42,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                const _ReactionDot(
                  color: Color(0xFF1877F2),
                  icon: Icons.thumb_up,
                ),
                const _ReactionDot(
                  color: Color(0xFFFFC83D),
                  icon: Icons.auto_awesome,
                ),
                const _ReactionDot(
                  color: Color(0xFFFF4B75),
                  icon: Icons.favorite,
                ),
                const SizedBox(width: 7),
                Text(
                  _count(_likes + _saves),
                  style: const TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.remove_red_eye_outlined,
                  color: AppColors.mutedInk,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  _count(video.viewsCount),
                  style: const TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${_count(_comments)} ${_serviceText('Comments', language)}',
                  style: const TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                _GodShortPostAction(
                  icon: _liked
                      ? Icons.thumb_up_alt_rounded
                      : Icons.thumb_up_alt_outlined,
                  label: _serviceText('Like', language),
                  active: _liked,
                  onTap: _likePost,
                ),
                _GodShortPostAction(
                  icon: Icons.mode_comment_outlined,
                  label: _serviceText('Comment', language),
                  onTap: _commentPost,
                ),
                _GodShortPostAction(
                  icon: FontAwesomeIcons.whatsapp,
                  label: _serviceText('Share', language),
                  active: false,
                  activeColor: const Color(0xFF25D366),
                  onTap: _sharePostToWhatsApp,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _postTitle(ShortVideo video, String language) {
    final caption = video.displayCaption.trim();
    if (caption.isEmpty) return _deityName(video.deity, language);
    final localized = AppLocalizations.tr(caption, language);
    return localized == caption ? caption : localized;
  }

  void _likePost() {
    if (_liked) return;
    setState(() {
      _liked = true;
      _likes += 1;
    });
  }

  void _commentPost() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _HomeCommentSheet(
        language: widget.language,
        onSubmit: (text) async {
          final submitted = text.trim();
          if (submitted.isEmpty) return;
          await _submitComment(submitted);
          if (!mounted) return;
          setState(() => _comments += 1);
        },
      ),
    );
  }

  Future<void> _submitComment(String text) async {
    final prefs = await SharedPreferences.getInstance();
    final author = prefs.getString('profile_name')?.trim();
    final authorName = author?.isNotEmpty == true ? author! : 'RashiOm User';
    try {
      await ShortSocialService.instance.postComment(
        videoId: widget.video.id,
        authorName: authorName,
        body: text,
      );
    } catch (_) {
      await _storeLocalComment(text, authorName);
    }
  }

  Future<void> _storeLocalComment(String text, String authorName) async {
    final prefs = await SharedPreferences.getInstance();
    final value = {
      'author': authorName,
      'text': text,
      'video_id': widget.video.id,
      'created_at': DateTime.now().toIso8601String(),
    };
    final key = 'short_comments_${widget.video.id}';
    final comments = prefs.getStringList(key) ?? <String>[];
    comments.add(jsonEncode(value));
    await prefs.setStringList(key, comments);
  }

  Future<void> _sharePostToWhatsApp() async {
    final title = _postTitle(widget.video, widget.language);
    final text =
        '$title\n\nDownload RashiOm:\nhttps://play.google.com/store/apps/details?id=com.rashiom.dailyrashifal';
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    await SharePlus.instance.share(
      ShareParams(
        title: 'RashiOm',
        subject: widget.video.title,
        text: text,
        sharePositionOrigin: origin,
      ),
    );
  }

  String _count(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return '$value';
  }
}

class _HomeCommentSheet extends StatefulWidget {
  final String language;
  final Future<void> Function(String text) onSubmit;

  const _HomeCommentSheet({required this.language, required this.onSubmit});

  @override
  State<_HomeCommentSheet> createState() => _HomeCommentSheetState();
}

class _HomeCommentSheetState extends State<_HomeCommentSheet> {
  late final TextEditingController _controller = TextEditingController();
  bool _posting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _posting) return;
    setState(() => _posting = true);
    try {
      await widget.onSubmit(text);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _serviceText('Comments', widget.language),
              style: const TextStyle(
                color: rashiOmInk,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: true,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => unawaited(_submit()),
              decoration: InputDecoration(
                hintText: _serviceText('Write a comment...', widget.language),
                filled: true,
                fillColor: const Color(0xFFF6F1FA),
                suffixIcon: IconButton(
                  onPressed: _posting ? null : () => unawaited(_submit()),
                  icon: _posting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactionDot extends StatelessWidget {
  final Color color;
  final IconData icon;

  const _ReactionDot({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: 1.4),
      ),
      child: Icon(icon, color: Colors.white, size: 11),
    );
  }
}

class _GodShortPostAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color? activeColor;
  final VoidCallback onTap;

  const _GodShortPostAction({
    required this.icon,
    required this.label,
    this.active = false,
    this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active
        ? (activeColor ?? AppColors.primary)
        : (activeColor ?? AppColors.mutedInk);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GodShortFallbackThumb extends StatelessWidget {
  const _GodShortFallbackThumb();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFD76A), Color(0xFF7A2EE6)],
        ),
      ),
      child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 34),
    );
  }
}

class DailyRemedyCard extends ConsumerWidget {
  const DailyRemedyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final horoscope = ref.watch(todaysHoroscopeProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF3D6), Color(0xFFFFFAF1)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: .32)),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.saffron.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Color(0xFFC47400),
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.tr('Remedies', language),
                  style: const TextStyle(
                    color: rashiOmInk,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.tr(horoscope.affirmation, language),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 11,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFE27A), Color(0xFFFFB51E)],
                      ),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => context.go('/remedies'),
                        borderRadius: BorderRadius.circular(99),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Center(
                            child: Text(
                              '${AppLocalizations.tr('More remedies', language)} →',
                              style: const TextStyle(
                                color: rashiOmInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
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
    );
  }
}

class HomePremiumCard extends StatelessWidget {
  final String language;

  const HomePremiumCard({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    return DarkAstroPanel(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.tr('Premium - Detailed Horoscope', language),
            style: const TextStyle(
              color: Color(0xFFFFD76A),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          for (final point in [
            'Detailed and accurate horoscope',
            'Birth chart analysis',
            'Special astrological advice',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFFFFD76A),
                    size: 15,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.tr(point, language),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .88),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFE27A), Color(0xFFFFB51E)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.go('/premium'),
                  borderRadius: BorderRadius.circular(12),
                  child: Center(
                    child: Text(
                      '${AppLocalizations.tr('Update now', language)} →',
                      style: const TextStyle(
                        color: rashiOmInk,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Service {
  final String label;
  final String path;
  final IconData icon;
  final Color color;

  const _Service(this.label, this.path, this.icon, this.color);
}
