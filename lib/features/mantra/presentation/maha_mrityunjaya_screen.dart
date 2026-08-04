import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/remote_media_cache.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/providers/profile_providers.dart';

class MahaMrityunjayaScreen extends ConsumerStatefulWidget {
  const MahaMrityunjayaScreen({
    super.key,
    this.titleKey = 'Maha Mritunjaya Mantra',
    this.audioUrl = _mahaAudioUrl,
    this.motionUrl = _mahaGifUrl,
    this.backgroundAsset = 'assets/maha.png',
    this.audioFileName = 'maha_mantra.mp3',
    this.lyricLines = _mahaLyrics,
    this.lyricRepeats = 108,
    this.bannerPlacement = 'maha_mrityunjaya',
  });

  final String titleKey;
  final String audioUrl;
  final String motionUrl;
  final String backgroundAsset;
  final String audioFileName;
  final List<String> lyricLines;
  final int lyricRepeats;
  final String bannerPlacement;

  @override
  ConsumerState<MahaMrityunjayaScreen> createState() =>
      _MahaMrityunjayaScreenState();
}

class HanumanChalisaScreen extends MahaMrityunjayaScreen {
  const HanumanChalisaScreen({super.key})
    : super(
        titleKey: 'Hanuman Chalisa',
        audioUrl: _hanumanChalisaAudioUrl,
        motionUrl: _hanumanChalisaVideoUrl,
        backgroundAsset: 'assets/honuman.jpg',
        audioFileName: 'hanuman_chalisa.mp3',
        lyricLines: _hanumanChalisaLyrics,
        lyricRepeats: 1,
        bannerPlacement: 'hanuman_chalisa',
      );
}

const _mahaAudioUrl =
    'https://pub-dcde76b37ea647b6ae57fba75057625f.r2.dev/MAHA%20MRITYUNJAYA%20MANTRA%20108%20TIMES%20CHANTING%20%20MOST%20POWERFUL%20SHIVA%20MANTRA%20%20REMOVES%20NEGATIVE%20ENERGIES.mp3';
const _mahaGifUrl =
    'https://pub-dcde76b37ea647b6ae57fba75057625f.r2.dev/vidssave.com%20Lord%20Shiva%20Status%EF%94%A5%EF%95%89%EF%B8%8F%20720p-2.gif';
const _mahaLyrics = [
  'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्।',
  'उर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात्॥',
];
const _hanumanChalisaAudioUrl =
    'https://pub-dcde76b37ea647b6ae57fba75057625f.r2.dev/Hanuman%20Chalisa%20I%20GULSHAN%20KUMAR%20I%20HARIHARAN%20I%20Hindi%20English%20Lyrics%20I%20Lyrical%20Video.mp3';
const _hanumanChalisaVideoUrl =
    'https://pub-dcde76b37ea647b6ae57fba75057625f.r2.dev/1785085143720043.mp4';
const _hanumanChalisaLyrics = [
  '॥ दोहा ॥',
  'श्रीगुरु चरन सरोज रज, निज मनु मुकुरु सुधारि।',
  'बरनऊँ रघुबर बिमल जसु, जो दायकु फल चारि॥',
  'बुद्धिहीन तनु जानिके, सुमिरौं पवन-कुमार।',
  'बल बुद्धि विद्या देहु मोहिं, हरहु कलेस बिकार॥',
  '॥ चौपाई ॥',
  'जय हनुमान ज्ञान गुन सागर।',
  'जय कपीस तिहुँ लोक उजागर॥',
  'रामदूत अतुलित बल धामा।',
  'अंजनि-पुत्र पवनसुत नामा॥',
  'महाबीर बिक्रम बजरंगी।',
  'कुमति निवार सुमति के संगी॥',
  'कंचन बरन बिराज सुबेसा।',
  'कानन कुंडल कुंचित केसा॥',
  'हाथ बज्र औ ध्वजा बिराजै।',
  'काँधे मूँज जनेऊ साजै॥',
  'शंकर सुवन केसरी नंदन।',
  'तेज प्रताप महा जग वंदन॥',
  'विद्यावान गुनी अति चातुर।',
  'राम काज करिबे को आतुर॥',
  'प्रभु चरित्र सुनिबे को रसिया।',
  'राम लखन सीता मन बसिया॥',
];

class _MahaMrityunjayaScreenState extends ConsumerState<MahaMrityunjayaScreen> {
  final _player = AudioPlayer();
  bool _playing = false;
  bool _loading = false;
  bool _seeking = false;
  bool _autoStarted = false;
  bool _controlsVisible = true;
  double _seekValue = 0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _audioPath;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<void>? _completeSub;

  late final List<String> _subtitleLines;

