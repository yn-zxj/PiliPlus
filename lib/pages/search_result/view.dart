import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/models/common/search/search_type.dart';
import 'package:PiliPlus/pages/search/controller.dart';
import 'package:PiliPlus/pages/search_panel/all/view.dart';
import 'package:PiliPlus/pages/search_panel/article/view.dart';
import 'package:PiliPlus/pages/search_panel/live/view.dart';
import 'package:PiliPlus/pages/search_panel/pgc/view.dart';
import 'package:PiliPlus/pages/search_panel/user/view.dart';
import 'package:PiliPlus/pages/search_panel/video/view.dart';
import 'package:PiliPlus/pages/search_result/controller.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class SearchResultPage extends StatefulWidget {
  const SearchResultPage({super.key});

  @override
  State<SearchResultPage> createState() => _SearchResultPageState();
}

class _SearchResultPageState extends State<SearchResultPage>
    with SingleTickerProviderStateMixin {
  late SearchResultController _searchResultController;
  late TabController _tabController;
  final String _tag = DateTime.now().millisecondsSinceEpoch.toString();
  final bool _isFromSearch = Get.arguments?['fromSearch'] ?? false;
  SSearchController? sSearchController;

  @override
  void initState() {
    super.initState();
    _searchResultController = Get.put(
      SearchResultController(),
      tag: _tag,
    );

    _tabController = TabController(
      vsync: this,
      initialIndex: Get.arguments?['initIndex'] ?? 0,
      length: SearchType.actives.length,
    );

    if (_isFromSearch) {
      try {
        sSearchController = Get.find<SSearchController>(
          tag: Get.parameters['tag'],
        );
        _tabController.addListener(listener);
      } catch (_) {}
    }
  }

  void listener() {
    sSearchController?.initIndex = _tabController.index;
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(listener)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = context.surfaceColors;
    return SimpleScaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () {
              if (_isFromSearch) {
                Get.back(result: true);
              } else {
                Get.offNamed(
                  '/search',
                  parameters: {'text': _searchResultController.keyword},
                );
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: ShapeDecoration(
                color: surface.isDark ? surface.muted : surface.card,
                shape: AppShape.all(AppCorner.full, border: surface.border),
              ),
              child: Row(
                spacing: 8,
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 17,
                    color: surface.mutedForeground,
                  ),
                  Expanded(
                    child: Text(
                      _searchResultController.keyword,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: ViewSafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: SizedBox(
                height: 36,
                width: double.infinity,
                child: TabBar(
                  overlayColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  splashFactory: NoSplash.splashFactory,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 3),
                  controller: _tabController,
                  tabs: SearchType.actives
                      .map(
                        (item) => Obx(
                          () {
                            int count =
                                _searchResultController.count[item.index];
                            return Tab(
                              height: 34,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  '${item.label}${count != -1 ? ' ${count > 99 ? '99+' : count}' : ''}',
                                  style: const TextStyle(
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                      .toList(),
                  isScrollable: true,
                  indicatorWeight: 0,
                  indicator: ShapeDecoration(
                    color: theme.colorScheme.primary.withValues(
                      alpha: surface.isDark ? .20 : .12,
                    ),
                    shape: AppShape.pill,
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: theme.colorScheme.primary,
                  labelStyle:
                      TabBarTheme.of(
                        context,
                      ).labelStyle?.copyWith(fontSize: 13.5) ??
                      const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                  dividerColor: Colors.transparent,
                  dividerHeight: 0,
                  unselectedLabelColor: surface.mutedForeground,
                  tabAlignment: TabAlignment.start,
                  onTap: (index) {
                    if (!_tabController.indexIsChanging) {
                      if (_searchResultController.toTopIndex.value == index) {
                        _searchResultController.toTopIndex.refresh();
                      } else {
                        _searchResultController.toTopIndex.value = index;
                      }
                    }
                  },
                ),
              ),
            ),
            Expanded(
              child: tabBarView(
                controller: _tabController,
                children: SearchType.actives
                    .map(
                      (item) => switch (item) {
                        .all => SearchAllPanel(
                          tag: _tag,
                          searchType: item,
                          keyword: _searchResultController.keyword,
                        ),
                        .video => SearchVideoPanel(
                          tag: _tag,
                          searchType: item,
                          keyword: _searchResultController.keyword,
                        ),
                        .media_bangumi || .media_ft => SearchPgcPanel(
                          tag: _tag,
                          searchType: item,
                          keyword: _searchResultController.keyword,
                        ),
                        .live_room => SearchLivePanel(
                          tag: _tag,
                          searchType: item,
                          keyword: _searchResultController.keyword,
                        ),
                        .bili_user => SearchUserPanel(
                          tag: _tag,
                          searchType: item,
                          keyword: _searchResultController.keyword,
                        ),
                        .article => SearchArticlePanel(
                          tag: _tag,
                          searchType: item,
                          keyword: _searchResultController.keyword,
                        ),
                      },
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
