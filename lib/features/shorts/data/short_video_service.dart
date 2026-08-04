import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

class ShortVideo {
  final int id;
  final String? sourcePack;
  final String title;
  final String subtitle;
  final String deity;
  final String thumbnailUrl;
  final String videoUrl;
  final int likesCount;
  final int sharesCount;
  final int savesCount;
  final int commentsCount;
  final int viewsCount;

  const ShortVideo({
    required this.id,
    required this.sourcePack,
    required this.title,
    required this.subtitle,
    required this.deity,
    required this.thumbnailUrl,
    required this.videoUrl,
    this.likesCount = 0,
    this.sharesCount = 0,
    this.savesCount = 0,
    this.commentsCount = 0,
    this.viewsCount = 0,
  });

  String get displayCaption => ShortVideo.captionFor(this);

  String get displaySubtitle => ShortVideo.subtitleFor(this);

  factory ShortVideo.fromJson(Map<String, dynamic> json) {
    final rawTitle = json['title']?.toString().trim() ?? '';
    final rawSubtitle = (json['subtitle']?.toString() ??
            json['description']?.toString() ??
            '')
        .trim();
    final sourcePack = json['source_pack']?.toString();
    final deity = _deityFrom(
      title: rawTitle,
      sourcePack: sourcePack,
      rawDeity: json['god']?.toString() ?? json['category']?.toString(),
    );
    final caption = _resolveCaption(
      primary: rawTitle,
      secondary: rawSubtitle,
      deity: deity,
      id: _int(json['id']),
    );
    final subtitle = _resolveSubtitle(
      primary: rawTitle,
      secondary: rawSubtitle,
      caption: caption,
      deity: deity,
      id: _int(json['id']),
    );
    return ShortVideo(
      id: _int(json['id']),
      sourcePack: sourcePack,
      title: caption,
      subtitle: subtitle,
      deity: deity,
      thumbnailUrl: _absoluteUrl(
        json['thumbnailUrl']?.toString() ??
            json['thumbnail_url']?.toString() ??
            json['image']?.toString() ??
            '',
      ),
      videoUrl: _absoluteUrl(
        json['videoUrl']?.toString() ??
            json['video_url']?.toString() ??
            json['media_url']?.toString() ??
            json['url']?.toString() ??
            '',
      ),
      likesCount: _int(json['likes_count']),
      sharesCount: _int(json['shares_count']),
      savesCount: _int(json['saves_count']),
      commentsCount: _int(json['comments_count']),
      viewsCount: _viewsFor(json),
    );
  }

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _viewsFor(Map<String, dynamic> json) {
    for (final key in ['views_count', 'view_count', 'views']) {
      final value = _int(json[key]);
      if (value > 0) return value;
    }
    final id = _int(json['id']);
    return 5200 + ((id * 137) % 94000);
  }

  static String _deityFrom({
    required String title,
    required String? sourcePack,
    required String? rawDeity,
  }) {
    final haystack =
        '${title.toLowerCase()} ${sourcePack?.toLowerCase() ?? ''}';
    if (haystack.contains('mahadev') ||
        haystack.contains('shiva') ||
        haystack.contains('shiv')) {
      return 'Mahadev';
    }
    if (haystack.contains('krishna') || haystack.contains('radha')) {
      return 'Krishna Radha';
    }
    if (haystack.contains('ganesh')) return 'Ganesh';
    if (haystack.contains('hanuman')) return 'Hanuman';
    if (haystack.contains('durga')) return 'Durga Maa';
    if (haystack.contains('ram')) return 'Shri Ram';
    if (haystack.contains('god') || haystack.contains('bhakti')) {
      return 'Bhakti';
    }
    final value = rawDeity?.trim();
    if (value != null && value.isNotEmpty && value.toLowerCase() != 'bhakti') {
      return value;
    }
    return 'Bhakti';
  }

