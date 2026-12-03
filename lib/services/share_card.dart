import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../utils/app_theme.dart';

/// Builds a shareable image card for a completed mission and hands it to
/// the platform share sheet. Uses dart:ui directly (no screenshot plugin,
/// no extra dependency) and shares the PNG bytes in memory.
class ShareCard {
  ShareCard._();
  static const double _width = 1080;
  static const double _height = 1080;

  /// Returns false when the platform cannot build or share the card.
  static Future<bool> shareMission({
    required String emoji,
    required String title,
    required String description,
    required int xp,
    required int level,
    required String levelTitle,
    required Color accent,
    AppPalette? palette,
    String code = 'en',
    Color? background,
    Rect? origin,
  }) async {
    // Null means no palette was supplied. Fall back to the legacy dark set so
    // existing callers keep the same card colors without passing a palette.
    final pal = palette ?? AppPalette.dark(const Color(0xFF7C6CFF));
    try {
      final bytes = await _renderPng(
        emoji: emoji,
        title: title,
        description: description,
        xp: xp,
        level: level,
        levelTitle: levelTitle,
        accent: accent,
        palette: pal,
        background: background ?? pal.background,
        code: code,
      );
      await SharePlus.instance.share(
        ShareParams(
          text: code == 'id'
              ? 'Level $level di Boredom'
              : 'Level $level on Boredom',
          files: [XFile.fromData(bytes, mimeType: 'image/png', name: 'boredom.png')],
          fileNameOverrides: const ['boredom.png'],
          sharePositionOrigin: origin,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('ShareCard failed: $e');
      return false;
    }
  }

  /// Renders and shares a monthly recap card using the same offline canvas
  /// pipeline as the mission card. No new dependency, no screenshot plugin.
  static Future<bool> shareMonthly({
    required int missions,
    required int xp,
    required int streak,
    required String topCategory,
    required String code,
    required Color accent,
    AppPalette? palette,
    Color? background,
    Rect? origin,
  }) async {
    // Same fallback as shareMission: callers without a palette get the
    // legacy dark colors, while a supplied palette drives every text color.
    final pal = palette ?? AppPalette.dark(const Color(0xFF7C6CFF));
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final size = Size(_width, _height);
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = background ?? pal.background,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(80, 90, _width - 160, 260),
          const Radius.circular(48),
        ),
        Paint()..color = accent.withValues(alpha: 0.12),
      );
      _text(
        canvas,
        code == 'id' ? 'LAPORAN BULANAN' : 'MONTHLY RECAP',
        Offset(120, 190),
        fontSize: 42,
        color: accent,
        letterSpacing: 4,
        bold: true,
      );
      _text(canvas, '$missions', Offset(120, 470),
          fontSize: 110, color: Colors.white, bold: true);
      _text(
        canvas,
        code == 'id' ? 'misi selesai' : 'missions done',
        Offset(120, 610),
        fontSize: 36,
        color: pal.textSecondary,
      );
      _text(canvas, '+$xp XP', Offset(120, 720),
          fontSize: 56, color: pal.success, bold: true);
      _text(
        canvas,
        'streak: $streak   |   $topCategory',
        Offset(120, 830),
        fontSize: 34,
        color: pal.textSecondary,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(_width.toInt(), _height.toInt());
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await SharePlus.instance.share(
        ShareParams(
          text: code == 'id'
              ? 'Laporan bulanan Boredom saya'
              : 'My Boredom monthly recap',
          files: [
            XFile.fromData(
              data!.buffer.asUint8List(),
              mimeType: 'image/png',
              name: 'boredom-monthly.png',
            ),
          ],
          fileNameOverrides: const ['boredom-monthly.png'],
          sharePositionOrigin: origin,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('ShareCard monthly failed: $e');
      return false;
    }
  }

  /// Shares plain text, used as the lightweight fallback.
  static Future<bool> shareText(String text, {Rect? origin}) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, sharePositionOrigin: origin),
      );
      return true;
    } catch (e) {
      debugPrint('ShareCard text failed: $e');
      return false;
    }
  }

  static Future<Uint8List> _renderPng({
    required String emoji,
    required String title,
    required String description,
    required int xp,
    required int level,
    required String levelTitle,
    required Color accent,
    required AppPalette palette,
    required Color background,
    required String code,
  }) async {
    final pal = palette;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = Size(_width, _height);

    // Background and a subtle accent glow band at the top.
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(80, 90, _width - 160, 300),
        const Radius.circular(48),
      ),
      Paint()..color = accent.withValues(alpha: 0.12),
    );

    _text(
      canvas,
      emoji,
      Offset(120, 150),
      fontSize: 160,
      color: pal.textPrimary,
    );
    _text(
      canvas,
      code == 'id' ? 'MISI SELESAI' : 'MISSION COMPLETE',
      Offset(120, 430),
      fontSize: 36,
      color: accent,
      letterSpacing: 6,
      bold: true,
    );
    _text(
      canvas,
      title,
      Offset(120, 500),
      fontSize: 72,
      color: pal.textPrimary,
      bold: true,
      maxWidth: _width - 240,
      maxLines: 2,
    );
    _text(
      canvas,
      description,
      Offset(120, 650),
      fontSize: 40,
      color: pal.textSecondary,
      maxWidth: _width - 240,
      maxLines: 4,
    );

    // Footer: XP, level, level title.
    final footerY = 880.0;
    canvas.drawRect(
      Rect.fromLTWH(120, footerY - 40, _width - 240, 4),
      Paint()..color = accent.withValues(alpha: 0.4),
    );
    _text(
      canvas,
      '+$xp XP',
      Offset(120, footerY),
      fontSize: 56,
      color: pal.success,
      bold: true,
    );
    _text(
      canvas,
      'LV.$level  $levelTitle',
      Offset(420, footerY + 8),
      fontSize: 40,
      color: pal.textSecondary,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(_width.toInt(), _height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  /// Draws [text] at [origin], wrapping into [maxLines] when needed.
  /// Returns nothing; overflow is clipped by the layout itself.
  static void _text(
    Canvas canvas,
    String text,
    Offset origin, {
    required double fontSize,
    required Color color,
    bool bold = false,
    double letterSpacing = 0,
    double? maxWidth,
    int maxLines = 1,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
          letterSpacing: letterSpacing,
          height: 1.25,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: '...',
    )..layout(maxWidth: maxWidth ?? _width);
    painter.paint(canvas, origin);
  }
}