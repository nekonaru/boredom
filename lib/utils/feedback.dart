import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/boredom_provider.dart';

/// Haptic kinds map to distinct taps so an event can be felt, not just seen.
/// All of them honor the user setting in Profile and call from handlers only.
enum HapticKind { tap, accept, success }

bool _enabled(BuildContext context) =>
    context.read<BoredomProvider>().hapticsEnabled;

/// Light tap for ordinary controls. Kept as the default helper so existing
/// call sites do not need to change.
void buzzIfEnabled(BuildContext context) => haptic(context, HapticKind.tap);

void haptic(BuildContext context, HapticKind kind) {
  if (!_enabled(context)) return;
  switch (kind) {
    case HapticKind.tap:
      HapticFeedback.lightImpact();
    case HapticKind.accept:
      HapticFeedback.mediumImpact();
    case HapticKind.success:
      HapticFeedback.heavyImpact();
  }
}
