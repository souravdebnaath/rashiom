import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/app_localizations.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/god_profile_images.dart';
import '../data/short_comment_service.dart';
import '../data/short_social_service.dart';
import '../data/short_video_export_service.dart';
import '../data/short_video_service.dart';
import 'widgets/short_video_thumbnail.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';

const _shellBottomBarHeight = 66.0;

final _shortVideosProvider = FutureProvider.autoDispose<List<ShortVideo>>((
  ref,
) {
  return ShortVideoService.instance.fetchShortVideos();
});

void openGodShortReel(
  BuildContext context, {
  required List<ShortVideo> videos,
  required int videoId,
  required String language,
}) {
  Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _ShortsReelsViewer(
        videos: videos,
        initialVideoId: videoId,
        language: language,
        showBackButton: true,
        embeddedInShell: false,
      ),
    ),
  );
}

void _leaveShorts(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
    return;
  }
  context.go('/');
}

class ShortsScreen extends ConsumerWidget {
  final int? initialVideoId;

  const ShortsScreen({super.key, this.initialVideoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final videosAsync = ref.watch(_shortVideosProvider);
    final videos = videosAsync.valueOrNull?.isNotEmpty == true
        ? videosAsync.valueOrNull!
        : ShortVideoService.fallbackVideos;

    if (videosAsync.isLoading && videos.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    if (videos.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            AppLocalizations.tr('Post', language),
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return _ShortsReelsViewer(
      videos: videos,
      initialVideoId: initialVideoId,
      language: language,
      showBackButton: false,
      embeddedInShell: true,
    );
  }
}

class _ShortsReelsViewer extends StatefulWidget {
  final List<ShortVideo> videos;
  final int? initialVideoId;
  final String language;
  final bool showBackButton;
  final bool embeddedInShell;

  const _ShortsReelsViewer({
    required this.videos,
    required this.initialVideoId,
    required this.language,
    this.showBackButton = false,
    this.embeddedInShell = false,
  });

  @override
  State<_ShortsReelsViewer> createState() => _ShortsReelsViewerState();
}

class _ShortsReelsViewerState extends State<_ShortsReelsViewer> {
  late final PageController _pageController;
  VideoPlayerController? _controller;
  int _activeIndex = 0;
  int _switchGen = 0;
  bool _ready = false;
  bool _ignorePageChange = true;

  @override
  void initState() {
    super.initState();
    _activeIndex = _pageForInitialVideo();
    _pageController = PageController(initialPage: _activeIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ignorePageChange = false;
      if (mounted) unawaited(_activate(_activeIndex));
    });
  }

  @override
  void didUpdateWidget(covariant _ShortsReelsViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videos == widget.videos &&
        oldWidget.initialVideoId == widget.initialVideoId) {
      return;
    }
    final targetIndex = _pageForInitialVideo();
    if (widget.initialVideoId != null && targetIndex != _activeIndex) {
      _activeIndex = targetIndex;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(targetIndex);
      }
      unawaited(_activate(targetIndex));
      return;
    }
    unawaited(_activate(_activeIndex));
  }

  Future<void> _startPlayback(
    VideoPlayerController controller,
    int myGen,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    if (!mounted || myGen != _switchGen || _controller != controller) return;
    try {
      await controller.setVolume(1.0);
      await controller.play();
      if (!controller.value.isPlaying) {
        await Future<void>.delayed(const Duration(milliseconds: 180));
        await controller.play();
      }
      debugPrint(
        'RashiOm reel playing id=${_videoIdForPage(_activeIndex)} '
        'playing=${controller.value.isPlaying}',
      );
    } catch (error) {
      debugPrint('RashiOm reel play failed error=$error');
    }
  }

