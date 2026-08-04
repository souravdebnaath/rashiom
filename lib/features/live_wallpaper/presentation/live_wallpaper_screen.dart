import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/providers/profile_providers.dart';
import '../../shorts/data/short_video_service.dart';
import '../../shorts/presentation/widgets/short_video_thumbnail.dart';

class LiveWallpaperScreen extends ConsumerStatefulWidget {
  const LiveWallpaperScreen({super.key});

  @override
  ConsumerState<LiveWallpaperScreen> createState() =>
      _LiveWallpaperScreenState();
}

class _LiveWallpaperScreenState extends ConsumerState<LiveWallpaperScreen> {
  static const _channel = MethodChannel('rashiom/wallpaper');
  bool _setting = false;
  int? _settingVideoId;
  String _selectedFilter = 'All';
  late final int _shuffleSalt;

  @override
  void initState() {
    super.initState();
    _shuffleSalt = DateTime.now().microsecondsSinceEpoch;
  }

  Future<void> _setWallpaper(ShortVideo video) async {
    if (_setting || !Platform.isAndroid) return;
    setState(() {
      _setting = true;
      _settingVideoId = video.id;
    });
    final language = ref.read(profileProvider).language;
    try {
      final response = await http.get(Uri.parse(video.videoUrl));
      if (response.statusCode != 200) throw Exception('download failed');
      final dir = await getApplicationDocumentsDirectory();
      final videoFile = File('${dir.path}/rashiom_wallpaper_${video.id}.mp4');
      await videoFile.writeAsBytes(response.bodyBytes);

      final ok = await _channel.invokeMethod<bool>('setLiveWallpaper', {
        'path': videoFile.path,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok == true
                ? AppLocalizations.tr('Wallpaper updated', language)
                : AppLocalizations.tr('Could not set wallpaper', language),
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.tr('Could not set wallpaper', language),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _setting = false;
          _settingVideoId = null;
        });
      }
    }
  }

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    context.go('/');
  }

  List<ShortVideo> _freshVideos(List<ShortVideo> videos) {
    final filtered = _selectedFilter == 'All'
        ? videos
        : videos.where((video) => video.deity == _selectedFilter).toList();
    final shuffled = List<ShortVideo>.from(filtered);
    shuffled.sort((a, b) {
      final aScore = (a.id * 1103515245 + _shuffleSalt) & 0x7fffffff;
      final bScore = (b.id * 1103515245 + _shuffleSalt) & 0x7fffffff;
      return aScore.compareTo(bScore);
    });
    return shuffled;
  }

  List<String> _filtersFor(List<ShortVideo> videos) {
    final deities = <String>{};
    for (final video in videos) {
      if (video.deity.trim().isNotEmpty) deities.add(video.deity.trim());
    }
    final ordered = deities.toList()
      ..sort((a, b) {
        const priority = [
          'Mahadev',
          'Shiva',
          'Krishna Radha',
          'Krishna',
          'Hanuman',
          'Ganesh',
          'Ganesha',
          'Durga Maa',
          'Shri Ram',
          'Bhakti',
        ];
        final ai = priority.indexOf(a);
        final bi = priority.indexOf(b);
        if (ai != -1 || bi != -1) {
          return (ai == -1 ? 999 : ai).compareTo(bi == -1 ? 999 : bi);
        }
        return a.compareTo(b);
      });
    return ['All', ...ordered];
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final videosAsync = ref.watch(_liveWallpaperVideosProvider);

    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      body: Column(
        children: [
          _WallpaperHeader(language: language, onBack: _goBack),
          Expanded(
            child: ColoredBox(
              color: PanjikaColors.white,
              child: videosAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: PanjikaColors.purple),
                ),
                error: (_, _) => Center(
                  child: Text(
                    AppLocalizations.tr(
                      'Could not load videos right now',
                      language,
                    ),
                  ),
                ),
                data: (videos) {
                  final filters = _filtersFor(videos);
                  final freshVideos = _freshVideos(videos);
                  if (!filters.contains(_selectedFilter)) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() => _selectedFilter = 'All');
                    });
                  }
                  if (freshVideos.isEmpty) {
                    return Center(
                      child: Text(
                        AppLocalizations.tr('No videos found', language),
                      ),
                    );
                  }
                  final itemCount =
                      freshVideos.length + (freshVideos.length ~/ 3);
                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: _WallpaperFilters(
                          filters: filters,
                          selected: _selectedFilter,
                          language: language,
                          onSelected: (value) =>
                              setState(() => _selectedFilter = value),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: .58,
                              ),
                          itemCount: itemCount,
                          itemBuilder: (context, index) {
                            if ((index + 1) % 4 == 0) {
                              return const _WallpaperNativeAdTile();
                            }
                            final adCountBefore = (index + 1) ~/ 4;
                            final video = freshVideos[index - adCountBefore];
                            return _WallpaperTile(
                              video: video,
                              language: language,
                              busy: _setting,
                              loading: _settingVideoId == video.id,
                              onSet: () => _setWallpaper(video),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WallpaperFilters extends StatelessWidget {
  final List<String> filters;
  final String selected;
  final String language;
  final ValueChanged<String> onSelected;

  const _WallpaperFilters({
    required this.filters,
    required this.selected,
    required this.language,
    required this.onSelected,
  });

  String _label(String value) {
    if (value == 'All') return AppLocalizations.tr('All', language);
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final value = filters[index];
          final active = selected == value;
          return ChoiceChip(
            selected: active,
            showCheckmark: false,
            label: Text(_label(value)),
            onSelected: (_) => onSelected(value),
            labelStyle: PanjikaFonts.forLanguage(
              language,
              size: 12,
              weight: FontWeight.w900,
              color: active ? Colors.white : PanjikaColors.ink,
            ),
            selectedColor: PanjikaColors.purple,
            backgroundColor: const Color(0xFFF8F2FF),
            side: BorderSide(
              color: active
                  ? PanjikaColors.purple
                  : PanjikaColors.gold.withValues(alpha: .28),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          );
        },
      ),
    );
  }
}

