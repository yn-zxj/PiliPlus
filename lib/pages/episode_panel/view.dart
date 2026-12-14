import 'dart:async' show StreamSubscription;

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/button/icon_button.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/keep_alive_wrapper.dart';
import 'package:PiliPlus/common/widgets/scroll_behavior.dart'
    show NoOverscrollIndicator;
import 'package:PiliPlus/common/widgets/scroll_physics.dart'
    show tabBarScrollPhysics;
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/http/fav.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/episode_panel_type.dart';
import 'package:PiliPlus/models/common/pgc_episode_type.dart';
import 'package:PiliPlus/models_new/pgc/pgc_info_model/episode.dart' as pgc;
import 'package:PiliPlus/models_new/pgc/pgc_info_model/result.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/models_new/video/video_detail/episode.dart' as ugc;
import 'package:PiliPlus/models_new/video/video_detail/page.dart';
import 'package:PiliPlus/models_new/video/video_detail/section.dart';
import 'package:PiliPlus/pages/common/common_intro_controller.dart';
import 'package:PiliPlus/pages/common/slide/common_slide_page.dart';
import 'package:PiliPlus/pages/video/introduction/pgc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/scroll_offset_helper.dart';
import 'package:collection/collection.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EpisodePanel extends CommonSlidePage {
  const EpisodePanel({
    super.key,
    super.enableSlide,
    this.onReverse,
    required this.type,
    this.episodeType,
    required this.isSidePanel,
    required this.introController,
  });

  final EpisodeType type;
  final PgcEpisodeType? episodeType;
  final bool isSidePanel;
  final VoidCallback? onReverse;
  final CommonIntroController introController;

  @override
  State<EpisodePanel> createState() => _EpisodePanelState();
}

