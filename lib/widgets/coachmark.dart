import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

/// Lightweight host for a one-time hint placed over its child.
///
/// Storage stays in the provider: [seen] is the set of ids that were already
/// shown and [onSeen] records a new id when the user dismisses the hint. The
/// overlay is a Stack with a Positioned banner, with no animation.
class CoachmarkHost extends StatefulWidget {
  const CoachmarkHost({
    super.key,
    required this.id,
    required this.message,
    required this.child,
    required this.enabled,
    required this.seen,
    required this.onSeen,
  });

  final String id;
  final String message;
  final Widget child;
  final bool enabled;
  final Set<String> seen;
  final ValueChanged<String> onSeen;

  @override
  State<CoachmarkHost> createState() => _CoachmarkHostState();
}

class _CoachmarkHostState extends State<CoachmarkHost> {
  bool _dismissed = false;

  @override
  void didUpdateWidget(covariant CoachmarkHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      _dismissed = false;
    }
  }

  void _handleDismiss() {
    if (_dismissed) {
      return;
    }
    setState(() => _dismissed = true);
    widget.onSeen(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.enabled &&
        !_dismissed &&
        !widget.seen.contains(widget.id);
    if (!visible) {
      return widget.child;
    }

    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _handleDismiss,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      minimumSize: const Size(44, 44),
                    ),
                    child: Text(context.str.gotIt),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
