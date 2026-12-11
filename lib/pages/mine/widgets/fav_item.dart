import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models_new/fav/fav_folder/list.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class FavFolderItem extends StatelessWidget {
  const FavFolderItem({
    super.key,
    required this.item,
    required this.onPop,
  });

  final FavFolderInfo item;
  final VoidCallback onPop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = context.surfaceColors;
    final heroTag = Utils.makeHeroTag(item.id);
    const coverInset = 6.0;
    final coverRadius = AppCorner.concentric(AppCorner.lg, coverInset);
    return ElasticPress(
      maxGrowth: 4,
      child: Material(
        color: surface.card,
        shape: AppShape.all(AppCorner.lg, border: surface.border),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Get.toNamed(
            '/favDetail',
            arguments: item,
            parameters: {
              'mediaId': item.id.toString(),
              'heroTag': heroTag,
            },
          )?.whenComplete(onPop),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  coverInset,
                  coverInset,
                  coverInset,
                  0,
                ),
                child: AspectRatio(
                  aspectRatio: Style.aspectRatio,
                  child: LayoutBuilder(
                    builder: (context, constraints) => Hero(
                      tag: heroTag,
                      child: NetworkImgLayer(
                        src: item.cover,
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        borderRadius: BorderRadius.circular(coverRadius),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '共${item.mediaCount}条视频 · ${BiliUtils.isPublicFavText(item.attr)}',
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: theme.textTheme.labelSmall!.copyWith(
                        fontSize: 11.5,
                        color: surface.mutedForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