class _EpisodePanelState extends State<EpisodePanel>
    with TickerProviderStateMixin, CommonSlideMixin {
  ColorScheme get colorScheme => theme.colorScheme;
  late final _type = widget.type;
  late final _isSidePanel = widget.isSidePanel;
  late final _introController = widget.introController;

  // ugc
  late final bool _isUgc;
  TabController? _tabController;
  late final _hasSections = _tabController != null;
  late List<SectionItem> _sections;
  late VideoDetailData _videoDetail;
  PgcEpisodeType get _episodeType =>
      widget.episodeType ?? _pgcController.episodeType;
  List<ugc.BaseEpisodeItem> get _pgcEpisodes =>
      _isSidePanel || _episodeType == .episode
      ? _pgcItem.episodes!
      : _pgcItem.sections![_pgcController.sectionIndex].episodes!;
  late final _ugcController = _introController as UgcIntroController;

  // pgc
  late PgcInfoModel _pgcItem;
  late final _pgcController = _introController as PgcIntroController;

  // fav
  late final int _seasonId;
  RxnBool? _favState;

  // reverse
  late final _rxTabIndex = Rx(_tabIndex());
  late bool _reverse;
  late final List<bool> _reverseList;

  // expand state for multi-part collection episodes (keyed by tab + bvid/aid)
  final Map<String, bool> _expandedEpisodes = {};

  String _episodeExpandKey(
    int tabIndex,
    ugc.BaseEpisodeItem episode,
    int index,
  ) {
    if (episode is ugc.EpisodeItem) {
      return '$tabIndex:${episode.bvid ?? episode.aid ?? index}';
    }
    return '$tabIndex:$index';
  }

  bool _isEpisodeExpanded(
    int tabIndex,
    ugc.BaseEpisodeItem episode,
    int index,
  ) {
    if (episode is! ugc.EpisodeItem ||
        episode.pages == null ||
        episode.pages!.length <= 1) {
      return false;
    }
    final key = _episodeExpandKey(tabIndex, episode, index);
    final manual = _expandedEpisodes[key];
    if (manual != null) return manual;
    return tabIndex == _tabIndex() && index == _itemIndex();
  }

  void _toggleEpisodeExpanded(
    int tabIndex,
    ugc.EpisodeItem episode,
    int index,
  ) {
    final key = _episodeExpandKey(tabIndex, episode, index);
    final current = _isEpisodeExpanded(tabIndex, episode, index);
    setState(() {
      _expandedEpisodes[key] = !current;
    });
  }

  bool _isReversed(int tabIndex) {
    if (_hasSections) {
      return _reverseList[tabIndex];
    }
    return _reverse;
  }

  void _setReverse(int tabIndex, bool value) {
    if (_hasSections) {
      _reverseList[tabIndex] = value;
    }
    _reverse = value;
  }

  void _tabListener() {
    _rxTabIndex.value = _tabController!.index;
  }

  late int _lastTabIndex;
  late int _lastItemIndex;
  late final int Function() _tabIndex;
  late final int Function() _itemIndex;
  late List<ugc.BaseEpisodeItem> _episodes;

  final _scrollController = ScrollController();
  late final List<int?> _posList;

  int _posIndex(int tabIndex) {
    return _posList[tabIndex]!;
  }

  void setPosIndex(int tabIndex) {
    _posList[tabIndex] ??= _scrollController.positions.length;
  }

  void _addUgcListener() {
    _ugcController.indexNotifier.addListener(_refresh);
  }

  void _removeUgcListener() {
    _ugcController.indexNotifier.removeListener(_refresh);
  }

  void _refresh([_]) {
    if (!mounted) return;

    final tabIndex = _tabIndex();
    final tabIndexChanged = _lastTabIndex != tabIndex;
    _lastTabIndex = tabIndex;

    final itemIndex = _itemIndex();
    final itemIndexChanged = _lastItemIndex != itemIndex;
    _lastItemIndex = itemIndex;

    _syncEpisodes(tabIndex);

    setState(() {});

    if (tabIndexChanged || itemIndexChanged) {
      _jumpToCurrent();
    }
  }

  void _syncEpisodes(int tabIndex) {
    switch (_type) {
      case .part:
        _videoDetail = _ugcController.videoDetail.rawValue;
        _episodes = _videoDetail.pages!;
      case .season:
        _videoDetail = _ugcController.videoDetail.rawValue;
        _sections = _videoDetail.ugcSeason!.sections!;
        _episodes = _sections[tabIndex].episodes!;
      case .pgc:
        _pgcItem = _pgcController.pgcItem;
        _episodes = _pgcEpisodes;
    }
  }

  StreamSubscription? _pgcListener;

  void _addPgcListener() {
    _pgcListener = _pgcController.cid.listen(_onCidChanged);
  }

  void _removePgcListener() {
    _pgcListener?.cancel();
    _pgcListener = null;
  }

  void _onCidChanged([_]) {
    WidgetsBinding.instance.addPostFrameCallback(_refresh);
  }

  late EdgeInsets padding;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    padding = MediaQuery.viewPaddingOf(context);
  }

  @override
  void initState() {
    super.initState();
    switch (_type) {
      case .part:
        _isUgc = true;
        _reverse = false;
        _tabIndex = () => 0;
        _itemIndex = () => _ugcController.partIndex;
        _videoDetail = _ugcController.videoDetail.rawValue;
        _episodes = _videoDetail.pages!;
        _addUgcListener();

      case .season:
        _isUgc = true;
        _tabIndex = () => _ugcController.sectionIndex;
        _itemIndex = () => _ugcController.seasonIndex;
        _videoDetail = _ugcController.videoDetail.rawValue;
        _sections = _videoDetail.ugcSeason!.sections!;
        if (_sections.length > 1) {
          _tabController = TabController(
            vsync: this,
            length: _sections.length,
            initialIndex: _ugcController.sectionIndex,
          )..addListener(_tabListener);
          _episodes = _sections[_tabIndex()].episodes!;
          _reverseList = List.filled(_sections.length, false);
          _posList = List.filled(_sections.length, null);
        } else {
          _reverse = false;
          _episodes = _sections.first.episodes!;
        }
        _addUgcListener();

        if (Accounts.main.isLogin) {
          _seasonId = _videoDetail.seasonId!;
          final favState = _ugcController.seasonFavState[_seasonId];
          if (favState != null) {
            _favState = RxnBool(favState);
          } else {
            _favState = RxnBool(null);
            VideoHttp.videoRelation(bvid: _ugcController.bvid).then(
              (result) {
                if (!mounted) return;
                if (result case Success(:final response)) {
                  final seasonFav = response.seasonFav ?? false;
                  _favState!.value = seasonFav;
                  _ugcController.seasonFavState[_seasonId] = seasonFav;
                }
              },
            );
          }
        }

      case .pgc:
        _isUgc = false;
        _reverse = false;
        _tabIndex = () => _pgcController.seasonIndex;
        _itemIndex = _isSidePanel
            ? () => _pgcController.episodeIndex
            : () => _episodeType == .episode
                  ? _pgcController.episodeIndex
                  : _pgcController.pvIndex;
        _pgcItem = _pgcController.pgcItem;
        _episodes = _pgcEpisodes;
        _addPgcListener();
    }

    _lastTabIndex = _tabIndex();
    _lastItemIndex = _itemIndex();
    if (_lastItemIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _jumpToIndex(index: _lastItemIndex),
      );
    }
  }

  void _jumpToTop() => _jumpToIndex(top: true);

  void _jumpToBottom() => _jumpToIndex(top: false);

  Future<void> _jumpToCurrent() async {
    final itemIndex = _itemIndex();
    if (itemIndex == -1) return; // pgc

    if (_hasSections) {
      final tabIndex = _tabIndex();
      if (_tabController!.index != tabIndex) {
        _tabController!.animateTo(tabIndex);
        await Future.pause(const Duration(milliseconds: 225));
        if (!mounted) return;
      }
    }

    _jumpToIndex(index: itemIndex);
  }

  void _jumpToIndex({int? index, bool? top}) {
    if (!_scrollController.hasClients) {
      if (kDebugMode) assert(false);
      return;
    }

    int itemIndex;
    final int tabIndex;
    final List<ugc.BaseEpisodeItem> episodes;
    if (_hasSections) {
      tabIndex = _tabController!.index;
      episodes = _sections[tabIndex].episodes!;
    } else {
      tabIndex = 0;
      episodes = _episodes;
    }
    final isReversed = _isReversed(tabIndex);
    itemIndex = index ?? (top! ^ isReversed ? 0 : episodes.length - 1);

    final (double height, double offset, double remain) = calcItemOffset(
      index: itemIndex,
      episodes: episodes,
      isReversed: isReversed,
      bottomPadding: padding.bottom + 100,
      isExpanded: (ep, i) => _isEpisodeExpanded(tabIndex, ep, i),
    );

    final position = _hasSections
        ? _scrollController.positions.elementAt(_posIndex(tabIndex))
        : _scrollController.position;
    final adjustOffset = adjustScrollOffset(
      extent: height,
      offset: offset,
      remain: remain,
      viewportDimension: position.viewportDimension,
      isReversed: isReversed,
    );
    position.jumpTo(adjustOffset);
  }

  @override
  void dispose() {
    _tabController
      ?..removeListener(_tabListener)
      ..dispose();
    _tabController = null;
    _removeListener();
    _scrollController.dispose();
    super.dispose();
  }

  void _removeListener() {
    if (_isUgc) {
      _removeUgcListener();
    } else {
      _removePgcListener();
    }
  }

  bool _popIfNeeded() {
    if (_isSidePanel) return false;
    _pop();
    return true;
  }

  void _pop() {
    _removeListener();
    Get.back();
  }

  @override
  Widget buildPage() {
    final child = Column(
      children: [
        _buildToolbar(),
        if (_hasSections)
          TabBar(
            dividerHeight: 1,
            isScrollable: true,
            controller: _tabController,
            padding: const .only(right: 60),
            tabs: _sections.map((e) => Tab(text: e.title)).toList(),
            dividerColor: colorScheme.outline.withValues(alpha: 0.1),
          ),
        Expanded(child: enableSlide ? slideList() : buildList()),
      ],
    );
    if (!_isSidePanel) {
      return ColoredBox(color: context.surfaceColors.card, child: child);
    }
    return child;
  }

  @override
  Widget buildList() {
    if (_hasSections) {
      return TabBarView(
        controller: _tabController,
        physics: tabBarScrollPhysics,
        horizontalDragGestureRecognizer: horizontalDragGestureRecognizer,
        children: _sections
            .mapIndexed((i, e) => _buildBody(e.episodes!, tabIndex: i))
            .toList(),
      );
    }
    return _buildBody(_episodes, tabIndex: _tabIndex());
  }

  Widget _buildBody(List<ugc.BaseEpisodeItem> episodes, {int tabIndex = 0}) {
    final isCurrTab = tabIndex == _tabIndex();

    Widget child;
    child = SliverVariedExtentList.builder(
      itemCount: episodes.length,
      itemBuilder: (context, index) {
        final episode = episodes[index];
        final isCurrItem = isCurrTab && index == _itemIndex();
        Widget episodeItem = _buildEpisodeItem(
          episode: episode,
          tabIndex: tabIndex,
          index: index,
          length: episodes.length,
          isCurrItem: isCurrItem,
        );
        if (episode is ugc.EpisodeItem &&
            episode.pages != null &&
            episode.pages!.length > 1) {
          final isExpanded = _isEpisodeExpanded(tabIndex, episode, index);
          final boxHeight =
              calcSubPartsBoxHeight(
                episode.pages!.length,
                expanded: isExpanded,
              ) -
              kSubPartsBottomMargin;
          return Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              episodeItem, // 112
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  kSubPartsBottomMargin,
                ),
                child: SizedBox(
                  height: boxHeight,
                  child: _CollapsibleSubParts(
                    isCurrEpisode: isCurrItem,
                    isExpanded: isExpanded,
                    onToggleExpand: () =>
                        _toggleEpisodeExpanded(tabIndex, episode, index),
                    onBack: _isSidePanel ? null : _pop,
                    parts: episode.pages!,
                    cover: episode.arc?.pic,
                    bvid: episode.bvid ?? IdUtils.av2bv(episode.aid!),
                    ugcIntroController: _ugcController,
                  ),
                ),
              ),
            ],
          );
        }
        return episodeItem;
      },
      itemExtentBuilder: (index, _) => calcItemHeight(
        episodes[index],
        isExpanded: _isEpisodeExpanded(tabIndex, episodes[index], index),
      ),
    );

    child = CustomScrollView(
      controller: _scrollController,
      reverse: _isReversed(tabIndex),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(
            top: 7,
            bottom: MediaQuery.viewPaddingOf(context).bottom + 100,
          ),
          sliver: child,
        ),
      ],
    );

    if (_hasSections) {
      return KeepAliveWrapper(
        onBuild: () => setPosIndex(tabIndex),
        child: child,
      );
    } else {
      return child;
    }
  }

  late final _isVip = Accounts.isVideoVip;
  void _onChangeEpisode(
    int tabIndex,
    int index,
    ugc.BaseEpisodeItem episode,
    String title,
  ) {
    if (!_popIfNeeded()) {
      _lastTabIndex = tabIndex;
      _lastItemIndex = index;
    }

    if (episode.badge == "会员" && !_isVip) {
      SmartDialog.showToast('需要大会员');
      // return;
    }

    if (_isUgc) {
      _ugcController.onChangeEpisode(episode);
    } else {
      _pgcController.onChangeEpisode(
        episode,
        episodeType: _isSidePanel ? .episode : _episodeType,
      );
    }
  }

  Widget _buildEpisodeItem({
    required ugc.BaseEpisodeItem episode,
    required int tabIndex,
    required int index,
    required int length,
    required bool isCurrItem,
  }) {
    late String title;
    String? cover;
    String? bvid;
    num? duration;
    int? pubdate;
    int? view;
    int? danmaku;
    bool? isCharging;
    bool? cacheWidth;

    switch (episode) {
      case Part part:
        cover = part.firstFrame ?? _videoDetail.pic;
        title = part.part!;
        duration = part.duration;
        pubdate = part.ctime;
        cacheWidth = part.dimension?.cacheWidth;
        break;
      case ugc.EpisodeItem item:
        title = item.title!;
        bvid = item.bvid;
        if (item.arc case final arc?) {
          cover = arc.pic;
          duration = arc.duration;
          pubdate = arc.pubdate;
          if (arc.stat case final stat?) {
            view = stat.view;
            danmaku = stat.danmaku;
          }
          cacheWidth = arc.dimension?.cacheWidth;
        }
        if (item.attribute == 8) {
          isCharging = true;
        }
        break;
      case pgc.EpisodeItem item:
        bvid = item.bvid;
        title = item.showTitle ?? item.title!;
        cover = item.cover;
        if (item.from == 'pugv') {
          duration = item.duration;
          view = item.play;
        } else {
          duration = item.duration == null ? null : item.duration! ~/ 1000;
        }
        pubdate = item.pubTime;
        cacheWidth = item.dimension?.cacheWidth;
        break;
    }
    late final Color primary = colorScheme.primary;

    void onLongPress() {
      if (cover?.isNotEmpty == true) {
        imageSaveDialog(title: title, cover: cover, bvid: bvid);
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 2),
      child: SizedBox(
        height: 110,
        child: Material(
          type: .transparency,
          child: InkWell(
            borderRadius: const BorderRadius.all(Radius.circular(AppCorner.md)),
            onTap: () {
              if (isCurrItem) return;
              EasyDebounce.debounce(
                'onChangeEpisode',
                const Duration(milliseconds: 200),
                () => _onChangeEpisode(tabIndex, index, episode, title),
              );
            },
            onLongPress: onLongPress,
            onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 10,
              ),
              child: Row(
                spacing: 10,
                children: [
                  if (cover?.isNotEmpty == true)
                    Stack(
                      clipBehavior: .none,
                      children: [
                        NetworkImgLayer(
                          src: cover,
                          width: 160,
                          height: 90,
                          cacheWidth: cacheWidth,
                        ),
                        if (duration != null && duration > 0)
                          PBadge(
                            text: DurationUtils.formatDuration(duration),
                            right: 6.0,
                            bottom: 6.0,
                            type: .gray,
                          ),
                        if (_type == .part)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: const .symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius: const .only(
                                  bottomLeft: .circular(4),
                                  topRight: Style.imgRadius,
                                ),
                              ),
                              child: Text(
                                (index + 1).toString(),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          )
                        else if (isCharging == true)
                          const PBadge(
                            text: '充电专属',
                            top: 6,
                            right: 6,
                            type: .error,
                          )
                        else if (episode.badge != null)
                          PBadge(
                            text: episode.badge,
                            top: 6,
                            right: 6,
                            type: episode.badgeType,
                          ),
                      ],
                    )
                  else if (isCurrItem)
                    Image.asset(
                      Assets.livingStatic,
                      color: primary,
                      height: 12,
                      cacheHeight: 12.cacheSize(context),
                    ),
                  Expanded(
                    child: Column(
                      mainAxisSize: .min,
                      crossAxisAlignment: .start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            textAlign: .start,
                            style: TextStyle(
                              height: 1.42,
                              letterSpacing: 0.3,
                              fontWeight: isCurrItem ? .bold : null,
                              color: isCurrItem ? primary : null,
                            ),
                            maxLines: 2,
                            overflow: .ellipsis,
                          ),
                        ),
                        if (pubdate != null)
                          Text(
                            DateFormatUtils.format(pubdate),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1,
                              color: colorScheme.outline,
                              overflow: .clip,
                            ),
                          ),
                        if (view != null) ...[
                          const SizedBox(height: 2),
                          Row(
                            spacing: 8,
                            children: [
                              StatWidget(
                                value: view,
                                type: .play,
                              ),
                              if (danmaku != null)
                                StatWidget(
                                  value: danmaku,
                                  type: .danmaku,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onFavSeason(bool isFav) async {
    final res = await FavHttp.seasonFav(
      isFav: isFav,
      seasonId: _seasonId,
    );
    if (res.isSuccess) {
      _favState!.toggle();
      _ugcController.seasonFavState[_seasonId] = !isFav;
      SmartDialog.showToast('${isFav ? '取消' : ''}订阅成功');
    } else {
      res.toast();
    }
  }

  Widget _toolbarIconBtn({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
    bool active = false,
    double size = 30,
    double iconSize = 16,
  }) {
    final surface = context.surfaceColors;
    return iconButton(
      size: size,
      iconSize: iconSize,
      tooltip: tooltip,
      bgColor: active
          ? colorScheme.primary.withValues(alpha: surface.isDark ? .20 : .12)
          : null,
      iconColor: active ? colorScheme.primary : surface.mutedForeground,
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }

  Widget _buildFavBtn(bool? isFav) {
    if (isFav == null) return const SizedBox.shrink();
    final surface = context.surfaceColors;
    final accent = colorScheme.primary;
    final fg = isFav ? accent : colorScheme.onSurface;
    return Padding(
      padding: EdgeInsets.only(left: _isSidePanel ? 8 : 6),
      child: ElasticPress(
        maxGrowth: 4,
        child: Tooltip(
          message: isFav ? '取消订阅' : '订阅合集',
          child: Material(
            color: isFav
                ? accent.withValues(alpha: surface.isDark ? .20 : .12)
                : surface.muted,
            shape: AppShape.pill.copyWith(
              side: BorderSide(
                color: isFav ? accent.withValues(alpha: .35) : surface.border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _onFavSeason(isFav),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Icon(
                      isFav ? LucideIcons.bellCheck : LucideIcons.bellPlus,
                      size: 13.5,
                      color: fg,
                    ),
                    Text(
                      isFav ? '已订阅' : '订阅',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget get _buildDataReverseBtn => Obx(() {
    final tabIndex = _rxTabIndex.value;
    if (tabIndex != _tabIndex()) return const SizedBox.shrink();
    final isReversed = switch (_type) {
      .part => _videoDetail.isPageReversed,
      .season => _sections[tabIndex].isReversed,
      .pgc => throw UnimplementedError(),
    };
    return _toolbarIconBtn(
      tooltip: isReversed ? '正序播放' : '倒序播放',
      icon: isReversed
          ? LucideIcons.arrowDownWideNarrow
          : LucideIcons.arrowUpNarrowWide,
      active: isReversed,
      onPressed: () => {_popIfNeeded(), widget.onReverse!()},
    );
  });

  Widget get _buildUiReverseBtn => Obx(
    () {
      final tabIndex = _rxTabIndex.value;
      final reversed = _isReversed(tabIndex);
      return _toolbarIconBtn(
        tooltip: reversed ? '切换列表正序' : '切换列表倒序',
        icon: reversed ? LucideIcons.arrowDown10 : LucideIcons.arrowUp01,
        active: reversed,
        onPressed: () => setState(() => _setReverse(tabIndex, !reversed)),
      );
    },
  );

  Widget _buildToolbar() {
    final surface = context.surfaceColors;
    return Container(
      height: _isSidePanel ? 44 : 52,
      padding: _isSidePanel
          ? const EdgeInsets.fromLTRB(4, 2, 10, 6)
          : const EdgeInsets.fromLTRB(12, 0, 6, 0),
      decoration: BoxDecoration(
        color: _isSidePanel ? Colors.transparent : surface.card,
        border: Border(
          bottom: BorderSide(
            color: _isSidePanel
                ? surface.border.withValues(alpha: .7)
                : surface.border,
          ),
        ),
      ),
      child: Row(
        children: [
          if (!_isSidePanel)
            Text(
              _type.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (_favState != null) Obx(() => _buildFavBtn(_favState!.value)),
          const SizedBox(width: 4),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _toolbarIconBtn(
                      tooltip: '跳至顶部',
                      icon: LucideIcons.arrowUpToLine,
                      onPressed: _jumpToTop,
                    ),
                    _toolbarIconBtn(
                      tooltip: '跳至底部',
                      icon: LucideIcons.arrowDownToLine,
                      onPressed: _jumpToBottom,
                    ),
                    _toolbarIconBtn(
                      tooltip: '定位当前',
                      icon: LucideIcons.locateFixed,
                      onPressed: _jumpToCurrent,
                    ),
                    if (_isUgc) _buildDataReverseBtn,
                    _buildUiReverseBtn,
                  ],
                ),
              ),
            ),
          ),
          if (!_isSidePanel) ...[
            const SizedBox(width: 2),
            _toolbarIconBtn(
              tooltip: '关闭',
              icon: LucideIcons.x,
              size: 32,
              iconSize: 17,
              onPressed: Get.back,
            ),
          ],
        ],
      ),
    );
  }
}

class _CollapsibleSubParts extends StatefulWidget {
  const _CollapsibleSubParts({
    required this.isCurrEpisode,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.ugcIntroController,
    required this.parts,
    this.bvid,
    this.cover,
    this.onBack,
  });

  final bool isCurrEpisode;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final UgcIntroController ugcIntroController;
  final List<Part> parts;
  final String? bvid;
  final String? cover;
  final VoidCallback? onBack;

  @override
  State<_CollapsibleSubParts> createState() => _CollapsibleSubPartsState();
}

class _CollapsibleSubPartsState extends State<_CollapsibleSubParts> {
  late final ScrollController _scrollController;
  late List<Part> _parts;
  String? _bvid;

  UgcIntroController get _ugcController => widget.ugcIntroController;
  int get _partIndex => _ugcController.partIndex;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(keepScrollOffset: false);
    _reset();
    if (widget.isExpanded && widget.isCurrEpisode && _partIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToCurrent());
    }
  }

  @override
  void didUpdateWidget(_CollapsibleSubParts oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.parts != oldWidget.parts ||
        widget.isCurrEpisode != oldWidget.isCurrEpisode) {
      _reset();
    }
    if (widget.isExpanded && !oldWidget.isExpanded && widget.isCurrEpisode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToCurrent());
    }
  }

  @override
  void dispose() {
    _ugcController.indexNotifier.removeListener(_listener);
    _scrollController.dispose();
    super.dispose();
  }

  void _reset() {
    _parts = widget.parts;
    if (widget.isCurrEpisode) {
      _initIfNeeded();
      _ugcController.indexNotifier.addListener(_listener);
    } else {
      _ugcController.indexNotifier.removeListener(_listener);
    }
  }

  (bool bvidChanged, bool dispose) _initIfNeeded() {
    final videoDetail = _ugcController.videoDetail.rawValue;
    if (!videoDetail.hasParts) return const (true, true);
    final currBvid = _ugcController.videoDetailCtr.bvid;
    final bvidChanged = _bvid != currBvid;
    _bvid = currBvid;
    _parts = videoDetail.pages!;
    return (bvidChanged, false);
  }

  void _listener() {
    final (bool bvidChanged, bool dispose) = _initIfNeeded();
    if (dispose || !mounted) return;
    setState(() {});
    if (widget.isExpanded) {
      _jumpToCurrent(anim: !bvidChanged);
    }
  }

  void _jumpToCurrent({bool anim = false}) {
    if (!mounted || !_scrollController.hasClients) return;
    final idx = _partIndex;
    if (idx < 0 || idx >= _parts.length) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0) return;
    final target = (idx * kSubPartRowHeight - position.viewportDimension * 0.35)
        .clamp(0.0, position.maxScrollExtent);
    if (anim) {
      position.animateTo(
        target,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      position.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final surface = context.surfaceColors;
    final primary = colorScheme.primary;
    final currIdx = widget.isCurrEpisode ? _partIndex : -1;
    final hasValidCurr = currIdx >= 0 && currIdx < _parts.length;

    return Material(
      color: surface.isDark
          ? surface.muted.withValues(alpha: .72)
          : surface.card,
      shape: AppShape.all(
        AppCorner.md,
        border: widget.isCurrEpisode
            ? primary.withValues(alpha: surface.isDark ? .35 : .24)
            : surface.border,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: kSubPartsHeaderHeight,
            child: InkWell(
              onTap: widget.onToggleExpand,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  spacing: 6,
                  children: [
                    Icon(
                      LucideIcons.listVideo,
                      size: 14,
                      color: widget.isCurrEpisode
                          ? primary
                          : surface.mutedForeground,
                    ),
                    Expanded(
                      child: Text(
                        hasValidCurr
                            ? '正在播放 P${currIdx + 1} · ${_parts[currIdx].part ?? ''}'
                            : '视频分P',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: widget.isCurrEpisode
                              ? primary
                              : colorScheme.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Text(
                      '共${_parts.length}集',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: surface.mutedForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Icon(
                      widget.isExpanded
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      size: 15,
                      color: surface.mutedForeground,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.isExpanded) ...[
            Divider(height: 1, thickness: 1, color: surface.border),
            Expanded(
              child: ScrollConfiguration(
                behavior: const NoOverscrollIndicator(),
                child: Scrollbar(
                  controller: _scrollController,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    itemExtent: kSubPartRowHeight,
                    itemCount: _parts.length,
                    itemBuilder: (context, index) => _buildPartRow(
                      context,
                      index,
                      isCurrPart: currIdx == index,
                      primary: primary,
                      colorScheme: colorScheme,
                      surface: surface,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPartRow(
    BuildContext context,
    int index, {
    required bool isCurrPart,
    required Color primary,
    required ColorScheme colorScheme,
    required PiliSurfaceColors surface,
  }) {
    final item = _parts[index];
    final duration = item.duration;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isCurrPart
            ? primary.withValues(alpha: surface.isDark ? .20 : .11)
            : Colors.transparent,
        shape: AppShape.all(
          AppCorner.sm,
          border: isCurrPart ? primary.withValues(alpha: .32) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            widget.onBack?.call();
            if (isCurrPart) return;
            _ugcController.onChangeEpisode(
              item
                ..bvid ??= widget.bvid
                ..cover ??= widget.cover,
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              spacing: 8,
              children: [
                if (isCurrPart)
                  Image.asset(
                    Assets.livingStatic,
                    color: primary,
                    height: 11,
                    cacheHeight: 11.cacheSize(context),
                    semanticLabel: '正在播放：',
                  ),
                Text(
                  'P${index + 1}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isCurrPart ? FontWeight.w700 : FontWeight.w600,
                    color: isCurrPart ? primary : surface.mutedForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Expanded(
                  child: Text(
                    item.part ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isCurrPart
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isCurrPart ? primary : colorScheme.onSurface,
                    ),
                  ),
                ),
                if (duration != null && duration > 0)
                  Text(
                    DurationUtils.formatDuration(duration),
                    style: TextStyle(
                      fontSize: 11,
                      color: isCurrPart
                          ? primary.withValues(alpha: .85)
                          : surface.mutedForeground,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
