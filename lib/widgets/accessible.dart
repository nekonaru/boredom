import 'package:flutter/material.dart';

import '../widgets/kit.dart';

/// Icon button with an explicit semantics label and a 44x44 minimum hit area.
/// The tooltip doubles as the label so assistive tech and tooltip finders
/// resolve the same text.
class AccessibleIconButton extends StatelessWidget {
  const AccessibleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tooltip,
      button: true,
      enabled: onPressed != null,
      container: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: IconButton(
          icon: Icon(icon, color: color),
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// Card with an optional semantics label, built from the shared AppKit card.
class AccessibleCard extends StatelessWidget {
  const AccessibleCard({
    super.key,
    required this.child,
    this.semanticLabel,
  });

  final Widget child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final card = AppKit.card(child: child);
    if (semanticLabel == null) {
      return Semantics(child: card);
    }
    return Semantics(
      label: semanticLabel,
      container: true,
      child: ExcludeSemantics(child: card),
    );
  }
}