  Future<void> _activate(int index) async {
    if (_isAdPage(index)) {
      final oldController = _controller;
      if (mounted) {
        setState(() {
          _controller = null;
          _ready = false;
        });
      }
      await oldController?.dispose();
      return;
    }

    final myGen = ++_switchGen;
    final oldController = _controller;
    if (mounted) {
      setState(() {
        _controller = null;
        _ready = false;
      });
    }
    if (oldController != null) await oldController.dispose();
    if (!mounted || myGen != _switchGen) return;

    final videoIndex = _videoIndexForPage(index);
    if (videoIndex >= widget.videos.length) return;

    var video = widget.videos[videoIndex];
    debugPrint('RashiOm reel activate id=${video.id} url=${video.videoUrl}');

    VideoPlayerController? controller;
    for (final candidate in <ShortVideo>[
      video,
      ...ShortVideoService.fallbackVideos.where((v) => v.id != video.id),
    ]) {
      final url = candidate.videoUrl.trim();
      if (url.isEmpty) continue;
      final next = VideoPlayerController.networkUrl(
        Uri.parse(url),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      try {
        await next.initialize().timeout(const Duration(seconds: 20));
        video = candidate;
        controller = next;
        break;
      } catch (error) {
        debugPrint(
          'RashiOm reel init failed id=${candidate.id} url=$url error=$error',
        );
        await next.dispose();
      }
    }

    if (controller == null || !mounted || myGen != _switchGen) {
      await controller?.dispose();
      return;
    }

    await controller.setLooping(true);
    if (!mounted || myGen != _switchGen) {
      await controller.dispose();
      return;
    }

    setState(() {
      _controller = controller;
      _ready = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_startPlayback(controller!, myGen));
    });
  }

  int? _videoIdForPage(int pageIndex) {
    if (_isAdPage(pageIndex)) return null;
    final videoIndex = _videoIndexForPage(pageIndex);
    if (videoIndex >= widget.videos.length) return null;
    return widget.videos[videoIndex].id;
  }

  @override
  void dispose() {
    _controller?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  bool _isAdPage(int index) => (index + 1) % 3 == 0;

  int _videoIndexForPage(int index) => index - (index ~/ 3);

  int _pageForInitialVideo() {
    final id = widget.initialVideoId;
    if (id == null) return 0;
    final videoIndex = widget.videos.indexWhere((video) => video.id == id);
    if (videoIndex < 0) return 0;
    return videoIndex + (videoIndex ~/ 2);
  }

  double _bottomOverlayInset(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    if (!widget.embeddedInShell) return safeBottom + 8;
    return (_shellBottomBarHeight + safeBottom - 24).clamp(52.0, 96.0);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = _bottomOverlayInset(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.black,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBody: true,
        extendBodyBehindAppBar: true,
        body: PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          itemCount: widget.videos.length + (widget.videos.length ~/ 2),
          onPageChanged: (index) {
            if (_ignorePageChange || index == _activeIndex) return;
            setState(() => _activeIndex = index);
            unawaited(_activate(index));
          },
          itemBuilder: (context, index) {
            if (_isAdPage(index)) {
              return _ShortsNativeAdPage(showBackButton: widget.showBackButton);
            }
            final videoIndex = _videoIndexForPage(index);
            return _ShortReelPage(
              key: ValueKey('short_reel_${widget.videos[videoIndex].id}'),
              video: widget.videos[videoIndex],
              language: widget.language,
              controller: index == _activeIndex ? _controller : null,
              ready: index == _activeIndex && _ready,
              showBackButton: widget.showBackButton,
              bottomOverlayInset: bottomInset,
            );
          },
        ),
      ),
    );
  }
}

class _ShortsNativeAdPage extends StatelessWidget {
  final bool showBackButton;

