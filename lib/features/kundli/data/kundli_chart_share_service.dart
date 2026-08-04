import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class KundliChartShareService {
  KundliChartShareService._();

  static const playStoreLink =
      'https://play.google.com/store/apps/details?id=com.rashiom.dailyrashifal';
  static const watermarkLine = 'Created by RashiOm';

  static String shareCaption({
    required String chartTitle,
    String? subtitle,
  }) {
    final lines = <String>[chartTitle];
    if (subtitle != null && subtitle.trim().isNotEmpty) {
      lines.add(subtitle.trim());
    }
    lines.add('');
    lines.add(watermarkLine);
    lines.add('Download RashiOm:');
    lines.add(playStoreLink);
    return lines.join('\n');
  }

  static Future<void> shareChart({
    required String svg,
    required String chartTitle,
    String? subtitle,
    Rect? sharePositionOrigin,
    bool saveToGallery = true,
  }) async {
    final trimmed = svg.trim();
    if (trimmed.isEmpty) {
      throw StateError('Chart SVG is empty');
    }

    final pngBytes = await _buildBrandedChartPng(
      svg: trimmed,
      chartTitle: chartTitle,
      subtitle: subtitle,
    );

    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/rashiom_kundli_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(pngBytes, flush: true);

    if (saveToGallery) {
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
      }
      if (await Gal.hasAccess(toAlbum: true)) {
        await Gal.putImage(file.path, album: 'RashiOm');
      }
    }

    final caption = shareCaption(chartTitle: chartTitle, subtitle: subtitle);
    final result = await SharePlus.instance.share(
      ShareParams(
        title: 'RashiOm',
        subject: chartTitle,
        text: caption,
        files: [XFile(file.path, mimeType: 'image/png')],
        fileNameOverrides: ['rashiom_kundli.png'],
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    if (result.status == ShareResultStatus.unavailable) {
      await SharePlus.instance.share(
        ShareParams(
          title: 'RashiOm',
          subject: chartTitle,
          text: caption,
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
    }
  }

  static Future<Uint8List> _buildBrandedChartPng({
    required String svg,
    required String chartTitle,
    String? subtitle,
  }) async {
    const canvasWidth = 1080.0;
    const chartHeight = 900.0;
    const footerHeight = 200.0;
    const canvasHeight = chartHeight + footerHeight;

    final chartImage = await _svgToImage(svg, width: 960, height: 860);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final bgPaint = ui.Paint()..color = const Color(0xFF101114);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, canvasWidth, canvasHeight),
      bgPaint,
    );

    if (chartImage != null) {
      final chartRect = Rect.fromCenter(
        center: Offset(canvasWidth / 2, chartHeight / 2),
        width: 960,
        height: 860,
      );
      canvas.drawImageRect(
        chartImage,
        Rect.fromLTWH(
          0,
          0,
          chartImage.width.toDouble(),
          chartImage.height.toDouble(),
        ),
        chartRect,
        ui.Paint(),
      );
    }

    final footerRect = Rect.fromLTWH(0, chartHeight, canvasWidth, footerHeight);
    canvas.drawRect(footerRect, ui.Paint()..color = Colors.white);

    _drawCenteredText(
      canvas: canvas,
      text: chartTitle,
      y: chartHeight + 42,
      width: canvasWidth,
      color: const Color(0xFF1A1230),
      fontSize: 34,
      fontWeight: ui.FontWeight.w900,
    );
    if (subtitle != null && subtitle.trim().isNotEmpty) {
      _drawCenteredText(
        canvas: canvas,
        text: subtitle.trim(),
        y: chartHeight + 82,
        width: canvasWidth,
        color: const Color(0xFF1A1230).withValues(alpha: 0.72),
        fontSize: 24,
      );
    }
    _drawCenteredText(
      canvas: canvas,
      text: watermarkLine,
      y: chartHeight + 124,
      width: canvasWidth,
      color: const Color(0xFF6B21A8),
      fontSize: 22,
      fontWeight: ui.FontWeight.w800,
    );
    _drawCenteredText(
      canvas: canvas,
      text: playStoreLink,
      y: chartHeight + 158,
      width: canvasWidth,
      color: const Color(0xFF1A1230).withValues(alpha: 0.58),
      fontSize: 18,
      fontWeight: ui.FontWeight.w600,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      canvasWidth.toInt(),
      canvasHeight.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Could not encode chart image');
    }
    return byteData.buffer.asUint8List();
  }

  static void _drawCenteredText({
    required ui.Canvas canvas,
    required String text,
    required double y,
    required double width,
    required Color color,
    required double fontSize,
    ui.FontWeight fontWeight = ui.FontWeight.w700,
  }) {
    final builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(textAlign: ui.TextAlign.center, maxLines: 2),
    )
      ..pushStyle(
        ui.TextStyle(color: color, fontSize: fontSize, fontWeight: fontWeight),
      )
      ..addText(text);
    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(width: width - 48));
    canvas.drawParagraph(
      paragraph,
      Offset(24, y - paragraph.height / 2),
    );
  }

  static Future<ui.Image?> _svgToImage(
    String svg, {
    required int width,
    required int height,
  }) async {
    try {
      final pictureInfo = await vg.loadPicture(SvgStringLoader(svg), null);
      final size = pictureInfo.size;
      if (size.width <= 0 || size.height <= 0) return null;

      final scaleW = width / size.width;
      final scaleH = height / size.height;
      final scale = scaleW < scaleH ? scaleW : scaleH;
      final w = (size.width * scale).round().clamp(1, width);
      final h = (size.height * scale).round().clamp(1, height);
      return pictureInfo.picture.toImage(w, h);
    } catch (_) {
      return null;
    }
  }
}
