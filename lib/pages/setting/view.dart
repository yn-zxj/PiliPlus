import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/scroll_behavior.dart' show edgeFadeExtent;
import 'package:PiliPlus/common/widgets/staggered_entry.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/http/login.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/about/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/webdav/view.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class _SettingsModel {
  final SettingType type;
  final String? subtitle;
  final Icon icon;

  const _SettingsModel({
    required this.type,
    this.subtitle,
    required this.icon,
  });
}

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  late SettingType _type = .privacySetting;
  final RxBool _noAccount = Accounts.account.isEmpty.obs;
  late bool _isPortrait;
  late ThemeData theme;

  static const List<_SettingsModel> _items = [
    _SettingsModel(
      type: .privacySetting,
      subtitle: '账号、黑名单',
      icon: Icon(LucideIcons.shield),
    ),
    _SettingsModel(
      type: .recommendSetting,
      subtitle: '推荐来源（web/app）、刷新保留内容、过滤器',
      icon: Icon(LucideIcons.compass),
    ),
    _SettingsModel(
      type: .videoSetting,
      subtitle: '画质、音质、解码、缓冲、音频输出等',
      icon: Icon(LucideIcons.video),
    ),
    _SettingsModel(
      type: .playSetting,
      subtitle: '双击/长按、全屏、后台播放、弹幕、字幕、底部进度条等',
      icon: Icon(LucideIcons.hand),
    ),
    _SettingsModel(
      type: .dmSetting,
      subtitle: '点击弹幕、弹幕行高、彩色弹幕、合并弹幕',
      icon: Icon(LucideIcons.captions),
    ),
    _SettingsModel(
      type: .replySetting,
      subtitle: '过滤、屏蔽、记录、默认展示等',
      icon: Icon(LucideIcons.messageCircle),
    ),
    _SettingsModel(
      type: .dynSetting,
      subtitle: '过滤、屏蔽、默认展示等',
      icon: Icon(LucideIcons.sparkles),
    ),
    _SettingsModel(
      type: .styleSetting,
      subtitle: '横屏适配（平板）、侧栏、列宽、首页、动态红点、主题、字号、图片、帧率等',
      icon: Icon(LucideIcons.palette),
    ),
    _SettingsModel(
      type: .extraSetting,
      subtitle: '震动、搜索、收藏、ai、评论、动态、代理、更新检查等',
      icon: Icon(LucideIcons.puzzle),
    ),
    _SettingsModel(
      type: .webdavSetting,
      icon: Icon(LucideIcons.database),
    ),
    _SettingsModel(
      type: .about,
      icon: Icon(LucideIcons.info),
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    _isPortrait = MediaQuery.isPortraitOf(context);
  }

  @override
  Widget build(BuildContext context) {
    return SimpleScaffold(
      appBar: AppBar(
        title: _isPortrait ? const Text('设置') : Text(_type.title),
      ),
      body: ViewSafeArea(
        child: _isPortrait
            ? _buildList(theme)
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: _buildList(theme),
                  ),
                  VerticalDivider(
                    width: 1,
                    color: context.surfaceColors.border,
                  ),
                  Expanded(
                    flex: 6,
                    child: switch (_type) {
                      .webdavSetting => const WebDavSettingPage(
                        showAppBar: false,
                      ),
                      .about => const AboutPage(showAppBar: false),
                      _ => CommonSetting(settingType: _type, showAppBar: false),
                    },
                  ),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    _noAccount.close();
    super.dispose();
  }

  void _toPage(SettingType type) {
    if (_isPortrait) {
      Get.to(
        () => switch (type) {
          .webdavSetting => const WebDavSettingPage(),
          .about => const AboutPage(),
          _ => CommonSetting(settingType: type),
        },
      );
    } else {
      _type = type;
      setState(() {});
    }
  }

  Color? _getTileColor(ThemeData theme, SettingType type) {
    if (_isPortrait) {
      return null;
    } else {
      return type == _type ? theme.colorScheme.onInverseSurface : null;
    }
  }

  Widget _buildSection({
    required IconData icon,
    required String label,
    required List<Widget> children,
  }) {
    final surface = context.surfaceColors;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 52,
            endIndent: 16,
            color: surface.border.withValues(alpha: .8),
          ),
        );
      }
      rows.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Row(
            children: [
              Icon(icon, size: 15, color: surface.mutedForeground),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .1,
                  color: surface.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: surface.card,
          shape: AppShape.all(AppCorner.xl, border: surface.border),
          clipBehavior: Clip.antiAlias,
          child: Column(children: rows),
        ),
      ],
    );
  }

  Widget _buildRow({
    required Widget icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    Color? tileColor,
    bool isDestructive = false,
  }) {
    final surface = context.surfaceColors;
    final iconColor = isDestructive
        ? theme.colorScheme.error
        : (surface.isDark
              ? surface.mutedForeground
              : theme.colorScheme.onSurface.withValues(alpha: .78));
    final titleColor = isDestructive
        ? theme.colorScheme.error
        : theme.colorScheme.onSurface;
    return ElasticPress(
      maxGrowth: 4,
      child: Material(
        color: tileColor ?? Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  IconTheme.merge(
                    data: IconThemeData(size: 20, color: iconColor),
                    child: SizedBox(width: 22, child: Center(child: icon)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: titleColor,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: surface.mutedForeground,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: surface.mutedForeground,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(ThemeData theme) {
    final padding = MediaQuery.viewPaddingOf(context);
    Widget rowFor(_SettingsModel item) => _buildRow(
      icon: item.icon,
      title: item.type.title,
      subtitle: item.subtitle,
      tileColor: _getTileColor(theme, item.type),
      onTap: () => _toPage(item.type),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(16, edgeFadeExtent, 16, padding.bottom + 100),
      children: [
        _buildSearchItem(theme),
        StaggeredEntry(
          index: 0,
          child: _buildSection(
            icon: LucideIcons.slidersHorizontal,
            label: '外观与通用',
            children: [
              rowFor(_items[7]), // styleSetting
              rowFor(_items[1]), // recommendSetting
              rowFor(_items[8]), // extraSetting
            ],
          ),
        ),
        StaggeredEntry(
          index: 1,
          child: _buildSection(
            icon: LucideIcons.circlePlay,
            label: '播放与互动',
            children: [
              rowFor(_items[2]), // videoSetting
              rowFor(_items[3]), // playSetting
              rowFor(_items[4]), // dmSetting
              rowFor(_items[5]), // replySetting
              rowFor(_items[6]), // dynSetting
            ],
          ),
        ),
        StaggeredEntry(
          index: 2,
          child: Obx(
            () => _buildSection(
              icon: LucideIcons.shield,
              label: '账号与同步',
              children: [
                rowFor(_items[0]), // privacySetting
                rowFor(_items[9]), // webdavSetting
                _buildRow(
                  icon: const Icon(LucideIcons.usersRound),
                  title: '切换账号',
                  onTap: () => LoginPageController.switchAccountDialog(context),
                ),
                if (!_noAccount.value)
                  _buildRow(
                    icon: const Icon(LucideIcons.logOut),
                    title: '退出登录',
                    isDestructive: true,
                    onTap: () => _logoutDialog(context),
                  ),
              ],
            ),
          ),
        ),
        StaggeredEntry(
          index: 3,
          child: _buildSection(
            icon: LucideIcons.info,
            label: '应用信息',
            children: [
              rowFor(_items[10]), // about
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _removeAccounts(Set<LoginAccount> accounts) async {
    await Accounts.deleteAll(accounts);
    if (mounted) _noAccount.value = Accounts.account.isEmpty;
  }

  static Future<LoginAccount?> _logoutWrapper(LoginAccount account) async {
    try {
      final res = await LoginHttp.logout(account);
      return res.isSuccess ? account : null;
    } catch (e, s) {
      Utils.reportError(e, s);
      return null;
    }
  }

  Future<void> _logoutDialog(BuildContext context) async {
    final result = await showDialog<Set<LoginAccount>>(
      context: context,
      builder: (context) => MultiSelectDialog<LoginAccount>(
        title: '选择要登出的账号uid',
        initValues: const Iterable.empty(),
        values: {
          for (final i in Accounts.account.values) i: i.mid.toString(),
        },
      ),
    );
    if (!context.mounted || result == null || result.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('提示'),
          content: Text(
            "确认要退出以下账号登录吗\n\n${result.map((i) => i.mid).join('\n')}",
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: Text(
                '点错了',
                style: TextStyle(color: theme.colorScheme.outline),
              ),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                _removeAccounts(result);
              },
              child: Text(
                '仅登出',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
            TextButton(
              onPressed: () async {
                SmartDialog.showLoading();
                final res = await Future.wait(result.map(_logoutWrapper));
                SmartDialog.dismiss();
                final logoutAccounts = res.nonNulls.toSet();
                if (logoutAccounts.isEmpty) {
                  SmartDialog.showToast('所选账号均退出登录失败');
                } else {
                  Get.back();
                  _removeAccounts(logoutAccounts);
                  if (logoutAccounts.length != result.length) {
                    result.removeWhere(logoutAccounts.contains);
                    SmartDialog.showToast(
                      '账号 ${result.map((i) => i.mid).join(",")} 退出登录失败',
                    );
                  }
                }
              },
              child: const Text('确认'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchItem(ThemeData theme) {
    final surface = context.surfaceColors;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: ElasticPress(
        maxGrowth: 4,
        child: Material(
          color: surface.isDark ? surface.muted : surface.card,
          shape: AppShape.all(AppCorner.full, border: surface.border),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Get.toNamed('/settingsSearch'),
            borderRadius: const BorderRadius.all(
              Radius.circular(AppCorner.full),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(
                      size: 17,
                      applyTextScaling: true,
                      LucideIcons.search,
                      color: surface.mutedForeground,
                    ),
                    Text(
                      '搜索设置项',
                      style: TextStyle(
                        height: 1.1,
                        fontSize: 13.5,
                        color: surface.mutedForeground,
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
}
