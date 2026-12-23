import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/user_progress.dart';
import '../providers/theme_provider.dart';
import '../widgets/kit.dart';

/// Level identity and progress in one compact strip: a filled level badge,
/// the rank title with its XP count, and a thick animated track.
class XpBar extends StatelessWidget {
  final UserProgress progress;
  const XpBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final s = context.str;
    final ratio = progress.levelProgress.clamp(0.0, 1.0);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppKit.md,
            vertical: AppKit.sm,
          ),
          decoration: BoxDecoration(
            color: pal.accent,
            borderRadius: BorderRadius.circular(AppKit.rSm),
          ),
          child: Text(
            '${progress.level}',
            style: AppKit.displayStyle(
              context,
              size: AppKit.fsSubtitle,
              weight: FontWeight.w700,
              color: pal.onAccent,
              height: 1.0,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(width: AppKit.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      progress.levelTitleFor(s.code),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: pal.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: AppKit.fsBody,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppKit.sm),
                  Text(
                    '${progress.xpIntoCurrentLevel}/${progress.xpNeededForNextLevel} XP',
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: AppKit.fsCaption,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppKit.sm),
              Semantics(
                label: progress.levelTitleFor(s.code),
                value:
                    '${progress.xpIntoCurrentLevel}/${progress.xpNeededForNextLevel} XP',
                child: _XpTrack(ratio: ratio, color: pal.accent),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _XpTrack extends StatelessWidget {
  final double ratio;
  final Color color;

  const _XpTrack({required this.ratio, required this.color});

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: ratio),
        duration: AppKit.motion(context, const Duration(milliseconds: 600)),
        curve: AppKit.easeOut,
        builder: (context, value, _) => SizedBox(
          height: 8,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: pal.emptyBar,
                  borderRadius: BorderRadius.circular(AppKit.rPill),
                ),
              ),
              // Width is animated on purpose: an 8px bar relayouts nothing
              // around it, and a gradient fill reads richer than a flat one.
              Container(
                width: constraints.maxWidth * value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: 0.65), color],
                  ),
                  borderRadius: BorderRadius.circular(AppKit.rPill),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
