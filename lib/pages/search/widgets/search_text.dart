import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

class SearchText extends StatelessWidget {
  final String text;
  final ValueChanged<String>? onTap;
  final ValueChanged<String>? onLongPress;
  final double? fontSize;
  final Color? bgColor;
  final Color? textColor;
  final TextAlign? textAlign;
  final double? height;
  final EdgeInsets padding;
  final BorderRadius borderRadius;
  final int? maxLines;
  final TextOverflow? overflow;

  const SearchText({
    super.key,
    required this.text,
    this.onTap,
    this.onLongPress,
    this.fontSize,
    this.bgColor,
    this.textColor,
    this.textAlign,
    this.height,
    this.padding = const .symmetric(horizontal: 13, vertical: 6),
    this.borderRadius = const BorderRadius.all(Radius.circular(AppCorner.full)),
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    final colorScheme = ColorScheme.of(context);
    final hasLongPress = onLongPress != null;
    final radius = borderRadius.topLeft.x;
    return ElasticPress(
      maxGrowth: 4,
      child: Material(
        color: bgColor ?? surface.card,
        shape: AppShape.all(
          radius,
          border: bgColor == null ? surface.border : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTap?.call(text),
          onLongPress: hasLongPress ? () => onLongPress!(text) : null,
          onSecondaryTap: hasLongPress && !PlatformUtils.isMobile
              ? () => onLongPress!(text)
              : null,
          borderRadius: borderRadius,
          child: Padding(
            padding: padding,
            child: Text(
              text,
              maxLines: maxLines,
              overflow: overflow,
              textAlign: textAlign,
              style: TextStyle(
                fontSize: fontSize ?? 13.5,
                height: height,
                fontWeight: FontWeight.w500,
                color: textColor ?? colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