  const _ShortsNativeAdPage({this.showBackButton = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const _FallbackReelBackground(),
        LayoutBuilder(
          builder: (context, constraints) {
            return RashiOmNativeAd(
              adUnitId: RashiOmNativeAd.shortsFullScreenNativeAdUnitId,
              height: constraints.maxHeight,
              layout: 'shortsFullScreen',
            );
          },
        ),
        Positioned(
          top: 0,
          left: showBackButton ? 46 : 14,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Text(
                'Sponsored',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                ),
              ),
            ),
          ),
        ),
        if (showBackButton)
          Positioned(
            top: 4,
            left: 2,
            child: SafeArea(
              bottom: false,
              child: IconButton(
                onPressed: () => _leaveShorts(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ShortReelPage extends StatefulWidget {
  final ShortVideo video;
  final String language;
  final VideoPlayerController? controller;
  final bool ready;
  final bool showBackButton;
  final double bottomOverlayInset;

  const _ShortReelPage({
    super.key,
    required this.video,
    required this.language,
    required this.controller,
    required this.ready,
    this.showBackButton = false,
    this.bottomOverlayInset = 16,
  });

  @override
  State<_ShortReelPage> createState() => _ShortReelPageState();
}

class _ShortReelPageState extends State<_ShortReelPage> {
  late int _likes = widget.video.likesCount;
  late int _comments = widget.video.commentsCount;
  bool _liked = false;
  bool _showPlayIcon = false;
  bool _busy = false;
  bool _likeBusy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_restoreLikeState());
  }

  Future<void> _restoreLikeState() async {
    final liked = await ShortSocialService.instance.hasLikedLocally(
      widget.video.id,
    );
    if (!mounted || !liked) return;
    setState(() => _liked = true);
  }

  @override
  void didUpdateWidget(covariant _ShortReelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.id == widget.video.id) return;
    _likes = widget.video.likesCount;
    _comments = widget.video.commentsCount;
    _liked = false;
    _showPlayIcon = false;
    if (widget.ready &&
        widget.controller != null &&
        !widget.controller!.value.isPlaying) {
      unawaited(widget.controller!.play());
    }
  }

  Future<void> _togglePlayPause() async {
    final controller = widget.controller;
    if (controller == null || !widget.ready) return;
    if (controller.value.isPlaying) {
      await controller.pause();
      if (mounted) setState(() => _showPlayIcon = true);
      return;
    }
    await controller.play();
    if (mounted) setState(() => _showPlayIcon = false);
  }

  Future<void> _likeVideo() async {
    if (_liked || _likeBusy) return;
    setState(() {
      _liked = true;
      _likes += 1;
      _likeBusy = true;
    });
    try {
      final count = await ShortSocialService.instance.likeVideo(
        widget.video.id,
      );
      await ShortSocialService.instance.markLikedLocally(widget.video.id);
      if (!mounted) return;
      if (count > 0) setState(() => _likes = count);
    } catch (error) {
      debugPrint('RashiOm like failed: $error');
      if (!mounted) return;
      setState(() {
        _liked = false;
        _likes = (_likes - 1).clamp(widget.video.likesCount, 1 << 30);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save like right now')),
      );
    } finally {
      if (mounted) setState(() => _likeBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final controller = widget.controller;
    final bottomInset = widget.bottomOverlayInset;

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: Colors.black,
          child: _ReelVideoSurface(
            controller: controller,
            ready: widget.ready,
            video: video,
          ),
        ),
        IgnorePointer(
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Colors.transparent,
                  Color(0xE6000000),
                ],
                stops: [0, 0.42, 1],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => unawaited(_togglePlayPause()),
          ),
        ),
        if (!widget.ready)
          const IgnorePointer(
            child: Center(
              child: SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              ),
            ),
          ),
        if (_showPlayIcon)
          IgnorePointer(
            child: Container(
              color: Colors.black26,
              alignment: Alignment.center,
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 88,
              ),
            ),
          ),
        Positioned(
          top: 0,
          left: widget.showBackButton ? 46 : 14,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Text(
                ShortVideoExportService.watermarkLine,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                ),
              ),
            ),
          ),
        ),
        if (widget.showBackButton)
          Positioned(
            top: 4,
            left: 2,
            child: SafeArea(
              bottom: false,
              child: IconButton(
                onPressed: () => _leaveShorts(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
        Positioned(
          right: 10,
          bottom: bottomInset + 2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GodProfileAvatar(deity: video.deity, size: 46),
              const SizedBox(height: 16),
              _ActionButton(
                icon: _liked ? Icons.favorite : Icons.favorite_border,
                color: _liked ? const Color(0xFFFF4B75) : Colors.white,
                label: _formatShortCount(_likes),
                onTap: _likeBusy ? null : () => unawaited(_likeVideo()),
              ),
              const SizedBox(height: 16),
              _ActionButton(
                icon: Icons.mode_comment_outlined,
                color: Colors.white,
                label: _formatShortCount(_comments),
                onTap: _commentVideo,
              ),
              const SizedBox(height: 16),
              _ActionButton(
                icon: Icons.download_rounded,
                color: Colors.white,
                label: 'Save',
                onTap: _busy ? null : _downloadVideo,
              ),
              const SizedBox(height: 16),
              _ActionButton(
                customIcon: const FaIcon(
                  FontAwesomeIcons.whatsapp,
                  color: Color(0xFF25D366),
                  size: 28,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 6)],
                ),
                color: const Color(0xFF25D366),
                label: 'Share',
                onTap: _busy ? null : _shareToWhatsApp,
              ),
            ],
          ),
        ),
        Positioned(
          left: 14,
          right: 88,
          bottom: bottomInset,
          child: IgnorePointer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  video.deity,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  video.displayCaption,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                  ),
                ),
                if (video.displaySubtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    video.displaySubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .78),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 6),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  '${_formatShortCount(video.viewsCount)} views',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    shadows: const [
                      Shadow(color: Colors.black54, blurRadius: 6),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<String?> _promptCommentName() async {
    final saved = await ShortSocialService.instance.savedCommentName();
    if (saved != null && saved.isNotEmpty) return saved;
    if (!mounted) return null;

    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _CommentNameDialog(),
    );
    if (name == null || name.trim().isEmpty) return null;
    await ShortSocialService.instance.saveCommentName(name.trim());
    return name.trim();
  }

  Future<void> _commentVideo() async {
    final authorName = await _promptCommentName();
    if (authorName == null || !mounted) return;

    List<ShortComment> comments = const [];
    try {
      comments = await ShortSocialService.instance.fetchComments(
        widget.video.id,
      );
      if (mounted) setState(() => _comments = comments.length);
    } catch (_) {}

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _CommentsBottomSheet(
        videoId: widget.video.id,
        authorName: authorName,
        initialComments: comments,
        onPosted: () {
          if (!mounted) return;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() => _comments += 1);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Comment posted')));
          });
        },
      ),
    );
  }

  Future<File> _videoFile() async {
    final directory = await getTemporaryDirectory();
    final safeTitle = widget.video.title
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .toLowerCase();
    final file = File(
      '${directory.path}/rashiom_${widget.video.id}_${safeTitle.isEmpty ? 'short' : safeTitle}.mp4',
    );
    if (await file.exists() && await file.length() > 0) return file;

    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(widget.video.videoUrl));
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 120));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Video download failed');
      }
      await response.stream.pipe(file.openWrite());
      if (await file.length() == 0) {
        await file.delete();
        throw Exception('Empty video download');
      }
      return file;
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    } finally {
      client.close();
    }
  }

  String get _shareCaption =>
      ShortVideoExportService.instance.shareCaption(title: widget.video.title);

  Future<void> _downloadVideo() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final file = await _videoFile();
      final branded = await ShortVideoExportService.instance.brandedCopy(
        file,
        videoId: widget.video.id,
      );
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
      }
      await Gal.putVideo(branded.path, album: 'RashiOm');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved with ${ShortVideoExportService.watermarkLine}'),
        ),
      );
    } catch (error) {
      debugPrint('RashiOm video download failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not download this short')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareToWhatsApp() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final shareOrigin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      final file = await _videoFile();
      await ShortVideoExportService.instance.shareVideoFile(
        videoFile: file,
        title: widget.video.title,
        sharePositionOrigin: shareOrigin,
      );
    } catch (error) {
      debugPrint('RashiOm share failed: $error');
      try {
        final uri = Uri.parse(
          'https://wa.me/?text=${Uri.encodeComponent(_shareCaption)}',
        );
        if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Could not open sharing right now')),
          );
        }
      } catch (_) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not open sharing right now')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _ShortThumbnail extends StatelessWidget {
  final ShortVideo video;

  const _ShortThumbnail({required this.video});

  @override
  Widget build(BuildContext context) {
    return ShortVideoThumbnail(
      video: video,
      fit: BoxFit.cover,
      fallback: const _FallbackReelBackground(),
    );
  }
}

