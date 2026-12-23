import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/achievement.dart';
import '../providers/theme_provider.dart';

/// Shared UI kit so every screen uses the same spacing, radius, and card
/// shape instead of magic numbers copied between files.
class AppKit {
  AppKit._();

  // ---------------- Spacing ----------------
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  // ---------------- Border radius ----------------
  // v12 softens the whole app: one step larger everywhere, so surfaces read
  // as paper slips rather than boxes. Pill is effectively a stadium.
  static const double rSm = 12.0;
  static const double rMd = 16.0;
  static const double rLg = 20.0;
  static const double rXl = 24.0;
  static const double rHero = 28.0;
  static const double rPill = 999.0;

  // ---------------- Typography tokens (v12) ----------------
  /// Display face, bundled for the editorial voice. Only headlines, hero
  /// numbers and page titles use it; anything the user reads for long stays
  /// in the UI face.
  static const String fontDisplay = 'Fraunces';

  static const double fsMicro = 10.0;
  static const double fsCaption = 11.0;
  static const double fsBody = 13.0;
  static const double fsSubtitle = 16.0;
  static const double fsTitle = 20.0;
  static const double fsHeadline = 28.0;
  static const double fsDisplay = 34.0;
  static const double fsHero = 44.0;

  /// Display text: the serif face with a weight and optical size that match
  /// the requested size, tight tracking and short leading. One helper keeps
  /// every headline consistent instead of repeating variations everywhere.
  static TextStyle displayStyle(
    BuildContext context, {
    double size = fsHeadline,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double height = 1.08,
    double letterSpacing = -0.6,
  }) {
    final pal = context.palette;
    return TextStyle(
      fontFamily: fontDisplay,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [
        FontVariation('wght', weight.value.toDouble()),
        FontVariation('opsz', size),
      ],
      color: color ?? pal.textPrimary,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Small uppercase label used above section groups and inside stamps.
  static TextStyle microLabel(BuildContext context, {Color? color}) {
    final pal = context.palette;
    return TextStyle(
      color: color ?? pal.textSecondary,
      fontSize: fsCaption,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
    );
  }

  /// Widest a page body gets. On a tablet the content stays a readable
  /// column instead of stretching edge to edge.
  static const double contentMaxWidth = 720;

  /// Centers and caps a page body for tablets and large windows.
  static Widget contentWidth({required Widget child}) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: contentMaxWidth),
        child: child,
      ),
    );
  }

  // ---------------- Surface tokens ----------------
  /// Cards stay flat. Depth comes from surface color and border, never shadow.
  static const double elevationFlat = 0.0;
  static const double borderWidth = 1.0;

  /// Border opacity on light and dark surfaces. Kept numeric so a palette
  /// can tint any accent without hardcoding alpha in dozens of widgets.
  static const double borderOpacityLight = 0.08;
  static const double borderOpacityDark = 0.10;

  // ---------------- Motion tokens (v12) ----------------
  static const Duration motionFast = Duration(milliseconds: 140);
  static const Duration motionNormal = Duration(milliseconds: 240);
  static const Duration motionSlow = Duration(milliseconds: 380);

  /// UI motion stays under 300ms. [motionSlow] is reserved for entrances and
  /// sheets. Reduced motion keeps the change legible but removes movement.
  static Duration motion(
    BuildContext context, [
    Duration duration = motionNormal,
  ]) => context.motionReduced ? motionFast : duration;

  /// Strong ease-out: fast start, long settle. The default for anything
  /// entering or reacting to a tap.
  static Curve get easeOut => const Cubic(0.23, 1, 0.32, 1);

  /// Strong ease-in-out for elements moving on screen.
  static Curve get easeInOut => const Cubic(0.77, 0, 0.175, 1);

  /// Combines the system font scale with the in-app preference. Clamped so a
  /// huge system scale cannot push the layout past what the app supports.
  static double effectiveTextScale(double system, double inApp) =>
      (system * inApp).clamp(0.85, 2.0);

  /// Short m:ss label for a remaining time, used by the undo chip. Guards
  /// against a negative or absurd duration from a wrong device clock.
  static String countdownLabel(Duration left) {
    final seconds = left.inSeconds.clamp(0, 24 * 3600);
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  // ---------------- Cards ----------------
  /// Plain surface card used everywhere. The hairline is derived from the
  /// card color, so it stays visible in light mode too, and dark paper gets a
  /// whisper of a top highlight like light catching a page.
  static Widget card({
    Key? key,
    required Widget child,
    Color? color,
    double radius = rLg,
    EdgeInsetsGeometry? padding,
    Border? border,
  }) {
    final base = color ?? const Color(0xFF1B1B23);
    final light = base.computeLuminance() > 0.5;
    final hairline = light
        ? const Color(0xFF101015).withValues(alpha: 0.10)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.08);
    return Container(
      key: key,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: light
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.alphaBlend(
                    const Color(0xFFFFFFFF).withValues(alpha: 0.025),
                    base,
                  ),
                  base,
                ],
              ),
        borderRadius: BorderRadius.circular(radius),
        border: border ?? Border.all(color: hairline, width: borderWidth),
      ),
      child: child,
    );
  }

  // ---------------- Buttons ----------------
  static Widget primaryButton({
    required BuildContext context,
    required String label,
    required Future<void> Function()? onPressed,
    bool loading = false,
    Color? backgroundColor,
    double height = 56,
    IconData? icon,
  }) {
    final pal = context.palette;
    final enabled = onPressed != null && !loading;
    final fill = backgroundColor ?? pal.accent;
    final ink = backgroundColor != null ? Colors.white : pal.onAccent;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: _AppPressable(
        enabled: enabled,
        child: ElevatedButton(
          onPressed: enabled ? () => onPressed() : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: fill,
            foregroundColor: ink,
            disabledBackgroundColor: pal.emptyBar,
            disabledForegroundColor: pal.textSecondary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(rPill),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(ink),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18),
                      const SizedBox(width: sm),
                    ],
                    Flexible(child: Text(label)),
                  ],
                ),
        ),
      ),
    );
  }

  static Widget outlineButton({
    required BuildContext context,
    required String label,
    required Future<void> Function()? onPressed,
    bool loading = false,
    Color? foregroundColor,
    double height = 56,
    IconData? icon,
  }) {
    final pal = context.palette;
    final ink = foregroundColor ?? pal.accentText;
    final enabled = onPressed != null && !loading;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: _AppPressable(
        enabled: enabled,
        child: OutlinedButton(
          onPressed: enabled ? () => onPressed() : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            side: BorderSide(color: ink.withValues(alpha: 0.45)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(rPill),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(ink),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18),
                      const SizedBox(width: sm),
                    ],
                    Flexible(child: Text(label)),
                  ],
                ),
        ),
      ),
    );
  }

  // ---------------- Section header ----------------
  /// Small editorial label that opens a group: an accent tick, the title in
  /// caps, and a hairline running to the edge of the column.
  static Widget sectionHeader(
    BuildContext context,
    AppStrings s, {
    required String title,
    String? subtitle,
  }) {
    final pal = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 14,
              height: 2,
              decoration: BoxDecoration(
                color: pal.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: sm),
            // Marked as a heading so screen reader users can jump between
            // sections instead of reading everything linearly.
            Semantics(
              header: true,
              child: Text(title.toUpperCase(), style: microLabel(context)),
            ),
            const SizedBox(width: md),
            Expanded(child: Container(height: 1, color: pal.hairline)),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: xs),
          Text(
            subtitle,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  /// Page title block: an optional micro stamp, the title in the display
  /// face, and an optional supporting line. One shape for every tab so the
  /// app reads as one document.
  static Widget pageHeader(
    BuildContext context, {
    required String title,
    String? subtitle,
    String? stamp,
    Widget? trailing,
  }) {
    final pal = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (stamp != null) ...[
          Text(stamp.toUpperCase(), style: microLabel(context)),
          const SizedBox(height: sm),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: displayStyle(
                    context,
                    size: fsDisplay,
                    height: 1.02,
                    letterSpacing: -0.8,
                  ),
                ),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: md), trailing],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: sm),
          Text(
            subtitle,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: fsSubtitle,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }

  // ---------------- Metric card (shared between Stats & Profile) ----------------
  static Widget metricCard(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    final pal = context.palette;
    return card(
      color: pal.surface,
      padding: const EdgeInsets.all(lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: pal.accentText),
          const SizedBox(height: md),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(
              context,
              size: fsHeadline,
              height: 1.0,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: xs),
          Text(
            label,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: fsCaption,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Toggle row (quick wins / chaos / haptics) ----------------
  static Widget toggleRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String? subtitle,
    required bool value,
    required void Function()? onChanged,
    bool bare = false,
  }) {
    final pal = context.palette;
    final content = InkWell(
      borderRadius: BorderRadius.circular(rMd),
      onTap: () => onChanged?.call(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: lg, vertical: md),
        child: Row(
          children: [
            Icon(icon, size: 20, color: pal.textSecondary),
            const SizedBox(width: md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: pal.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: fsBody,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: xs),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: pal.textSecondary,
                        fontSize: fsCaption,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: (_) => onChanged?.call(),
              activeThumbColor: pal.accent,
            ),
          ],
        ),
      ),
    );
    if (bare) return content;
    return card(color: pal.surface, child: content);
  }

  /// Black or white, whichever reads on [background]. Snackbars often carry a
  /// semantic fill, so the label cannot assume the theme's text color.
  static Color _inkOn(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? Colors.white
      : Colors.black;

  // ---------------- SnackBar helpers ----------------
  static void showXp(
    BuildContext context,
    AppStrings s, {
    required int gained,
    bool usedFreeze = false,
    VoidCallback? onUndo,
  }) {
    final pal = context.palette;
    final fill = gained > 0 ? pal.success : pal.textSecondary;
    final ink = _inkOn(fill);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          gained > 0 ? s.xpSnack(gained) : s.skippedSnack,
          style: TextStyle(color: ink),
        ),
        backgroundColor: fill,
        action: onUndo != null
            ? SnackBarAction(
                label: s.undoAction,
                textColor: ink,
                onPressed: onUndo,
              )
            : null,
      ),
    );
    if (usedFreeze) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.ac_unit, size: 16, color: _inkOn(pal.accent)),
              const SizedBox(width: sm),
              Expanded(child: Text(s.freezeUsed)),
            ],
          ),
          backgroundColor: pal.accent,
        ),
      );
    }
  }

  static void showAchievements(
    BuildContext context,
    AppStrings s,
    List<Achievement> unlocked,
    String code,
  ) {
    final pal = context.palette;
    for (final a in unlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${s.achievementSnack} ${a.emoji} ${localizedTitle(en: a.title, id: a.titleId, code: code)}',
            style: TextStyle(color: _inkOn(pal.accent)),
          ),
          backgroundColor: pal.accent,
        ),
      );
    }
  }

  // ---------------- New components (v5) ----------------

  /// Selectable chip used for filters and one-of-many choices. Selection is a
  /// solid accent fill with a computed label color, so it reads as pressed in
  /// instead of merely tinted.
  static Widget chip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback? onTap,
    IconData? icon,
  }) {
    final pal = context.palette;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(rPill),
        child: AnimatedContainer(
          duration: motion(context),
          curve: easeOut,
          padding: const EdgeInsets.symmetric(horizontal: md, vertical: sm),
          decoration: BoxDecoration(
            color: selected
                ? pal.accent
                : pal.surfaceElevated.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(rPill),
            border: Border.all(
              color: selected
                  ? pal.accent
                  : pal.textSecondary.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected ? pal.onAccent : pal.textSecondary,
                ),
                const SizedBox(width: xs),
              ],
              AnimatedDefaultTextStyle(
                duration: motion(context),
                curve: easeOut,
                style: TextStyle(
                  color: selected ? pal.onAccent : pal.textSecondary,
                  fontSize: fsBody,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shimmer placeholder used while data loads. Animation is skipped when
  /// the platform or the user asked for reduced motion.
  static Widget skeleton(
    BuildContext context, {
    required double width,
    required double height,
    double radius = rSm,
  }) {
    final pal = context.palette;
    final reduce = context.motionReduced;
    return AnimatedContainer(
      duration: motion(context, motionSlow),
      curve: easeInOut,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: pal.emptyBar,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: reduce ? null : const _Shimmer(),
    );
  }

  /// A titled group of rows on one surface. This is the calm replacement for
  /// a stack of separately bordered cards: one header, one container, many
  /// compact rows.
  static Widget zone({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    final pal = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: xs, bottom: sm),
          child: Text(title.toUpperCase(), style: microLabel(context)),
        ),
        Container(
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(rLg),
            border: Border.all(color: pal.hairline),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(rLg),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: lg,
                      endIndent: lg,
                      color: pal.hairline,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// One row inside [zone]: a tile icon, a title, an optional subtitle and a
  /// trailing widget. The whole row is tappable when [onTap] is set, and a
  /// chevron hints at it when no trailing content is supplied.
  static Widget row({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final pal = context.palette;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: lg, vertical: md),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pal.surfaceElevated.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(rSm),
            ),
            child: Icon(icon, size: 17, color: pal.textSecondary),
          ),
          const SizedBox(width: md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: pal.textPrimary,
                    fontSize: fsBody,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: fsCaption,
                    ),
                  ),
              ],
            ),
          ),
          trailing ??
              (onTap != null
                  ? Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: pal.textSecondary.withValues(alpha: 0.6),
                    )
                  : const SizedBox.shrink()),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }

  /// Empty state with an optional action so a blank screen always offers a
  /// next step instead of only explaining why it is empty.
  static Widget emptyState(
    BuildContext context, {
    required String emoji,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final pal = context.palette;
    return Padding(
      padding: const EdgeInsets.all(xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // The emoji is an illustration; the title and subtitle carry the
          // meaning, so screen readers should not announce it.
          ExcludeSemantics(
            child: Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    pal.accent.withValues(alpha: 0.22),
                    pal.accent.withValues(alpha: 0),
                  ],
                ),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 40)),
            ),
          ),
          const SizedBox(height: md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: displayStyle(context, size: fsTitle, height: 1.15),
          ),
          const SizedBox(height: sm),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: fsBody,
              height: 1.5,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: lg),
            OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                foregroundColor: pal.accentText,
                side: BorderSide(color: pal.accentText.withValues(alpha: 0.45)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(rPill),
                ),
              ),
              child: Text(actionLabel),
            ),
          ],
        ],
      ),
    );
  }

  /// Bottom sheet shell with a consistent grabber and safe padding.
  static Widget sheetShell(BuildContext context, {required Widget child}) {
    final pal = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: pal.surfaceElevated,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(rXl)),
        border: Border(top: BorderSide(color: pal.hairline)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: md),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: pal.textSecondary.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(rPill),
              ),
            ),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}

