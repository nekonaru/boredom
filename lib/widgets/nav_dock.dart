import 'package:flutter/material.dart';

import '../providers/theme_provider.dart';
import 'kit.dart';

/// One destination in the bottom dock.
class NavDockItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const NavDockItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Floating bottom navigation: one paper strip with a sliding accent
/// indicator, icon that grows on selection and a label that stays legible at
/// large text scales. Replaces the stock NavigationBar so the app's own
/// shape language reaches the chrome too.
class AppNavDock extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<NavDockItem> items;

  const AppNavDock({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final light = Theme.of(context).brightness == Brightness.light;
    final duration = AppKit.motion(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppKit.md,
        AppKit.xs,
        AppKit.md,
        AppKit.sm,
      ),
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(AppKit.rXl + 4),
          border: Border.all(color: pal.hairline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: light ? 0.08 : 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppKit.rXl + 4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / items.length;
              const inset = 6.0;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: duration,
                    curve: AppKit.easeOut,
                    left: selectedIndex * itemWidth + inset,
                    top: inset,
                    bottom: inset,
                    width: itemWidth - inset * 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: pal.accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppKit.rPill),
                        border: Border.all(
                          color: pal.accent.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: _DockEntry(
                            item: items[i],
                            selected: i == selectedIndex,
                            onTap: () => onSelected(i),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DockEntry extends StatelessWidget {
  final NavDockItem item;
  final bool selected;
  final VoidCallback onTap;

  const _DockEntry({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final ink = selected ? pal.accentText : pal.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1.0,
              duration: AppKit.motion(context, AppKit.motionNormal),
              curve: AppKit.easeOut,
              child: Icon(
                selected ? item.selectedIcon : item.icon,
                size: 22,
                color: ink,
              ),
            ),
            const SizedBox(height: 2),
            // The dock is chrome: clamp the scale so a 2x system setting
            // cannot push the label out of its slot, while still honoring
            // a larger-than-default preference.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: AnimatedDefaultTextStyle(
                duration: AppKit.motion(context, AppKit.motionNormal),
                curve: AppKit.easeOut,
                style: TextStyle(
                  color: ink,
                  fontSize: AppKit.fsMicro,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.2,
                  height: 1.1,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