  static bool isTechnicalCaption(String value) {
    final lower = value.trim().toLowerCase();
    if (lower.isEmpty) return true;
    if (RegExp(r'\.(mp4|mov|webm|m4v|mkv)$').hasMatch(lower)) return true;
    if (lower.contains('reels bundle') || lower.contains('reel bundle')) {
      return true;
    }
    if (RegExp(r'\bbundle\b').hasMatch(lower)) return true;
    if (RegExp(r'\breels?\b').hasMatch(lower) && RegExp(r'\d').hasMatch(lower)) {
      return true;
    }
    if (RegExp(r'^bundle[\s._-]*\d+$').hasMatch(lower)) return true;
    if (RegExp(r'^(pack|video|clip|reel|short|file|asset|media)[\s._-]*\d*$')
        .hasMatch(lower)) {
      return true;
    }
    if (RegExp(r'^\d+$').hasMatch(lower)) return true;
    if (lower.contains('source_pack') ||
        lower.contains('cloudflare') ||
        lower.contains('deehastore') ||
        lower.contains('ai_videos')) {
      return true;
    }
    if (isNumberedAssetLabel(value)) return true;
    if (RegExp(r'^[a-z\s]+ \d+(\s+\d+)?$').hasMatch(lower)) return true;
    return false;
  }

  static bool isNumberedAssetLabel(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return true;
    if (RegExp(r'\s+\d+$').hasMatch(trimmed)) return true;
    if (RegExp(r'[_-]\d+$').hasMatch(trimmed)) return true;
    return false;
  }

  static String _resolveCaption({
    required String primary,
    required String secondary,
    required String deity,
    required int id,
  }) {
    for (final raw in [primary, secondary]) {
      final cleaned = _cleanCaptionCandidate(raw);
      if (cleaned != null) return cleaned;
    }
    return _rotatingCaption(deity, id);
  }

  static String _resolveSubtitle({
    required String primary,
    required String secondary,
    required String caption,
    required String deity,
    required int id,
  }) {
    for (final raw in [secondary, primary]) {
      final cleaned = _cleanCaptionCandidate(raw);
      if (cleaned != null &&
          cleaned.toLowerCase() != caption.toLowerCase()) {
        return cleaned;
      }
    }
    return _rotatingSubtitle(deity, id);
  }

  static String captionFor(ShortVideo video) {
    final cleaned = _cleanCaptionCandidate(video.title);
    if (cleaned != null) return cleaned;
    return _rotatingCaption(video.deity, video.id);
  }

  static String subtitleFor(ShortVideo video) {
    final caption = captionFor(video);
    for (final raw in [video.subtitle, video.title]) {
      final cleaned = _cleanCaptionCandidate(raw);
      if (cleaned != null &&
          cleaned.toLowerCase() != caption.toLowerCase()) {
        return cleaned;
      }
    }
    return _rotatingSubtitle(video.deity, video.id);
  }

  static String? _cleanCaptionCandidate(String raw) {
    final value = raw.trim();
    if (value.isEmpty ||
        isTechnicalCaption(value) ||
        isNumberedAssetLabel(value)) {
      return null;
    }
    return value;
  }

  static String _rotatingCaption(String deity, int id) {
    final pool = _captionPool(deity);
    return pool[id.abs() % pool.length];
  }

  static String _rotatingSubtitle(String deity, int id) {
    final pool = _subtitlePool(deity);
    return pool[(id.abs() ~/ 3) % pool.length];
  }

