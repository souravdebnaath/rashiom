import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../data/short_video_service.dart';

/// Inline feed player — only one instance should be active at a time.
class FeedVideoPlayer extends StatefulWidget {
  final ShortVideo video;
  final bool active;
  final Widget fallback;
  final double volume;

  const FeedVideoPlayer({
    super.key,
    required this.video,
    required this.active,
    required this.fallback,
    this.volume = 0,
  });

  @override
  State<FeedVideoPlayer> createState() => _FeedVideoPlayerState();
}

class _FeedVideoPlayerState extends State<FeedVideoPlayer> {
  VideoPlayerController? _controller;
  bool _ready = false;
  int _token = 0;

  @override
  void didUpdateWidget(covariant FeedVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _startPlayback();
      return;
    }
    if (!widget.active && oldWidget.active) {
      _stopPlayback();
      return;
    }
    if (widget.active && oldWidget.video.id != widget.video.id) {
      _startPlayback();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startPlayback());
    }
  }

  Future<void> _startPlayback() async {
    final token = ++_token;
    final old = _controller;
    _controller = null;
    _ready = false;
    if (old != null) await old.dispose();
    if (!mounted || !widget.active || token != _token) return;

    final url = widget.video.videoUrl.trim();
    if (url.isEmpty) return;

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(url),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await controller.initialize();
      if (!mounted || !widget.active || token != _token) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(true);
      await controller.setVolume(widget.volume);
      await controller.play();
      if (!mounted || !widget.active || token != _token) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _ready = true;
      });
    } catch (_) {
      await controller.dispose();
      if (mounted && widget.active && token == _token) {
        setState(() => _ready = false);
      }
    }
  }

  Future<void> _stopPlayback() async {
    _token++;
    final old = _controller;
    _controller = null;
    _ready = false;
    if (old != null) await old.dispose();
  }

  @override
  void dispose() {
    _stopPlayback();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _controller == null) return widget.fallback;
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: _controller!.value.size.width,
        height: _controller!.value.size.height,
        child: VideoPlayer(_controller!),
      ),
    );
  }
}
