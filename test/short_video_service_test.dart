import 'package:flutter_test/flutter_test.dart';
import 'package:rashiom/features/shorts/data/short_video_service.dart';

void main() {
  test('ShortVideo parses Namami reels API items with proper caption', () {
    final video = ShortVideo.fromJson({
      'id': 1571,
      'source_pack': 'mahadev_ji',
      'deity': 'Bhakti',
      'title': 'Mahadev Ji 3',
      'media_url':
          'https://pub-bf75b2c2569245f386c36f0545a4f2a4.r2.dev/reels/mahadev_ji_3_1wwOJPpx.mp4',
      'thumbnail_url': null,
      'likes_count': 12,
      'shares_count': 3,
      'saves_count': 4,
    });

    expect(video.id, 1571);
    expect(video.title, isNot(contains('Ji 3')));
    expect(video.title, isNot(contains('bundle')));
    expect(video.deity, 'Mahadev');
    expect(video.displayCaption, isNotEmpty);
    expect(video.videoUrl, contains('/reels/mahadev_ji_3'));
    expect(video.thumbnailUrl, isEmpty);
    expect(video.likesCount, 12);
    expect(video.sharesCount, 3);
    expect(video.savesCount, 4);
    expect(video.viewsCount, greaterThan(5000));
  });

  test('ShortVideo replaces Krishna Radha Reels Bundle captions', () {
    final video = ShortVideo.fromJson({
      'id': 42,
      'source_pack': 'krishna_radha_reels_bundle',
      'title': 'Krishna Radha Reels Bundle 9',
      'media_url': 'https://example.com/reels/k2.mp4',
    });

    expect(video.title.toLowerCase(), isNot(contains('bundle')));
    expect(video.title.toLowerCase(), isNot(contains('reels')));
    expect(video.deity, 'Krishna Radha');
    expect(video.displayCaption, contains('Krishna'));
  });
}
