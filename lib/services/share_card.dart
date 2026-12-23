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
    try {
      final bytes = await renderMissionPng(
        emoji: emoji,
        title: title,
        description: description,
        xp: xp,
        level: level,
        levelTitle: levelTitle,
        accent: accent,
        palette: palette,
        code: code,
        background: background,
      );
      await SharePlus.instance.share(
        ShareParams(
          text: code == 'id'
              ? 'Level $level di Boredom'
              : 'Level $level on Boredom',
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'image/png',
              name: 'boredom.png',
            ),
          ],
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
    try {
      final bytes = await renderMonthlyPng(
        missions: missions,
        xp: xp,
        streak: streak,
        topCategory: topCategory,
        code: code,
        accent: accent,
        palette: palette,
        background: background,
      );
      await SharePlus.instance.share(
        ShareParams(
          text: code == 'id'
              ? 'Laporan bulanan Boredom saya'
              : 'My Boredom monthly recap',
          files: [
            XFile.fromData(
              bytes,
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

  /// Draws the mission card and returns the PNG bytes.
  ///
  /// Content flows from the measured height of the previous line instead of
  /// fixed offsets, so a long title can never paint over the description or
  /// the footer.
  @visibleForTesting
  static Future<Uint8List> renderMissionPng({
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
  }) async {
    // Null means no palette was supplied. Fall back to the legacy dark set so
    // existing callers keep the same card colors without passing a palette.
    final pal = palette ?? AppPalette.dark(const Color(0xFF7C6CFF));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    _paper(canvas, pal, accent, background);

    const x = 120.0;
    const maxW = _width - 240;
    var y = 140.0;

    _microRow(
      canvas,
      left: code == 'id' ? 'MISI SELESAI' : 'MISSION COMPLETE',
      right: 'BOREDOM',
      y: y,
      accent: accent,
      pal: pal,
    );
    y += 120;

    _text(canvas, emoji, Offset(x, y), fontSize: 120, color: pal.textPrimary);
    y += 190;

    y += _text(
      canvas,
      title,
      Offset(x, y),
      fontSize: 76,
      color: pal.textPrimary,
      display: true,
      weight: FontWeight.w600,
      letterSpacing: -1.5,
      maxWidth: maxW,
      maxLines: 2,
    );
    y += 24;

    _text(
      canvas,
      description,
      Offset(x, y),
      fontSize: 38,
      color: pal.textSecondary,
      maxWidth: maxW,
      maxLines: 3,
      height: 1.35,
    );

    // Footer is anchored to the bottom, so it never depends on how many
    // lines the title took.
    _footerRule(canvas, pal, accent);
    _text(
      canvas,
      '+$xp XP',
      const Offset(x, 862),
      fontSize: 64,
      color: pal.success,
      display: true,
      weight: FontWeight.w600,
      letterSpacing: -1,
    );
    _text(
      canvas,
      'LV.$level  $levelTitle',
      const Offset(x, 962),
      fontSize: 34,
      color: pal.textSecondary,
      letterSpacing: 0.5,
      maxWidth: _width - 240,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(_width.toInt(), _height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  /// Draws the monthly recap card and returns the PNG bytes.
  @visibleForTesting
  static Future<Uint8List> renderMonthlyPng({
    required int missions,
    required int xp,
    required int streak,
    required String topCategory,
    required String code,
    required Color accent,
    AppPalette? palette,
    Color? background,
  }) async {
    // Same fallback as shareMission: callers without a palette get the
    // legacy dark colors, while a supplied palette drives every text color.
    final pal = palette ?? AppPalette.dark(const Color(0xFF7C6CFF));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    _paper(canvas, pal, accent, background);

    const x = 120.0;
    _microRow(
      canvas,
      left: code == 'id' ? 'LAPORAN BULANAN' : 'MONTHLY RECAP',
      right: 'BOREDOM',
      y: 140,
      accent: accent,
      pal: pal,
    );

    _text(
      canvas,
      '$missions',
      const Offset(x, 300),
      fontSize: 220,
      color: pal.textPrimary,
      display: true,
      weight: FontWeight.w600,
      letterSpacing: -6,
      height: 1.0,
    );
    _text(
      canvas,
      code == 'id' ? 'misi selesai' : 'missions done',
      const Offset(x, 530),
      fontSize: 40,
      color: pal.textSecondary,
    );

    _text(
      canvas,
      '+$xp XP',
      const Offset(x, 660),
      fontSize: 72,
      color: pal.success,
      display: true,
      weight: FontWeight.w600,
      letterSpacing: -1,
    );
    _text(
      canvas,
      'streak: $streak   |   $topCategory',
      const Offset(x, 752),
      fontSize: 34,
      color: pal.textSecondary,
      maxWidth: _width - 240,
    );

    _footerRule(canvas, pal, accent);
    _text(
      canvas,
      code == 'id'
          ? 'Buku lapangan saku, sepenuhnya offline'
          : 'A pocket field guide, fully offline',
      const Offset(x, 892),
      fontSize: 32,
      color: pal.textSecondary,
      maxWidth: _width - 240,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(_width.toInt(), _height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  /// Paints the page and the rounded paper sheet every card sits on.
  static void _paper(
    Canvas canvas,
    AppPalette pal,
    Color accent,
    Color? background,
  ) {
    final size = Size(_width, _height);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = background ?? pal.background,
    );
    final sheet = RRect.fromRectAndRadius(
      const Rect.fromLTWH(40, 40, _width - 80, _height - 80),
      const Radius.circular(56),
    );
    canvas.drawRRect(sheet, Paint()..color = pal.surface);
    canvas.drawRRect(
      sheet,
      Paint()
        ..color = pal.textSecondary.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // A thin accent strip at the top of the sheet, the card's only chrome.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(80, 80, _width - 160, 10),
        const Radius.circular(5),
      ),
      Paint()..color = accent.withValues(alpha: 0.55),
    );
  }

  /// One small caps row: the card's kind on the left, the brand on the right.
  static void _microRow(
    Canvas canvas, {
    required String left,
    required String right,
    required double y,
    required Color accent,
    required AppPalette pal,
  }) {
    _text(
      canvas,
      left,
      Offset(120, y),
      fontSize: 30,
      color: accent,
      letterSpacing: 5,
      weight: FontWeight.w700,
    );
    _text(
      canvas,
      right,
      Offset(120, y),
      fontSize: 30,
      color: pal.textSecondary,
      letterSpacing: 5,
      weight: FontWeight.w700,
      maxWidth: _width - 240,
      alignRight: true,
    );
  }

  /// Hairline rule above the footer block.
  static void _footerRule(Canvas canvas, AppPalette pal, Color accent) {
    canvas.drawRect(
      const Rect.fromLTWH(120, 812, _width - 240, 2),
      Paint()..color = pal.textSecondary.withValues(alpha: 0.2),
    );
    canvas.drawRect(
      const Rect.fromLTWH(120, 812, 96, 2),
      Paint()..color = accent,
    );
  }

  /// Draws [text] at [origin] and returns its painted height, so callers can
  /// stack blocks without guessing. Overflow is ellipsized by maxLines.
  static double _text(
    Canvas canvas,
    String text,
    Offset origin, {
    required double fontSize,
    required Color color,
    bool display = false,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 0,
    double? maxWidth,
    int maxLines = 1,
    double height = 1.25,
    bool alignRight = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          letterSpacing: letterSpacing,
          height: height,
          fontFamily: display ? 'Fraunces' : null,
          fontVariations: display
              ? [ui.FontVariation('wght', weight.value.toDouble())]
              : null,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: alignRight ? TextAlign.right : TextAlign.left,
      maxLines: maxLines,
      ellipsis: '...',
    )..layout(maxWidth: maxWidth ?? _width);
    final dx = alignRight ? (maxWidth ?? _width) - painter.width : 0.0;
    painter.paint(canvas, origin + Offset(dx, 0));
    return painter.height;
  }
}
