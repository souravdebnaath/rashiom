import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/panjika_colors.dart';
import '../../../core/utils/bengali_format.dart';
import 'models/panjika_event_item.dart';

class PanjikaEventActionsService {
  PanjikaEventActionsService._();

  static const playStoreLink =
      'https://play.google.com/store/apps/details?id=com.rashiom.dailyrashifal';
  static const _channel = MethodChannel('rashiom/panjika_events');

  static Future<void> shareEvent({
    required PanjikaEventItem item,
    required String language,
    Rect? sharePositionOrigin,
  }) async {
    final png = await _buildShareImage(item: item, language: language);
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/rashiom_event_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(png, flush: true);

    final caption = _shareCaption(item: item, language: language);
    final result = await SharePlus.instance.share(
      ShareParams(
        title: 'RashiOm',
        subject: item.title,
        text: caption,
        files: [XFile(file.path, mimeType: 'image/png')],
        fileNameOverrides: ['rashiom_panjika_event.png'],
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    if (result.status == ShareResultStatus.unavailable) {
      await SharePlus.instance.share(
        ShareParams(title: 'RashiOm', subject: item.title, text: caption),
      );
    }
  }

  static Future<bool> addReminder({
    required PanjikaEventItem item,
    required String language,
  }) async {
    try {
      final end = item.date.add(const Duration(hours: 1));
      final ok = await _channel.invokeMethod<bool>('addCalendarEvent', {
        'title': item.title,
        'description': _shareCaption(item: item, language: language),
        'startMillis': DateTime(
          item.date.year,
          item.date.month,
          item.date.day,
          8,
        ).millisecondsSinceEpoch,
        'endMillis': DateTime(
          end.year,
          end.month,
          end.day,
          9,
        ).millisecondsSinceEpoch,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static String _shareCaption({
    required PanjikaEventItem item,
    required String language,
  }) {
    final locale = language == 'bn' ? 'bn' : (language == 'hi' ? 'hi' : 'en');
    var date = DateFormat('d MMMM yyyy, EEEE', locale).format(item.date);
    if (language == 'bn') date = BengaliFormat.toBnDigits(date);
    return [
      item.title,
      date,
      if (item.description.trim().isNotEmpty) item.description.trim(),
      '',
      'Created by RashiOm',
      'Download RashiOm:',
      playStoreLink,
    ].join('\n');
  }

  static Future<Uint8List> _buildShareImage({
    required PanjikaEventItem item,
    required String language,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const width = 1080.0;
    const height = 1350.0;
    final rect = Rect.fromLTWH(0, 0, width, height);
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF8B0A72), Color(0xFFFFF6D8)],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(74, 94, 932, 1110),
      const Radius.circular(54),
    );
    canvas.drawRRect(card, Paint()..color = Colors.white);
    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = PanjikaColors.gold,
    );

    _paintText(
      canvas,
      'RashiOm',
      const Offset(120, 144),
      maxWidth: 840,
      fontSize: 46,
      weight: FontWeight.w900,
      color: PanjikaColors.purple,
    );
    _paintText(
      canvas,
      item.title,
      const Offset(120, 275),
      maxWidth: 840,
      fontSize: 68,
      weight: FontWeight.w900,
      color: PanjikaColors.ink,
      maxLines: 3,
    );

    final locale = language == 'bn' ? 'bn' : (language == 'hi' ? 'hi' : 'en');
    var date = DateFormat('d MMMM yyyy, EEEE', locale).format(item.date);
    if (language == 'bn') date = BengaliFormat.toBnDigits(date);
    _paintText(
      canvas,
      date,
      const Offset(120, 560),
      maxWidth: 840,
      fontSize: 42,
      weight: FontWeight.w800,
      color: PanjikaColors.purple,
      maxLines: 2,
    );

    _paintText(
      canvas,
      item.description,
      const Offset(120, 690),
      maxWidth: 840,
      fontSize: 35,
      weight: FontWeight.w600,
      color: const Color(0xFF5E5660),
      maxLines: 5,
    );
    _paintText(
      canvas,
      'Created by RashiOm',
      const Offset(120, 1080),
      maxWidth: 840,
      fontSize: 34,
      weight: FontWeight.w900,
      color: PanjikaColors.purple,
    );
    _paintText(
      canvas,
      playStoreLink,
      const Offset(120, 1138),
      maxWidth: 840,
      fontSize: 28,
      weight: FontWeight.w700,
      color: const Color(0xFF5E5660),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  static void _paintText(
    Canvas canvas,
    String text,
    Offset offset, {
    required double maxWidth,
    required double fontSize,
    required FontWeight weight,
    required Color color,
    int maxLines = 1,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          height: 1.18,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: maxLines == 1 ? null : '...',
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, offset);
  }
}
