import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:material_ui/material_ui.dart';

class VideoCardVSkeleton extends StatelessWidget {
  const VideoCardVSkeleton({super.key, this.skeleton = true});

  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    final color = ColorScheme.of(context).onInverseSurface;
    final barDecoration = BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
    );
    final child = DecoratedBox(
      decoration: ShapeDecoration(
        color: surface.card,
        shape: AppShape.all(AppCorner.md, border: surface.border),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          AspectRatio(
            aspectRatio: Style.aspectRatio,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppCorner.md),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const .fromLTRB(9, 8, 9, 8),
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .spaceBetween,
                children: [
                  Container(width: 200, height: 13, decoration: barDecoration),
                  Container(
                    height: 13,
                    width: 130,
                    decoration: barDecoration,
                    margin: const .only(top: 5),
                  ),
                  const Spacer(),
                  Row(
                    spacing: 8,
                    children: [
                      Container(
                        height: 11,
                        width: 40,
                        decoration: barDecoration,
                      ),
                      Container(
                        height: 11,
                        width: 40,
                        decoration: barDecoration,
                      ),
                    ],
                  ),
                  Container(
                    height: 11,
                    width: 75,
                    decoration: barDecoration,
                    margin: const .only(top: 5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (skeleton) return Skeleton(child: child);
    return child;
  }
}
