import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/achievement.dart';
import '../providers/theme_provider.dart';
import '../widgets/kit.dart';

class AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final bool unlocked;

  const AchievementBadge({
    super.key,
    required this.achievement,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final code = s.code;
    return AnimatedContainer(
      duration: AppKit.motion(context),
      curve: AppKit.easeOut,
      padding: const EdgeInsets.all(AppKit.lg),
      decoration: BoxDecoration(
        color: unlocked ? null : pal.surface,
        gradient: unlocked
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                    pal.accent.withValues(alpha: 0.18),
                    pal.surface,
                  ),
                  pal.surface,
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(AppKit.rLg),
        border: Border.all(
          color: unlocked ? pal.accent.withValues(alpha: 0.45) : pal.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: unlocked
                      ? pal.accent.withValues(alpha: 0.18)
                      : pal.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppKit.rSm),
                ),
                child: Opacity(
                  opacity: unlocked ? 1 : 0.35,
                  child: Text(
                    achievement.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                unlocked ? Icons.verified_rounded : Icons.lock_outline,
                size: 16,
                color: unlocked
                    ? pal.accentText
                    : pal.textSecondary.withValues(alpha: 0.6),
              ),
            ],
          ),
          const Spacer(),
          Text(
            unlocked
                ? localizedTitle(
                    en: achievement.title,
                    id: achievement.titleId,
                    code: code,
                  )
                : s.lockedName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: unlocked ? pal.textPrimary : pal.textSecondary,
              fontWeight: FontWeight.bold,
              fontSize: AppKit.fsBody,
              height: 1.25,
            ),
          ),
          const SizedBox(height: AppKit.xs),
          Text(
            unlocked
                ? localizedTitle(
                    en: achievement.description,
                    id: achievement.descriptionId,
                    code: code,
                  )
                : s.lockedDesc,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
