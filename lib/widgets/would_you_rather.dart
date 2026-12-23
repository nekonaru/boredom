import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/mission.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import 'kit.dart';

/// Two missions, one decision. A lighter alternative to rerolling when the
/// user cannot pick. Returns true when a mission was started.
Future<bool?> showWouldYouRather(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _WouldYouRather(),
  );
}

class _WouldYouRather extends StatelessWidget {
  const _WouldYouRather();

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    // Computed once per open, guarded by the normal generator rules.
    final options = context.read<BoredomProvider>().wouldYouRatherOptions();
    return AppKit.sheetShell(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppKit.lg,
          AppKit.md,
          AppKit.lg,
          AppKit.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.ratherTitle,
              style: AppKit.displayStyle(
                context,
                size: AppKit.fsTitle,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: AppKit.xs),
            Text(
              s.ratherDesc,
              style: TextStyle(
                color: pal.textSecondary,
                fontSize: AppKit.fsBody,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppKit.md),
            for (final mission in options)
              Padding(
                padding: const EdgeInsets.only(bottom: AppKit.sm),
                child: AppKit.card(
                  color: pal.surface,
                  padding: const EdgeInsets.all(AppKit.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            mission.emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(width: AppKit.sm),
                          Expanded(
                            child: Text(
                              localizedTitle(
                                en: mission.title,
                                id: mission.titleId,
                                code: s.code,
                              ),
                              style: AppKit.displayStyle(
                                context,
                                size: AppKit.fsSubtitle,
                                weight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          Text(
                            s.minutesShort(mission.maxTime.minutes),
                            style: TextStyle(
                              color: pal.textSecondary,
                              fontSize: AppKit.fsCaption,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppKit.sm),
                      SizedBox(
                        width: double.infinity,
                        child: AppKit.outlineButton(
                          context: context,
                          label: s.ratherPick,
                          height: 44,
                          onPressed: () async {
                            final provider = context.read<BoredomProvider>();
                            final started = provider.startChosen(mission);
                            if (started == null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(s.microBusy)),
                              );
                              return;
                            }
                            if (context.mounted) {
                              Navigator.of(context).pop(true);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