  static List<String> _captionPool(String deity) {
    final key = deity.trim().toLowerCase();
    if (key.contains('krishna') || key.contains('radha')) {
      return const [
        'Radhe Radhe — Krishna\'s divine leela',
        'Hare Krishna — feel pure bhakti bliss',
        'Krishna flute vibes for peaceful mind',
        'Radha-Krishna prem — heart melting darshan',
        'Govind Bolo — start your day with Krishna',
        'Kanha ji ka pyara sa bhakti moment',
        'Krishna naam japo, man shant hoga',
        'Vrindavan wali Krishna bhakti reel',
      ];
    }
    if (key.contains('mahadev') || key.contains('shiv')) {
      return const [
        'Har Har Mahadev — Shiva bhakti darshan',
        'Om Namah Shivay — feel Mahadev\'s grace',
        'Bam Bam Bhole — powerful Shiva vibes',
        'Mahadev ke charno mein shanti paao',
        'Shiv tandav energy for strong faith',
        'Kailash wale Mahadev ka ashirwad',
        'Shiv bhakti se dil halka hoga',
        'Mahadev ji ka pyaara bhakti moment',
      ];
    }
    if (key.contains('ganesh')) {
      return const [
        'Ganpati Bappa Morya — new beginnings',
        'Vighnaharta Ganesh ji ka ashirwad',
        'Ganesh bhakti for success and peace',
        'Bappa ka pyaara darshan — share karo',
        'Om Gan Ganpataye Namah',
        'Ganesh ji ke sath shubh start',
      ];
    }
    if (key.contains('hanuman')) {
      return const [
        'Jai Hanuman — strength and devotion',
        'Bajrangbali ka shakti wala moment',
        'Hanuman chalisa vibes for courage',
        'Sankat mochan Hanuman ji darshan',
        'Jai Shree Ram ke bhakt Hanuman ji',
      ];
    }
    if (key.contains('durga') || key.contains('maa')) {
      return const [
        'Jai Maa Durga — divine shakti darshan',
        'Maa Durga ka shaktishali ashirwad',
        'Amba Maa ke charno mein sharan',
        'Durga maa ka pyaara bhakti reel',
      ];
    }
    if (key.contains('ram')) {
      return const [
        'Jai Shri Ram — divine Ram bhakti',
        'Ram naam satya hai — peaceful mind',
        'Ayodhya wale Ram ji ka darshan',
        'Shree Ram ke bhakti se prem badhe',
      ];
    }
    return const [
      'Divine bhakti moments on RashiOm',
      'Feel peace with today\'s god short',
      'Share this bhakti reel with family',
      'Start your day with god\'s blessings',
    ];
  }

  static List<String> _subtitlePool(String deity) {
    final key = deity.trim().toLowerCase();
    if (key.contains('krishna') || key.contains('radha')) {
      return const [
        'Immerse in Krishna devotion.',
        'Let Radhe Radhe fill your heart.',
        'Watch, feel, and share Krishna bhakti.',
      ];
    }
    if (key.contains('mahadev') || key.contains('shiv')) {
      return const [
        'Feel the peace of Mahadev bhakti.',
        'Chant with Shiva and calm your mind.',
        'Har Har Mahadev — share the blessing.',
      ];
    }
    if (key.contains('ganesh')) {
      return const [
        'Start your day with Ganesh blessings.',
        'Ganpati Bappa removes every obstacle.',
      ];
    }
    if (key.contains('hanuman')) {
      return const [
        'Chant with Hanuman devotion.',
        'Hanuman ji gives courage and faith.',
      ];
    }
    if (key.contains('durga') || key.contains('maa')) {
      return const [
        'Seek Maa Durga\'s divine grace.',
        'Shakti bhakti for a strong day.',
      ];
    }
    if (key.contains('ram')) {
      return const [
        'Walk the path of Shri Ram bhakti.',
        'Ram naam brings peace and strength.',
      ];
    }
    return const [
      'Watch and share divine bhakti shorts.',
      'Made with love on RashiOm.',
    ];
  }

  static String _absoluteUrl(String value) {
    final url = value.trim();
    if (url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('//')) return 'https:$url';
    final base = ShortVideoService._trimTrailingSlash(
      ShortVideoService._cloudflareBaseUrl,
    );
    if (url.startsWith('/')) return '$base$url';
    return '$base/$url';
  }
}

class ShortVideoService {
  ShortVideoService._();

  static final instance = ShortVideoService._();

