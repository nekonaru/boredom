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
  static const double rSm = 10.0;
  static const double rMd = 14.0;
  static const double rLg = 16.0;
  static const double rXl = 18.0;
  static const double rPill = 28.0;

  // ---------------- Typography tokens (v5) ----------------
  static const double fsCaption = 11.0;
  static const double fsBody = 13.0;
  static const double fsSubtitle = 16.0;
  static const double fsTitle = 20.0;
  static const double fsHeadline = 28.0;
  static const double fsDisplay = 34.0;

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

  // ---------------- Motion tokens (v5) ----------------
  static const Duration motionFast = Duration(milliseconds: 150);
  static const Duration motionNormal = Duration(milliseconds: 250);
  static const Duration motionSlow = Duration(milliseconds: 400);

  /// UI motion stays under 300ms. [motionSlow] is reserved for entrances and
  /// sheets. Reduced motion keeps the change legible but removes movement.
  static Duration motion(
    BuildContext context, [
    Duration duration = motionNormal,
  ]) => context.motionReduced ? motionFast : duration;

  static Curve get easeOut => Curves.easeOutCubic;
  static Curve get easeInOut => Curves.easeInOutCubic;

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
  /// Plain surface card used everywhere. Defaults to a subtle border so
  /// every card reads as a discrete surface in both dark and light themes.
  static Widget card({
    Key? key,
    required Widget child,
    Color? color,
    double radius = rLg,
    EdgeInsetsGeometry? padding,
    Border? border,
  }) {
    return Container(
      key: key,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border:
            border ??
            Border.all(
              color: const Color(0xFFFFFFFF).withValues(alpha: 0.06),
              width: 1,
            ),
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
  }) {
    final pal = context.palette;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : () => onPressed?.call(),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? pal.accent,
          // Computed, not hardcoded white: on a bright accent white fails.
          foregroundColor: backgroundColor != null
              ? Colors.white
              : pal.onAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(rPill),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Text(label),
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
  }) {
    final pal = context.palette;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: loading ? null : () => onPressed?.call(),
        style: OutlinedButton.styleFrom(
          foregroundColor: foregroundColor ?? pal.accent,
          side: BorderSide(color: foregroundColor ?? pal.accent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(rPill),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Text(label),
      ),
    );
  }

  // ---------------- Section header ----------------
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
        // Marked as a heading so screen reader users can jump between
        // sections instead of reading everything linearly.
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
          ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: pal.textSecondary),
          const SizedBox(height: sm),
          Text(
            value,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: xs),
          Text(label, style: TextStyle(color: pal.textSecondary, fontSize: 12)),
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
  }) {
    final pal = context.palette;
    return card(
      color: pal.surface,
      child: InkWell(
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
                        fontSize: 13,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: xs),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: pal.textSecondary,
                          fontSize: 11,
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
      ),
    );
  }

  // ---------------- SnackBar helpers ----------------
  static void showXp(
    BuildContext context,
    AppStrings s, {
    required int gained,
    bool usedFreeze = false,
    VoidCallback? onUndo,
  }) {
    final pal = context.palette;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(gained > 0 ? s.xpSnack(gained) : s.skippedSnack),
        backgroundColor: gained > 0 ? pal.success : pal.textSecondary,
        action: onUndo != null
            ? SnackBarAction(
                label: s.undoAction,
                textColor: Colors.white,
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
              const Icon(Icons.ac_unit, size: 16, color: Colors.white),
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
          ),
          backgroundColor: pal.accent,
        ),
      );
    }
  }

  // ---------------- New components (v5) ----------------

  /// Selectable chip used for filters and one-of-many choices.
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
                ? pal.accent.withValues(alpha: 0.2)
                : pal.emptyBar.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(rPill),
            border: Border.all(
              color: selected
                  ? pal.accent
                  : pal.textSecondary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected ? pal.accent : pal.textSecondary,
                ),
                const SizedBox(width: xs),
              ],
              Text(
                label,
                style: TextStyle(
                  color: selected ? pal.accentText : pal.textSecondary,
                  fontSize: fsBody,
                  fontWeight: FontWeight.w600,
                ),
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
          padding: const EdgeInsets.only(left: sm, bottom: sm),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: fsCaption,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(rLg),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(rLg),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      color: pal.emptyBar.withValues(alpha: 0.6),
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

  /// One row inside [zone]: a thin icon, a title, an optional subtitle and a
  /// trailing widget. The whole row is tappable when [onTap] is set.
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
          Icon(icon, size: 18, color: pal.textSecondary),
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
          ?trailing,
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
            child: Text(emoji, style: const TextStyle(fontSize: 40)),
          ),
          const SizedBox(height: md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: fsTitle,
              fontWeight: FontWeight.bold,
            ),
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
                foregroundColor: pal.accent,
                side: BorderSide(color: pal.accent),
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
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: sm),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: pal.emptyBar,
                borderRadius: BorderRadius.circular(rPill),
              ),
            ),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }

  // ---------------- Animations ----------------

  /// Directional slide + fade for tab switches. Moving right advances the
  /// tab, moving left goes back, so the direction matches the gesture.
  static Widget pageDirectionalTransition({
    required Widget child,
    required Key key,
    required bool forward,
    required Duration duration,
  }) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: easeOut,
      switchOutCurve: easeInOut,
      transitionBuilder: (widget, animation) {
        final direction = forward ? 1.0 : -1.0;
        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset(direction * 0.06, 0),
            end: Offset.zero,
          ).animate(animation),
          child: FadeTransition(opacity: animation, child: widget),
        );
      },
      child: KeyedSubtree(key: key, child: child),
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
