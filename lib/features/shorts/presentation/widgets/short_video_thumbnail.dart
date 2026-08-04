import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../../data/short_video_service.dart';

class ShortVideoThumbnail extends StatefulWidget {
  final ShortVideo video;
  final BoxFit fit;
  final Widget? fallback;
  final bool deferLoad;

  const ShortVideoThumbnail({
    super.key,
    required this.video,
    this.fit = BoxFit.cover,
    this.fallback,
    this.deferLoad = false,
  });

  @override
  State<ShortVideoThumbnail> createState() => _ShortVideoThumbnailState();
}

class _ShortVideoThumbnailState extends State<ShortVideoThumbnail> {
  static final Map<String, Future<Uint8List?>> _thumbnailCache = {};
  static final Map<String, Uint8List> _decodedCache = {};
  static int _inflight = 0;
  static const _maxInflight = 1;

  Future<Uint8List?>? _thumbnailFuture;
  bool _networkThumbFailed = false;
  bool _loadArmed = false;

  @override
  void initState() {
    super.initState();
    if (!widget.deferLoad) {
      _loadArmed = true;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Future<void>.delayed(const Duration(milliseconds: 180), () {
        if (!mounted) return;
        setState(() => _loadArmed = true);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final fallback = widget.fallback ?? const _DefaultVideoFallback();
    if (!_loadArmed) return fallback;

    final networkThumb = widget.video.thumbnailUrl.trim();
    if (networkThumb.isNotEmpty && !_networkThumbFailed) {
      final cacheWidth = _cacheWidth(context);
      return Image.network(
        networkThumb,
        fit: widget.fit,
        width: double.infinity,
        height: double.infinity,
        filterQuality: FilterQuality.low,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() => _networkThumbFailed = true);
          });
          return fallback;
        },
      );
    }

    final cachedBytes = _decodedCache[widget.video.videoUrl];
    if (cachedBytes != null) {
      return Image.memory(
        cachedBytes,
        fit: widget.fit,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        filterQuality: FilterQuality.low,
      );
    }

    _thumbnailFuture ??= _thumbnailFor(widget.video.videoUrl);
    return _GeneratedThumbnail(
      future: _thumbnailFuture!,
      fit: widget.fit,
      fallback: fallback,
      onDecoded: (bytes) => _decodedCache[widget.video.videoUrl] = bytes,
    );
  }

  @override
  void didUpdateWidget(covariant ShortVideoThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.videoUrl == widget.video.videoUrl &&
        oldWidget.video.thumbnailUrl == widget.video.thumbnailUrl) {
      return;
    }
    _networkThumbFailed = false;
    _thumbnailFuture = null;
  }

  int? _cacheWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= 0) return null;
    return (width * MediaQuery.devicePixelRatioOf(context)).round();
  }

  Future<Uint8List?> _thumbnailFor(String videoUrl) {
    return _thumbnailCache.putIfAbsent(videoUrl, () async {
      if (videoUrl.trim().isEmpty) return null;
      while (_inflight >= _maxInflight) {
        await Future<void>.delayed(const Duration(milliseconds: 160));
      }
      _inflight += 1;
      try {
        return await VideoThumbnail.thumbnailData(
          video: videoUrl,
          imageFormat: ImageFormat.JPEG,
          maxWidth: 320,
          quality: 45,
          timeMs: 800,
        );
      } catch (_) {
        return null;
      } finally {
        _inflight = (_inflight - 1).clamp(0, _maxInflight);
      }
    });
  }
}

class _GeneratedThumbnail extends StatelessWidget {
  final Future<Uint8List?> future;
  final BoxFit fit;
  final Widget? fallback;
  final ValueChanged<Uint8List> onDecoded;

  const _GeneratedThumbnail({
    required this.future,
    required this.fit,
    required this.fallback,
    required this.onDecoded,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return fallback ?? const _DefaultVideoFallback();
        }
        final bytes = snapshot.data;
        if (bytes == null || bytes.isEmpty) {
          return fallback ?? const _DefaultVideoFallback();
        }
        onDecoded(bytes);
        return Image.memory(
          bytes,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          filterQuality: FilterQuality.low,
        );
      },
    );
  }
}

class _DefaultVideoFallback extends StatelessWidget {
  const _DefaultVideoFallback();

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
      child: Center(
        child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 44),
      ),
    );
  }
}