class _ReelVideoSurface extends StatelessWidget {
  final VideoPlayerController? controller;
  final bool ready;
  final ShortVideo video;

  const _ReelVideoSurface({
    required this.controller,
    required this.ready,
    required this.video,
  });

  @override
  Widget build(BuildContext context) {
    if (!ready || controller == null) {
      return _ShortThumbnail(video: video);
    }

    return ListenableBuilder(
      listenable: controller!,
      builder: (context, _) {
        final size = controller!.value.size;
        if (size.width <= 0 || size.height <= 0) {
          return _ShortThumbnail(video: video);
        }
        return FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          alignment: Alignment.center,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: VideoPlayer(controller!),
          ),
        );
      },
    );
  }
}

class _FallbackReelBackground extends StatelessWidget {
  const _FallbackReelBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16002E), Color(0xFF421070), Color(0xFFE4A11B)],
        ),
      ),
    );
  }
}

class _CommentNameDialog extends StatefulWidget {
  const _CommentNameDialog();

  @override
  State<_CommentNameDialog> createState() => _CommentNameDialogState();
}

class _CommentNameDialogState extends State<_CommentNameDialog> {
  late final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Your name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'Enter your name to comment',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final value = _controller.text.trim();
            if (value.isEmpty) return;
            Navigator.of(context).pop(value);
          },
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class _CommentsBottomSheet extends StatefulWidget {
  final int videoId;
  final String authorName;
  final List<ShortComment> initialComments;
  final VoidCallback onPosted;

  const _CommentsBottomSheet({
    required this.videoId,
    required this.authorName,
    required this.initialComments,
    required this.onPosted,
  });

  @override
  State<_CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<_CommentsBottomSheet> {
  late final TextEditingController _inputController = TextEditingController();
  late List<ShortComment> _comments = widget.initialComments;
  bool _posting = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _postComment() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _posting) return;
    setState(() => _posting = true);
    try {
      await ShortSocialService.instance.postComment(
        videoId: widget.videoId,
        authorName: widget.authorName,
        body: text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onPosted();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Comments',
              style: TextStyle(
                color: Color(0xFF241133),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            if (_comments.isEmpty)
              const Text(
                'Be the first to comment.',
                style: TextStyle(
                  color: Color(0xFF6D6078),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _comments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final comment = _comments[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          comment.authorName,
                          style: const TextStyle(
                            color: Color(0xFF241133),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          comment.body,
                          style: const TextStyle(
                            color: Color(0xFF6D6078),
                            height: 1.35,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            const SizedBox(height: 14),
            TextField(
              controller: _inputController,
              autofocus: true,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Write a comment...',
                filled: true,
                fillColor: const Color(0xFFF6F1FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _posting ? null : () => unawaited(_postComment()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF241133),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(_posting ? 'Posting...' : 'Post comment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatShortCount(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
  return '$value';
}

class _ActionButton extends StatelessWidget {
  final IconData? icon;
  final Widget? customIcon;
  final Color color;
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({
    this.icon,
    this.customIcon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Column(
        children: [
          customIcon ??
              Icon(
                icon,
                color: color,
                size: 28,
                shadows: const [Shadow(color: Colors.black45, blurRadius: 6)],
              ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
            ),
          ),
        ],
      ),
    );
  }
}
