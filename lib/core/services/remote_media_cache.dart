import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class RemoteMediaCache {
  RemoteMediaCache._();

  static final Map<String, Future<File>> _inflight = {};

  static Future<File> getFile({
    required String url,
    required String fileName,
  }) {
    return _inflight.putIfAbsent(
      url,
      () => _download(url: url, fileName: fileName).whenComplete(
        () => _inflight.remove(url),
      ),
    );
  }

  static Future<File> _download({
    required String url,
    required String fileName,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/media_cache');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final file = File('${folder.path}/$fileName');
    if (await file.exists() && await _isValid(file, fileName)) {
      return file;
    }
    if (await file.exists()) {
      await file.delete();
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw HttpException('Failed to download media: $url');
    }
    await file.writeAsBytes(response.bodyBytes, flush: true);
    if (!await _isValid(file, fileName)) {
      await file.delete();
      throw HttpException('Downloaded media invalid: $url');
    }
    return file;
  }

  static Future<bool> _isValid(File file, String fileName) async {
    final length = await file.length();
    if (length < 1024) return false;
    if (fileName.endsWith('.gif')) {
      final bytes = await file.openRead(0, 6).first;
      final header = String.fromCharCodes(bytes);
      return header.startsWith('GIF');
    }
    if (fileName.endsWith('.mp3')) {
      return length > 100 * 1024;
    }
    return true;
  }
}