  @override
  void initState() {
    super.initState();
    _subtitleLines = List.generate(
      widget.lyricRepeats * widget.lyricLines.length,
      (index) => widget.lyricLines[index % widget.lyricLines.length],
    );
    _player.setReleaseMode(ReleaseMode.stop);
    _positionSub = _player.onPositionChanged.listen((value) {
      if (!mounted || _seeking) return;
      setState(() => _position = value);
    });
    _durationSub = _player.onDurationChanged.listen((value) {
      if (!mounted) return;
      setState(() => _duration = value);
    });
    _completeSub = _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _playing = false;
        _controlsVisible = true;
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_prepareMedia());
    });
  }

  Future<void> _configureAudio() async {
    await AudioPlayer.global.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: {AVAudioSessionOptions.mixWithOthers},
        ),
      ),
    );
    await _player.setPlayerMode(PlayerMode.mediaPlayer);
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _prepareMedia() async {
    unawaited(_cacheAudio());
    await _configureAudio();
    if (!mounted) return;
    await _startPlayback(auto: true, forceNetwork: true);
  }

  Future<void> _cacheAudio() async {
    try {
      final audioFile = await RemoteMediaCache.getFile(
        url: widget.audioUrl,
        fileName: widget.audioFileName,
      );
      if (mounted) setState(() => _audioPath = audioFile.path);
    } catch (_) {}
  }

  int get _currentLineIndex {
    if (_duration <= Duration.zero) return 0;
    final progress =
        _position.inMilliseconds / _duration.inMilliseconds.clamp(1, 1 << 30);
    return (progress * _subtitleLines.length).floor().clamp(
      0,
      _subtitleLines.length - 1,
    );
  }

  Future<void> _playSource({bool forceNetwork = false}) async {
    if (_position > Duration.zero &&
        _duration > Duration.zero &&
        _playing == false) {
      await _player.resume();
      return;
    }
    if (!forceNetwork && _audioPath != null) {
      await _player.play(DeviceFileSource(_audioPath!));
      return;
    }
    await _player.play(UrlSource(widget.audioUrl));
  }

  Future<void> _startPlayback({
    bool auto = false,
    bool forceNetwork = false,
  }) async {
    if (_playing || _loading) return;
    if (auto && _autoStarted) return;
    if (auto) _autoStarted = true;

    setState(() => _loading = true);
    try {
      await _playSource(forceNetwork: forceNetwork);
      if (mounted) {
        setState(() {
          _playing = true;
          _loading = false;
          _controlsVisible = false;
        });
      }
    } catch (_) {
      if (!forceNetwork) {
        try {
          await _playSource(forceNetwork: true);
          if (mounted) {
            setState(() {
              _playing = true;
              _loading = false;
              _controlsVisible = false;
            });
          }
          return;
        } catch (_) {}
      }
      if (mounted) {
        setState(() => _loading = false);
        if (!auto) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Could not play audio')));
        }
      }
    }
  }

  Future<void> _togglePlayback() async {
    if (_playing) {
      await _player.pause();
      setState(() {
        _playing = false;
        _controlsVisible = true;
      });
      return;
    }
    await _startPlayback();
  }

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    context.go('/');
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
  }

  Future<void> _seekRelative(int seconds) async {
    if (_duration <= Duration.zero) return;
    final target = _position + Duration(seconds: seconds);
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > _duration ? _duration : target);
    await _player.seek(clamped);
    if (mounted) setState(() => _position = clamped);
  }

  Future<void> _seekTo(Duration target) async {
    if (_duration <= Duration.zero) return;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > _duration ? _duration : target);
    await _player.seek(clamped);
    if (mounted) {
      setState(() {
        _position = clamped;
        _seeking = false;
      });
    }
  }

  String _format(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  TextStyle _subtitleStyle(
    String language, {
    required double opacity,
    required double size,
    FontWeight weight = FontWeight.w600,
  }) {
    return PanjikaFonts.forLanguage(
      language,
      size: size,
      weight: weight,
      color: Colors.white.withValues(alpha: opacity),
      height: 1.5,
    ).copyWith(
      shadows: const [
        Shadow(color: Colors.black87, blurRadius: 10, offset: Offset(0, 1)),
      ],
    );
  }

  Widget _subtitleLine(String text, TextStyle style, {Key? key}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }

  Widget _backgroundImage(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          widget.backgroundAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => ColoredBox(
            color: PanjikaColors.purpleDeep,
            child: Icon(
              Icons.self_improvement_rounded,
              size: 96,
              color: Colors.white.withValues(alpha: .65),
            ),
          ),
        ),
        IgnorePointer(child: _RemoteMotionBackground(url: widget.motionUrl)),
      ],
    );
  }

  Widget _compactControls(String language) {
    final sliderMax = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds.toDouble()
        : 1.0;
    final sliderValue = _seeking
        ? _seekValue
        : _position.inMilliseconds.clamp(0, sliderMax.toInt()).toDouble();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.28),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 5,
                    ),
                    overlayShape: SliderComponentShape.noOverlay,
                    activeTrackColor: Colors.white,
                    inactiveTrackColor: Colors.white.withValues(alpha: .24),
                    thumbColor: Colors.white,
                  ),
                  child: Slider(
                    min: 0,
                    max: sliderMax,
                    value: sliderValue.clamp(0, sliderMax),
                    onChangeStart: _duration > Duration.zero
                        ? (_) => setState(() {
                            _seeking = true;
                            _seekValue = sliderValue;
                          })
                        : null,
                    onChanged: _duration > Duration.zero
                        ? (value) => setState(() => _seekValue = value)
                        : null,
                    onChangeEnd: _duration > Duration.zero
                        ? (value) =>
                              _seekTo(Duration(milliseconds: value.round()))
                        : null,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      _format(_position),
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      onPressed: _duration > Duration.zero
                          ? () => _seekRelative(-10)
                          : null,
                      icon: const Icon(Icons.replay_10_rounded, size: 22),
                      color: Colors.white,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      onPressed: _duration > Duration.zero
                          ? () => _seekRelative(10)
                          : null,
                      icon: const Icon(Icons.forward_10_rounded, size: 22),
                      color: Colors.white,
                    ),
                    const Spacer(),
                    Text(
                      _duration > Duration.zero ? _format(_duration) : '--:--',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _togglePlayback,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      disabledBackgroundColor: Colors.white.withValues(
                        alpha: .6,
                      ),
                      disabledForegroundColor: Colors.black54,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    icon: Icon(
                      _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 20,
                      color: Colors.black,
                    ),
                    label: Text(
                      _playing
                          ? AppLocalizations.tr('Pause', language)
                          : AppLocalizations.tr('Play mantra', language),
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 13,
                        weight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final title = AppLocalizations.tr(widget.titleKey, language);
    final lineIndex = _currentLineIndex;
    final previousLine = lineIndex > 0 ? _subtitleLines[lineIndex - 1] : null;
    final currentLine = _subtitleLines[lineIndex];
    final nextLine = lineIndex < _subtitleLines.length - 1
        ? _subtitleLines[lineIndex + 1]
        : null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _backgroundImage(context),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: .22),
                  Colors.transparent,
                  Colors.black.withValues(alpha: .16),
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 2, 12, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _goBack,
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              PanjikaFonts.forLanguage(
                                language,
                                size: 18,
                                weight: FontWeight.w800,
                                color: Colors.white,
                              ).copyWith(
                                height: 1.2,
                                shadows: const [
                                  Shadow(color: Colors.black54, blurRadius: 6),
                                ],
                              ),
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggleControls,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (previousLine != null)
                            _subtitleLine(
                              previousLine,
                              _subtitleStyle(language, opacity: 0.28, size: 14),
                            ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 320),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            child: _subtitleLine(
                              currentLine,
                              _subtitleStyle(
                                language,
                                opacity: 0.96,
                                size: 20,
                                weight: FontWeight.w700,
                              ),
                              key: ValueKey(lineIndex),
                            ),
                          ),
                          if (nextLine != null)
                            _subtitleLine(
                              nextLine,
                              _subtitleStyle(language, opacity: 0.28, size: 14),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) => SizeTransition(
                    sizeFactor: animation,
                    axisAlignment: -1,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: _controlsVisible
                      ? KeyedSubtree(
                          key: const ValueKey('controls'),
                          child: _compactControls(language),
                        )
                      : const SizedBox.shrink(key: ValueKey('hidden')),
                ),
                RashiOmAdaptiveBannerAd(
                  key: const ValueKey('mantra_banner'),
                  adUnitId:
                      RashiOmAdaptiveBannerAd.mantraAdaptiveBannerAdUnitId,
                  placement: widget.bannerPlacement,
                  backgroundColor: Color(0xFFF5F5F5),
                  useStandardBanner: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RemoteMotionBackground extends StatefulWidget {
  const _RemoteMotionBackground({required this.url});

  final String url;

  @override
  State<_RemoteMotionBackground> createState() =>
      _RemoteMotionBackgroundState();
}

class _RemoteMotionBackgroundState extends State<_RemoteMotionBackground> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..loadHtmlString(_htmlFor(widget.url));
  }

  static String _htmlFor(String url) {
    final encoded = url
        .replaceAll('&', '&amp;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
    final isVideo = url.toLowerCase().split('?').first.endsWith('.mp4');
    final media = isVideo
        ? '<video src="$encoded" autoplay loop muted playsinline></video>'
        : '<img src="$encoded" alt="" />';
    return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<style>
  html, body {
    margin: 0;
    padding: 0;
    width: 100%;
    height: 100%;
    overflow: hidden;
    background: transparent;
  }
  img, video {
    position: fixed;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
    display: block;
  }
</style>
</head>
<body>
  $media
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}
