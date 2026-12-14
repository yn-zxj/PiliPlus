import 'dart:async';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/common/widgets/scroll_behavior.dart' show edgeFadeExtent;
import 'package:PiliPlus/common/widgets/staggered_entry.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/player_bar.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/mine_tab_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/mine/widgets/fav_item.dart';
import 'package:PiliPlus/pages/mine/widgets/history_item.dart';
import 'package:PiliPlus/pages/mine/widgets/later_item.dart';
import 'package:PiliPlus/pages/mine/widgets/sub_item.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class MinePage extends StatefulWidget {
  const MinePage({super.key, this.showBackBtn = false});

  final bool showBackBtn;

  @override
  State<MinePage> createState() => _MediaPageState();
}

class _MediaPageState extends CommonPageState<MinePage>
    with AutomaticKeepAliveClientMixin {
  final MineController controller = Get.putOrFind(MineController.new);
  late final MainController _mainController = Get.find<MainController>();
  late ThemeData theme;

  @override
  bool get wantKeepAlive => true;

  bool get checkPage =>
      _mainController.navigationBars[0] != NavigationBarType.mine &&
      _mainController.selectedIndex.value == 0;

  @override
  bool onNotificationType1(UserScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType1(notification);
  }

  @override
  bool onNotificationType2(ScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType2(notification);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final secondary = theme.colorScheme.secondary;
    return Column(
      children: [
        Padding(
          padding: const .symmetric(vertical: 10),
          child: _buildHeaderActions,
        ),
        Expanded(
          child: Material(
            type: .transparency,
            child: refreshIndicator(
              onRefresh: controller.onRefresh,
              child: onBuild(
                CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const .only(top: edgeFadeExtent),
                      sliver: SliverToBoxAdapter(
                        child: StaggeredEntry(
                          index: 0,
                          child: _buildUserInfo(theme, secondary),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: StaggeredEntry(
                        index: 1,
                        child: _buildActions(secondary),
                      ),
                    ),
                    for (final tab in controller.mineTabs)
                      switch (tab) {
                        .favorite => Obx(_buildFav),
                        .history => Obx(_buildHistory),
                        .later => Obx(_buildLater),
                        .sub => Obx(_buildSub),
                      },
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 150),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(Color primary) {
    final surface = context.surfaceColors;
    final accent = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Material(
        color: surface.card,
        shape: AppShape.all(AppCorner.xl, border: surface.border),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Row(
            children: controller.list
                .map(
                  (e) => Expanded(
                    child: ElasticPress(
                      maxGrowth: 5,
                      child: InkWell(
                        onTap: e.onTap,
                        borderRadius: BorderRadius.circular(AppCorner.md),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            spacing: 7,
                            mainAxisSize: .min,
                            mainAxisAlignment: .center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: ShapeDecoration(
                                  color: accent.withValues(
                                    alpha: surface.isDark ? .18 : .10,
                                  ),
                                  shape: AppShape.all(
                                    AppCorner.sm,
                                    border: surface.isDark
                                        ? Colors.white.withValues(alpha: .06)
                                        : null,
                                  ),
                                ),
                                child: Icon(e.icon, size: 20, color: accent),
                              ),
                              Text(
                                e.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget get _buildHeaderActions {
    const iconSize = 20.0;
    const padding = EdgeInsets.all(8);
    const style = ButtonStyle(tapTargetSize: .shrinkWrap);
    final iconColor = context.surfaceColors.mutedForeground;
    return PlayerBar(
      left: widget.showBackBtn
          ? const Padding(
              padding: EdgeInsets.only(left: 8),
              child: BackButton(),
            )
          : const SizedBox.shrink(),
      right: Row(
        spacing: 4,
        mainAxisSize: .min,
        children: [
          if (!_mainController.hasHome) ...[
            IconButton(
              iconSize: iconSize,
              color: iconColor,
              padding: padding,
              style: style,
              tooltip: '搜索',
              onPressed: () => Get.toNamed('/search'),
              icon: const Icon(LucideIcons.search, size: iconSize),
            ),
            msgBadge(_mainController, color: iconColor),
          ],
          if (GStorage.reply != null)
            IconButton(
              iconSize: iconSize,
              color: iconColor,
              padding: padding,
              style: style,
              tooltip: '评论记录',
              onPressed: () => Get.toNamed('/myReply'),
              icon: const Icon(LucideIcons.messageCircle, size: iconSize),
            ),
          Obx(
            () {
              final anonymity = MineController.anonymity.value;
              return IconButton(
                iconSize: iconSize,
                color: anonymity ? theme.colorScheme.primary : iconColor,
                padding: padding,
                style: style,
                tooltip: "${anonymity ? '退出' : '进入'}无痕模式",
                onPressed: MineController.onChangeAnonymity,
                // Eye glyph has a wider aspect ratio (shorter height) in Lucide,
                // so +2dp optical compensation balances it with circular neighbors.
                icon: anonymity
                    ? const Icon(LucideIcons.eyeOff, size: 21)
                    : const Icon(LucideIcons.eye, size: 22),
              );
            },
          ),
          IconButton(
            iconSize: iconSize,
            color: iconColor,
            padding: padding,
            style: style,
            tooltip: '切换账号',
            onPressed: () => LoginPageController.switchAccountDialog(context),
            icon: const Icon(LucideIcons.usersRound, size: iconSize),
          ),
          Obx(
            () => IconButton(
              iconSize: iconSize,
              color: iconColor,
              padding: padding,
              style: style,
              tooltip: '切换至${controller.nextThemeType.label}主题',
              onPressed: controller.onChangeTheme,
              icon: controller.themeType.value.icon,
            ),
          ),
          IconButton(
            iconSize: iconSize,
            color: iconColor,
            padding: padding,
            style: style,
            tooltip: '设置',
            onPressed: () => Get.toNamed('/setting', preventDuplicates: false),
            icon: const Icon(LucideIcons.settings, size: iconSize),
          ),
          const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _buildUserInfo(ThemeData theme, Color secondary) {
    final surface = context.surfaceColors;
    final style = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      color: theme.colorScheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final labelStyle = theme.textTheme.labelMedium!.copyWith(
      color: surface.mutedForeground,
    );
    final coinLabelStyle = TextStyle(
      fontSize: theme.textTheme.labelMedium!.fontSize,
      color: surface.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final coinValStyle = TextStyle(
      fontSize: theme.textTheme.labelMedium!.fontSize,
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.primary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Obx(() {
      final userInfo = controller.userInfo.value;
      final levelInfo = userInfo.levelInfo;
      final hasLevel = levelInfo != null;
      final isVip = userInfo.vipStatus != null && userInfo.vipStatus! > 0;
      final userStat = controller.userStat.value;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Material(
          color: surface.card,
          shape: AppShape.all(AppCorner.xl, border: surface.border),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  behavior: .opaque,
                  onTap: controller.onLogin,
                  onLongPress: () {
                    Feedback.forLongPress(context);
                    controller.onLogin(true);
                  },
                  onSecondaryTap: PlatformUtils.isMobile
                      ? null
                      : () => controller.onLogin(true),
                  child: Row(
                    children: [
                      userInfo.face != null
                          ? Stack(
                              clipBehavior: .none,
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: surface.border,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(1.5),
                                    child: NetworkImgLayer(
                                      src: userInfo.face,
                                      type: .avatar,
                                      width: 56,
                                      height: 56,
                                    ),
                                  ),
                                ),
                                if (isVip)
                                  Positioned(
                                    right: -1,
                                    bottom: -2,
                                    child: SvgPicture.asset(
                                      Assets.vipIcon,
                                      height: 19,
                                      semanticsLabel: "大会员",
                                    ),
                                  ),
                              ],
                            )
                          : ClipOval(
                              child: Image.asset(
                                width: 56,
                                height: 56,
                                cacheHeight: 56.cacheSize(context),
                                Assets.avatarPlaceHolder,
                                semanticLabel: "默认头像",
                              ),
                            ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisSize: .min,
                          mainAxisAlignment: .center,
                          crossAxisAlignment: .start,
                          children: [
                            Row(
                              spacing: 6,
                              children: [
                                Flexible(
                                  child: Text(
                                    userInfo.uname ?? '点击登录',
                                    style: theme.textTheme.titleMedium!
                                        .copyWith(
                                          fontSize: 16.5,
                                          height: 1.15,
                                          color: isVip && userInfo.vipType == 2
                                              ? theme.colorScheme.vipColor
                                              : null,
                                        ),
                                    maxLines: 1,
                                    overflow: .ellipsis,
                                  ),
                                ),
                                BiliUtils.levelPicture(
                                  levelInfo?.currentLevel ?? 0,
                                  isSeniorMember: userInfo.isSeniorMember == 1,
                                  height: 10,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '硬币 ',
                                    style: coinLabelStyle,
                                  ),
                                  TextSpan(
                                    text: userInfo.money?.toString() ?? '-',
                                    style: coinValStyle,
                                  ),
                                  TextSpan(
                                    text: "    经验 ",
                                    style: coinLabelStyle,
                                  ),
                                  TextSpan(
                                    text:
                                        levelInfo?.currentExp?.toString() ??
                                        '-',
                                    style: coinValStyle,
                                  ),
                                  TextSpan(
                                    text: "/${levelInfo?.nextExp ?? '-'}",
                                    style: coinLabelStyle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 225),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppCorner.full,
                                ),
                                child: LinearProgressIndicator(
                                  minHeight: 4,
                                  value: hasLevel
                                      ? (levelInfo.currentExp! /
                                                levelInfo.nextExp!)
                                            .clamp(0.0, 1.0)
                                      : 0,
                                  backgroundColor: surface.muted,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    theme.colorScheme.primary,
                                  ),
                                  stopIndicatorColor: Colors.transparent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: surface.border.withValues(alpha: .7)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _btn(
                      count: userStat.dynamicCount,
                      countStyle: style,
                      name: '动态',
                      labelStyle: labelStyle,
                      onTap: () => controller.push('memberDynamics'),
                    ),
                    _btn(
                      count: userStat.following,
                      countStyle: style,
                      name: '关注',
                      labelStyle: labelStyle,
                      onTap: () => controller.push('follow'),
                    ),
                    _btn(
                      count: userStat.follower,
                      countStyle: style,
                      name: '粉丝',
                      labelStyle: labelStyle,
                      onTap: () => controller.push('fan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _btn({
    required int? count,
    required TextStyle countStyle,
    required String name,
    required TextStyle? labelStyle,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: ElasticPress(
        maxGrowth: 5,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppCorner.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              spacing: 4,
              mainAxisSize: .min,
              mainAxisAlignment: .center,
              children: [
                Text(
                  count?.toString() ?? '-',
                  style: countStyle,
                ),
                Text(
                  name,
                  style: labelStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _autoRefresh(MineRefreshMixin tabCtr) => Timer(
    const Duration(milliseconds: 150),
    () => tabCtr.onRefresh(isManual: false),
  );

  Widget _buildFav() {
    return _buildTab(
      .favorite,
      controller.favCtr!,
      itemBuilder: (element) => FavFolderItem(
        item: element,
        onPop: () => _autoRefresh(controller.favCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/fav',
      )?.whenComplete(() => _autoRefresh(controller.favCtr!)),
    );
  }

  Widget _buildHistory() {
    return _buildTab(
      .history,
      controller.historyCtr!,
      itemBuilder: (element) => MineHistoryItem(
        item: element,
        onPop: () => _autoRefresh(controller.historyCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/history',
      )?.whenComplete(() => _autoRefresh(controller.historyCtr!)),
    );
  }

  Widget _buildLater() {
    return _buildTab(
      .later,
      controller.laterCtr!,
      itemBuilder: (element) => MineLaterItem(
        item: element,
        onPop: () => _autoRefresh(controller.laterCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/later',
      )?.whenComplete(() => _autoRefresh(controller.laterCtr!)),
    );
  }

  Widget _buildSub() {
    return _buildTab(
      .sub,
      controller.subCtr!,
      itemBuilder: (element) => MineSubItem(
        item: element,
        onPop: () => _autoRefresh(controller.subCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/subscription',
      )?.whenComplete(() => _autoRefresh(controller.subCtr!)),
    );
  }

  Widget _buildTab<R, T>(
    MineTabType tab,
    MineRefreshMixin<R, T> tabCtr, {
    required Widget Function(T element) itemBuilder,
    required VoidCallback onPushDetail,
  }) {
    final surface = context.surfaceColors;
    final useVerticalGrid = tab == .favorite;
    final Widget contentSliver;
    switch (tabCtr.loadingState.value) {
      case Loading():
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      case Success(:final response):
        if (response == null || response.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        if (useVerticalGrid) {
          contentSliver = SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithExtentAndRatio(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: Style.aspectRatio,
                mainAxisExtent: MediaQuery.textScalerOf(context).scale(60),
              ),
              itemCount: response.length,
              itemBuilder: (context, index) {
                if (index == response.length - 1) {
                  tabCtr.onLoadMore();
                }
                return itemBuilder(response[index]);
              },
            ),
          );
        } else {
          contentSliver = SliverToBoxAdapter(
            child: SizedBox(
              height: 180,
              child: ListView.separated(
                itemCount: response.length,
                controller: tabCtr.scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const .only(left: 16, top: 6, right: 16),
                itemBuilder: (context, index) {
                  if (index == response.length - 1) {
                    tabCtr.onLoadMore();
                  }
                  return SizedBox(
                    width: 180,
                    child: itemBuilder(response[index]),
                  );
                },
                scrollDirection: .horizontal,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
              ),
            ),
          );
        }
      case Error(:final errMsg):
        if (errMsg == null) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        contentSliver = SliverToBoxAdapter(
          child: SizedBox(
            height: 140,
            child: Center(child: Text(errMsg, textAlign: .center)),
          ),
        );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 10, 4),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onPushDetail,
                    borderRadius: BorderRadius.circular(AppCorner.sm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tab.label,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          if (tabCtr.count != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: ShapeDecoration(
                                color: surface.muted,
                                shape: AppShape.all(AppCorner.full),
                              ),
                              child: Text(
                                '${tabCtr.count}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: surface.mutedForeground,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 4),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 16,
                            color: surface.mutedForeground,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '刷新',
                  onPressed: tabCtr.onRefresh,
                  icon: Icon(
                    LucideIcons.refreshCw,
                    size: 18,
                    color: surface.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
        contentSliver,
      ],
    );
  }
}