/// One-shot entrance: fades and lifts its child into place when first built.
/// No timers, so it settles immediately and never keeps a frame scheduled.
class AppEntrance extends StatelessWidget {
  final Widget child;
  const AppEntrance({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (context.motionReduced) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppKit.motion(context, AppKit.motionSlow),
      curve: AppKit.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        // Keep the semantics tree during the fade so screen readers and
        // tests see the content from the first frame.
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 10),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Press feedback for filled controls: scales down a touch while a finger is
/// down and springs back on release. Uses a raw [Listener] so it composes with
/// the button's own gesture instead of competing with it in the arena.
class _AppPressable extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const _AppPressable({required this.child, this.enabled = true});

  @override
  State<_AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<_AppPressable> {
  bool _pressed = false;

  void _set(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: AppKit.motion(context, AppKit.motionFast),
        curve: AppKit.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Self-contained disclosure: a row header that expands its children in
/// place. Stateful on its own, so a screen can stay stateless while its
/// long tail becomes collapsible.
class AppDisclosure extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final List<Widget> children;
  final bool initiallyOpen;

  const AppDisclosure({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    this.subtitle,
    this.initiallyOpen = false,
  });

  @override
  State<AppDisclosure> createState() => _AppDisclosureState();
}

class _AppDisclosureState extends State<AppDisclosure> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Column(
      children: [
        // Screen readers hear whether the row is expanded, not just that it
        // is a button.
        Semantics(
          expanded: _open,
          child: AppKit.row(
            context: context,
            icon: widget.icon,
            title: widget.title,
            subtitle: widget.subtitle,
            onTap: () => setState(() => _open = !_open),
            trailing: AnimatedRotation(
              turns: _open ? 0.5 : 0,
              duration: AppKit.motion(context, AppKit.motionFast),
              child: Icon(
                Icons.expand_more,
                size: 20,
                color: pal.textSecondary,
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: AppKit.motion(context),
          curve: AppKit.easeOut,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppKit.lg,
                    0,
                    AppKit.lg,
                    AppKit.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: widget.children,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Lightweight shimmer for skeleton placeholders. Uses a single controller
/// and transform/opacity only, so it stays cheap while data loads.
class _Shimmer extends StatefulWidget {
  const _Shimmer();

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shift = -1.0 + 2.0 * _controller.value;
        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              Colors.transparent,
              Colors.white.withValues(alpha: 0.22),
              Colors.transparent,
            ],
            stops: const [0.0, 0.5, 1.0],
            begin: Alignment(shift, 0),
            end: Alignment(shift + 1, 0),
          ).createShader(bounds),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}
