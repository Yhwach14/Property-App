import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FloatingCapsuleNavBar extends StatelessWidget {
  const FloatingCapsuleNavBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.items,
    this.collapsed = false,
    this.onExpandRequested,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;
  final List<CapsuleNavItem> items;

  final bool collapsed;

  final VoidCallback? onExpandRequested;

  static const double barHeight = 64;
  static const double horizontalMargin = 20;
  static const double bottomMargin = 10;

  static const double _collapsedWidth = 72;

  static const Duration _barDuration = Duration(milliseconds: 300);
  static const Duration _contentDuration = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = colorScheme.surfaceContainerHighest.withValues(
      alpha: isDark ? 0.72 : 0.86,
    );
    final borderColor = colorScheme.outline.withValues(alpha: 0.28);
    final shadowColor = colorScheme.shadow.withValues(alpha: 0.22);

    final radius = BorderRadius.circular(40);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalMargin,
        8,
        horizontalMargin,
        bottomMargin + bottomInset,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fullWidth = constraints.maxWidth;
          return Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: _barDuration,
              curve: Curves.easeOutCubic,
              width: collapsed ? _collapsedWidth : fullWidth,
              height: barHeight,
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: radius,
                      border: Border.all(color: borderColor),
                    ),
                    child: AnimatedSwitcher(
                      duration: _contentDuration,
                      child: collapsed
                          ? _buildCollapsedContent()
                          : _buildExpandedContent(fullWidth),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildExpandedContent(double fullWidth) {
    return OverflowBox(
      key: const ValueKey('expanded'),
      alignment: Alignment.center,
      maxWidth: fullWidth,
      child: SizedBox(
        width: fullWidth,
        height: barHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = constraints.maxWidth / items.length;
            final selectedFill = Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.18);
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  left: currentIndex * slotWidth + 5,
                  top: 5,
                  bottom: 5,
                  width: slotWidth - 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selectedFill,
                      borderRadius: BorderRadius.circular(32),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _CapsuleNavButton(
                          item: items[i],
                          selected: currentIndex == i,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onChanged(i);
                          },
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCollapsedContent() {
    return SizedBox(
      key: ValueKey('collapsed-$currentIndex'),
      width: _collapsedWidth,
      height: barHeight,
      child: _CapsuleNavButton(
        item: items[currentIndex],
        selected: true,
        onTap: () {
          HapticFeedback.selectionClick();
          onExpandRequested?.call();
        },
      ),
    );
  }
}

class CapsuleNavItem {
  const CapsuleNavItem({
    required this.label,
    this.icon,
    this.activeIcon,
    this.child,
  });

  final String label;
  final IconData? icon;
  final IconData? activeIcon;
  final Widget? child;
}

class _CapsuleNavButton extends StatelessWidget {
  const _CapsuleNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final CapsuleNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final iconColor = selected
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        splashColor: colorScheme.primary.withValues(alpha: 0.12),
        child: Center(
          child:
              item.child ??
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  selected ? (item.activeIcon ?? item.icon) : item.icon,
                  key: ValueKey(selected),
                  color: iconColor,
                  size: 26,
                ),
              ),
        ),
      ),
    );
  }
}
