import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/wish_item.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import 'accessible.dart';
import 'kit.dart';

/// Someday list: capture things to try, then turn one into a custom mission.
class WishListSection extends StatefulWidget {
  const WishListSection({super.key});

  @override
  State<WishListSection> createState() => _WishListSectionState();
}

class _WishListSectionState extends State<WishListSection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final wishes = context.select<BoredomProvider, List<WishItem>>(
      (p) => p.wishes,
    );
    final provider = context.read<BoredomProvider>();

    Future<void> add() async {
      if (_controller.text.trim().isEmpty) return;
      await provider.addWish(_controller.text);
      _controller.clear();
    }

    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.wishTitle,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsSubtitle,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppKit.xs),
          Text(
            s.wishDesc,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
            ),
          ),
          const SizedBox(height: AppKit.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLength: WishItem.maxLength,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => add(),
                  decoration: InputDecoration(
                    hintText: s.wishHint,
                    counterText: '',
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: AppKit.sm),
              AccessibleIconButton(
                icon: Icons.add,
                tooltip: s.wishTitle,
                color: pal.accent,
                onPressed: add,
              ),
            ],
          ),
          const SizedBox(height: AppKit.sm),
          if (wishes.isEmpty)
            Text(
              s.wishEmpty,
              style: TextStyle(
                color: pal.textSecondary,
                fontSize: AppKit.fsBody,
              ),
            )
          else
            for (final wish in wishes)
              Padding(
                padding: const EdgeInsets.only(top: AppKit.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        wish.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: pal.textPrimary,
                          fontSize: AppKit.fsBody,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => provider.wishToMission(wish.id),
                      child: Text(s.wishMakeMission),
                    ),
                    AccessibleIconButton(
                      icon: Icons.close,
                      tooltip: s.deleteConfirm,
                      color: pal.textSecondary,
                      onPressed: () => provider.removeWish(wish.id),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
