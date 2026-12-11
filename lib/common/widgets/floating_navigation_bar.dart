import 'dart:math' as math;
import 'dart:ui';

import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:material_ui/material_ui.dart';

const double _kDockHeight = 66.0;
const double _kMinSlotWidth = 76.0;
const double _kMaxSlotWidth = 96.0;

/// Assetly-style frosted-glass floating pill dock with sliding pill indicator
/// and [ElasticPress] spring feedback.
class FloatingNavigationBar extends StatelessWidget {
  const FloatingNavigationBar({
    super.key,
    this.animationDuration = const Duration(milliseconds: 380),
    this.selectedIndex = 0,
    required this.destinations,
    this.onDestinationSelected,
    this.backgroundColor,
    this.elevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.indicatorColor,
    this.indicatorShape,
    this.labelBehavior,
    this.overlayColor,
    this.labelTextStyle,
    this.labelPadding,
    this.bottomPadding = 12.0,
  }) : assert(destinations.length >= 2),
       assert(0 <= selectedIndex && selectedIndex < destinations.length);

  final Duration animationDuration;
  final int selectedIndex;
  final List<FloatingNavigationDestination> destinations;
  final ValueChanged<int>? onDestinationSelected;
  final Color? backgroundColor;
  final double? elevation;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final Color? indicatorColor;
  final ShapeBorder? indicatorShape;
  final NavigationDestinationLabelBehavior? labelBehavior;
  final WidgetStateProperty<Color?>? overlayColor;
  final WidgetStateProperty<TextStyle?>? labelTextStyle;
  final EdgeInsetsGeometry? labelPadding;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final availableWidth = math.max(
      200.0,
      screenWidth - viewPadding.left - viewPadding.right - 36.0,
    );
    final idealWidth = destinations.length * _kMaxSlotWidth;
    final minWidth = destinations.length * _kMinSlotWidth;
    final dockWidth = math.min(availableWidth, math.max(minWidth, idealWidth));

    final effectiveBg = (backgroundColor ?? surface.card).withValues(
      alpha: surface.isDark ? .80 : .86,
    );
    final effectiveIndicator =
        indicatorColor ??
        surface.primary.withValues(alpha: surface.isDark ? .20 : .12);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        math.max(18.0, viewPadding.left),
        0,
        math.max(18.0, viewPadding.right),
        bottomPadding + viewPadding.bottom,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppCorner.full),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: surface.isDark ? .45 : .10),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppCorner.full),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              width: dockWidth,
              height: _kDockHeight,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: effectiveBg,
                borderRadius: BorderRadius.circular(AppCorner.full),
                border: Border.all(
                  color: surface.border.withValues(alpha: .85),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final slot = constraints.maxWidth / destinations.length;
                  const horizontalInset = 0.0;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: reduceMotion
                            ? Duration.zero
                            : animationDuration,
                        curve: Curves.easeOutCubic,
                        left: selectedIndex * slot + horizontalInset,
                        width: math.max(0.0, slot - horizontalInset * 2),
                        top: 6,
                        bottom: 6,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: effectiveIndicator,
                            shape: indicatorShape ?? AppShape.pill,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < destinations.length; i++)
                            Expanded(
                              child: _DockItemButton(
                                destination: destinations[i],
                                selected: i == selectedIndex,
                                reduceMotion: reduceMotion,
                                onTap: () => onDestinationSelected?.call(i),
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
        ),
      ),
    );
  }
}

class _DockItemButton extends StatelessWidget {
  const _DockItemButton({
    required this.destination,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  final FloatingNavigationDestination destination;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    final color = selected ? surface.primary : surface.mutedForeground;
    final activeIcon = selected
        ? (destination.selectedIcon ?? destination.icon)
        : destination.icon;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.tooltip ?? destination.label,
      child: ElasticPress(
        maxGrowth: 7,
        enabled: destination.enabled,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: destination.enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: selected ? 1.08 : 1.0,
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  child: IconTheme.merge(
                    data: IconThemeData(size: 21, color: color),
                    child: activeIcon,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.05,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ),
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Destination entry for [FloatingNavigationBar].
class FloatingNavigationDestination extends StatelessWidget {
  const FloatingNavigationDestination({
    super.key,
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.tooltip,
    this.enabled = true,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