class _WallpaperHeader extends StatelessWidget {
  final String language;
  final VoidCallback onBack;

  const _WallpaperHeader({required this.language, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: PanjikaColors.headerGradient),
      padding: EdgeInsets.fromLTRB(4, topInset + 6, 14, 18),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  padding: EdgeInsets.zero,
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
                    AppLocalizations.tr('Live Wallpaper', language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PanjikaFonts.forLanguage(
                      language,
                      size: 18,
                      weight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .13),
                  border: Border.all(
                    color: PanjikaColors.gold.withValues(alpha: .38),
                  ),
                ),
                child: const Icon(
                  Icons.wallpaper_rounded,
                  color: PanjikaColors.gold,
                  size: 29,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  AppLocalizations.tr('Set wallpaper', language),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 27,
                    weight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WallpaperTile extends StatelessWidget {
  final ShortVideo video;
  final String language;
  final bool busy;
  final bool loading;
  final VoidCallback onSet;

  const _WallpaperTile({
    required this.video,
    required this.language,
    required this.busy,
    required this.loading,
    required this.onSet,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PanjikaColors.purpleDeep,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy ? null : onSet,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ShortVideoThumbnail(video: video),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: .20),
                    Colors.black.withValues(alpha: .82),
                  ],
                  stops: const [0, .48, 1],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: .42),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: PanjikaFonts.forLanguage(
                      language,
                      size: 13,
                      weight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 38,
                    child: FilledButton.icon(
                      onPressed: busy ? null : onSet,
                      icon: loading
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF210A35),
                              ),
                            )
                          : const Icon(Icons.wallpaper_rounded, size: 17),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          AppLocalizations.tr('Set wallpaper', language),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: PanjikaColors.gold,
                        disabledBackgroundColor: PanjikaColors.gold.withValues(
                          alpha: .72,
                        ),
                        foregroundColor: const Color(0xFF210A35),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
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

class _WallpaperNativeAdTile extends StatelessWidget {
  const _WallpaperNativeAdTile();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PanjikaColors.purpleDeep,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RashiOmNativeAd(
            adUnitId: RashiOmNativeAd.godListNativeAdUnitId,
            height: 280,
            layout: 'feedCompact',
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: PanjikaColors.gold.withValues(alpha: .28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final _liveWallpaperVideosProvider =
    FutureProvider.autoDispose<List<ShortVideo>>(
      (ref) => ShortVideoService.instance.fetchShortVideos(),
    );
