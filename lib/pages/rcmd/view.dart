import 'package:PiliPlus/common/skeleton/video_card_v.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_v.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/rcmd/controller.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class RcmdPage extends StatefulWidget {
  const RcmdPage({super.key});

  @override
  State<RcmdPage> createState() => _RcmdPageState();
}

class _RcmdPageState extends State<RcmdPage>
    with AutomaticKeepAliveClientMixin {
  final controller = Get.put(RcmdController());

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);
    final child = Padding(
      padding: const .symmetric(horizontal: Style.safeSpace),
      child: refreshIndicator(
        key: controller.refreshKey,
        onRefresh: controller.onRefresh,
        child: CustomScrollView(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const .only(top: 12, bottom: 108),
              sliver: Obx(
                () => _buildBody(colorScheme, controller.loadingState.value),
              ),
            ),
          ],
        ),
      ),
    );
    if (PlatformUtils.isDesktop && Pref.showRefreshFAB) {
      final surface = context.surfaceColors;
      return ScaffoldLayout(
        body: child,
        fab: Padding(
          padding: const .only(
            right: kFloatingActionButtonMargin,
            bottom: 80 + kFloatingActionButtonMargin,
          ),
          child: ElasticPress(
            maxGrowth: 4,
            child: FloatingActionButton(
              tooltip: '刷新',
              elevation: 0,
              highlightElevation: 0,
              shape: AppShape.all(AppCorner.lg, border: surface.border),
              onPressed: controller.toTopAndRefresh,
              backgroundColor: surface.card,
              foregroundColor: colorScheme.primary,
              child: const Icon(LucideIcons.refreshCw, size: 20),
            ),
          ),
        ),
      );
    }
    return child;
  }

  late final gridDelegate = SliverGridDelegateWithExtentAndRatio(
    mainAxisSpacing: Style.cardSpace,
    crossAxisSpacing: Style.cardSpace,
    maxCrossAxisExtent: Pref.recommendCardWidth,
    childAspectRatio: Style.aspectRatio,
    mainAxisExtent: MediaQuery.textScalerOf(context).scale(90),
  );

  Widget _buildCard(List<dynamic> response, int actualIndex) {
    if (actualIndex == response.length - 1) {
      controller.onLoadMore();
    }
    return VideoCardV(
      videoItem: response[actualIndex],
      onRemove: () {
        if (controller.lastRefreshAt != null &&
            actualIndex < controller.lastRefreshAt!) {
          controller.lastRefreshAt = controller.lastRefreshAt! - 1;
        }
        controller.loadingState
          ..value.data!.removeAt(actualIndex)
          ..refresh();
      },
    );
  }

  Widget _buildLastRefreshDivider(ColorScheme colorScheme) {
    final surface = context.surfaceColors;
    final lineColor = surface.border;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: ElasticPress(
          maxGrowth: 4,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => controller
              ..animateToTop()
              ..onRefresh(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            lineColor.withValues(alpha: 0),
                            lineColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: surface.card,
                        shape: AppShape.all(
                          AppCorner.full,
                          border: surface.border,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            Icon(
                              LucideIcons.refreshCw,
                              size: 13,
                              color: colorScheme.primary,
                            ),
                            Text(
                              '上次看到这里 · 点击刷新',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: surface.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            lineColor,
                            lineColor.withValues(alpha: 0),
                          ],
                        ),
                      ),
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

  Widget _buildBody(
    ColorScheme colorScheme,
    LoadingState<List<dynamic>?> loadingState,
  ) {
    return switch (loadingState) {
      Loading() => _buildSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? () {
                final lastRefreshAt = controller.lastRefreshAt;
                if (lastRefreshAt != null) {
                  final splitIndex = lastRefreshAt.clamp(0, response.length);
                  final bottomCount = response.length - splitIndex;
                  return SliverMainAxisGroup(
                    slivers: [
                      if (splitIndex > 0)
                        SliverGrid.builder(
                          gridDelegate: gridDelegate,
                          itemCount: splitIndex,
                          itemBuilder: (context, index) =>
                              _buildCard(response, index),
                        ),
                      _buildLastRefreshDivider(colorScheme),
                      if (bottomCount > 0)
                        SliverGrid.builder(
                          gridDelegate: gridDelegate,
                          itemCount: bottomCount,
                          itemBuilder: (context, index) =>
                              _buildCard(response, splitIndex + index),
                        ),
                    ],
                  );
                }
                return SliverGrid.builder(
                  gridDelegate: gridDelegate,
                  itemCount: response.length,
                  itemBuilder: (context, index) => _buildCard(response, index),
                );
              }()
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget get _buildSkeleton => SliverGrid(
    gridDelegate: gridDelegate,
    delegate: const SliverSingleChildDelegate(
      count: 10,
      child: VideoCardVSkeleton(),
    ),
  );
}