  static const _defaultApiUrl =
      'https://namami-api.souravdeb-nath.workers.dev/?action=reels&limit=150&offset=0';
  static const _apiUrl = String.fromEnvironment(
    'SHORT_VIDEO_API_URL',
    defaultValue: _defaultApiUrl,
  );
  static const _cloudflareBaseUrl = String.fromEnvironment(
    'SHORT_VIDEO_CLOUDFLARE_BASE_URL',
    defaultValue: 'https://pub-bf75b2c2569245f386c36f0545a4f2a4.r2.dev',
  );

  final http.Client _client = http.Client();
  List<ShortVideo>? _cache;
  static const _captionSchemaVersion = 3;

  int? _cacheSchemaVersion;

  Future<List<ShortVideo>> fetchShortVideos() async {
    final cached = await _loadCachedVideos();
    final shuffled = List<ShortVideo>.from(cached);
    shuffled.shuffle(Random());
    return shuffled;
  }

  Future<List<ShortVideo>> _loadCachedVideos() async {
    if (_cache != null && _cacheSchemaVersion == _captionSchemaVersion) {
      return _cache!;
    }
    _cache = null;
    for (final url in _candidateManifestUrls) {
      try {
        final response = await _client
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 12));
        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          final list = decoded is List
              ? decoded
              : decoded is Map<String, dynamic>
              ? decoded['success'] == true
                    ? decoded['data']
                    : decoded['videos'] ?? decoded['data'] ?? decoded['items']
              : null;
          if (list is List) {
            final videos = list
                .whereType<Map>()
                .map((item) {
                  return ShortVideo.fromJson(Map<String, dynamic>.from(item));
                })
                .where((video) => video.videoUrl.trim().isNotEmpty)
                .toList();
            videos.shuffle(Random(DateTime.now().millisecondsSinceEpoch));
            _cache = videos;
            _cacheSchemaVersion = _captionSchemaVersion;
            if (_cache!.isNotEmpty) return _cache!;
          }
        }
      } catch (_) {
        // Try the next Cloudflare manifest candidate.
      }
    }

    _cache = List<ShortVideo>.from(fallbackVideos);
    _cacheSchemaVersion = _captionSchemaVersion;
    return _cache!;
  }

  static List<String> get _candidateManifestUrls {
    final configured = _apiUrl.trim();
    if (configured.isNotEmpty) return [configured];
    final base = _trimTrailingSlash(_cloudflareBaseUrl);
    return [
      '$base/shorts/videos.json',
      '$base/shorts/index.json',
      '$base/shorts.json',
      '$base/v2/shorts/videos.json',
      '$base/v2/shorts/index.json',
      '$base/v2/shorts.json',
    ];
  }

  static String _trimTrailingSlash(String value) {
    var output = value.trim();
    while (output.endsWith('/')) {
      output = output.substring(0, output.length - 1);
    }
    return output;
  }

  static const fallbackVideos = <ShortVideo>[
    ShortVideo(
      id: 1,
      sourcePack: 'cloudflare-fallback',
      title: 'Mahadev Blessings',
      subtitle: 'Shiva devotion short from the RashiOm god feed.',
      deity: 'Shiva',
      thumbnailUrl:
          'https://pub-6728f6140fe34f09bd13dfaf7c230e5e.r2.dev/v2/maha-shivaratri.png',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    ),
    ShortVideo(
      id: 2,
      sourcePack: 'cloudflare-fallback',
      title: 'Krishna Bhakti',
      subtitle: 'Krishna devotion short from the RashiOm god feed.',
      deity: 'Krishna',
      thumbnailUrl:
          'https://pub-6728f6140fe34f09bd13dfaf7c230e5e.r2.dev/v2/krishna-janmashtami.png',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    ),
    ShortVideo(
      id: 3,
      sourcePack: 'cloudflare-fallback',
      title: 'Ganesh Vandana',
      subtitle: 'Ganesha devotion short from the RashiOm god feed.',
      deity: 'Ganesha',
      thumbnailUrl:
          'https://pub-6728f6140fe34f09bd13dfaf7c230e5e.r2.dev/v2/ganesh-chaturthi.png',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    ),
  ];
}
