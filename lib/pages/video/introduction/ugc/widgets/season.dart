import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/models_new/video/video_detail/episode.dart';
import 'package:PiliPlus/models_new/video/video_detail/ugc_season.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SeasonPanel extends StatefulWidget {
  const SeasonPanel({
    super.key,
    this.canTap = true,
    required this.showEpisodes,
    required this.ugcIntroController,
  });

  final bool canTap;
  final ShowEpisodes showEpisodes;
  final UgcIntroController ugcIntroController;

  @override
  State<SeasonPanel> createState() => _SeasonPanelState();
}

class _SeasonPanelState extends State<SeasonPanel> {
  late UgcSeason _ugcSeason;
  int get _sectionIndex => _ugcController.sectionIndex;
  int get _seasonIndex => _ugcController.seasonIndex;

  late ColorScheme colorScheme;
  late final _ugcController = widget.ugcIntroController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    colorScheme = ColorScheme.of(context);
  }

  @override
  void dispose() {
    _ugcController.indexNotifier.removeListener(_listener);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _initIfNeeded();
    _ugcController.indexNotifier.addListener(_listener);
  }

  bool _initIfNeeded() {
    final ugcSeason = _ugcController.videoDetail.rawValue.ugcSeason;
    if (ugcSeason == null) return true;
    _ugcSeason = ugcSeason;
    return false;
  }

  void _listener() {
    final dispose = _initIfNeeded();
    if (dispose || !mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    return Padding(
      padding: const .only(top: 10),
      child: ElasticPress(
        maxGrowth: 4,
        child: Material(
          color: surface.card,
          shape: AppShape.all(AppCorner.md, border: surface.border),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.canTap
                ? () => widget.showEpisodes(type: .season)
                : null,
            child: Padding(
              padding: const .symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '合集：${_ugcSeason.title}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Image.asset(
                    Assets.livingStatic,
                    color: colorScheme.primary,
                    height: 12,
                    cacheHeight: 12.cacheSize(context),
                    semanticLabel: "正在播放：",
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_seasonIndex + 1}/${_ugcSeason.sections![_sectionIndex].episodes!.length}',
                    style: TextStyle(
                      fontSize: 12,
                      color: surface.mutedForeground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 15,
                    color: surface.mutedForeground,
                    semanticLabel: '查看',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
