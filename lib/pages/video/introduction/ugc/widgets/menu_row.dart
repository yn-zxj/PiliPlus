import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:material_ui/material_ui.dart';

class ActionRowLineItem extends StatelessWidget {
  const ActionRowLineItem({
    super.key,
    required this.selectStatus,
    this.onTap,
    this.text,
    this.iconData,
    this.icon,
  });
  final bool selectStatus;
  final VoidCallback? onTap;
  final String? text;
  final IconData? iconData;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final surface = context.surfaceColors;
    final fg = selectStatus
        ? colorScheme.primary
        : colorScheme.onSurface.withValues(alpha: .82);
    return Material(
      color: selectStatus
          ? colorScheme.primary.withValues(alpha: surface.isDark ? .20 : .12)
          : surface.muted,
      shape: AppShape.all(
        AppCorner.full,
        border: selectStatus
            ? colorScheme.primary.withValues(alpha: .35)
            : surface.border,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          feedBack();
          onTap?.call();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              if (iconData != null)
                Icon(iconData, size: 14, color: fg)
              else
                ?icon,
              Text(
                text!.trim(),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selectStatus ? FontWeight.w600 : FontWeight.w500,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ActionIconItem extends StatelessWidget {
  const ActionIconItem({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.iconData,
  });

  final String tooltip;
  final VoidCallback onTap;
  final IconData iconData;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final surface = context.surfaceColors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: surface.muted,
        shape: CircleBorder(side: BorderSide(color: surface.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            feedBack();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              iconData,
              size: 18,
              color: colorScheme.onSurface.withValues(alpha: .82),
            ),
          ),
        ),
      ),
    );
  }
}
