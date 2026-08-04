import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShortVideoExportService {
  ShortVideoExportService._();

  static final instance = ShortVideoExportService._();

  static const playStoreLink =
      'https://play.google.com/store/apps/details?id=com.rashiom.dailyrashifal';
  static const watermarkLine = 'Created by RashiOm';

  String shareCaption({required String title}) {
    return '$title\n\n$watermarkLine\nDownload RashiOm:\n$playStoreLink';
  }

  Future<File> brandedCopy(File source, {required int videoId}) async {
    final directory = await getTemporaryDirectory();
    final target = File(
      '${directory.path}/rashiom_branded_${videoId}_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );
    await source.copy(target.path);
    return target;
  }

  Future<void> shareVideoFile({
    required File videoFile,
    required String title,
    Rect? sharePositionOrigin,
  }) async {
    final branded = await brandedCopy(
      videoFile,
      videoId: videoFile.path.hashCode,
    );
    await SharePlus.instance.share(
      ShareParams(
        title: 'RashiOm',
        subject: title,
        text: shareCaption(title: title),
        files: [XFile(branded.path, mimeType: 'video/mp4')],
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }
}
