import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/common/widgets/elastic_press.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/scroll_behavior.dart' show edgeFadeExtent;
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/pages/webdav/webdav.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class WebDavSettingPage extends StatefulWidget {
  const WebDavSettingPage({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<WebDavSettingPage> createState() => _WebDavSettingPageState();
}

class _WebDavSettingPageState extends State<WebDavSettingPage> {
  final _uriCtr = TextEditingController(text: Pref.webdavUri);
  final _usernameCtr = TextEditingController(text: Pref.webdavUsername);
  final _passwordCtr = TextEditingController(text: Pref.webdavPassword);
  final _directoryCtr = TextEditingController(text: Pref.webdavDirectory);
  bool _obscureText = true;

  @override
  void dispose() {
    _uriCtr.dispose();
    _usernameCtr.dispose();
    _passwordCtr.dispose();
    _directoryCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    final showAppBar = widget.showAppBar;
    final padding = MediaQuery.viewPaddingOf(context);
    return SimpleScaffold(
      appBar: showAppBar ? AppBar(title: const Text('WebDAV 设置')) : null,
      body: ViewInsetsSafeArea(
        child: ListView(
          padding: padding.copyWith(
            top: edgeFadeExtent,
            left: 16 + (showAppBar ? padding.left : 0),
            right: 16 + (showAppBar ? padding.right : 0),
            bottom: padding.bottom + 100,
          ),
          children: [
            Material(
              color: surface.card,
              shape: AppShape.all(AppCorner.xl, border: surface.border),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _uriCtr,
                      decoration: const InputDecoration(
                        labelText: '地址',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _usernameCtr,
                      decoration: const InputDecoration(
                        labelText: '用户',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passwordCtr,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: '密码',
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _obscureText = !_obscureText),
                          icon: _obscureText
                              ? const Icon(LucideIcons.eye, size: 18)
                              : const Icon(LucideIcons.eyeOff, size: 18),
                        ),
                      ),
                      obscureText: _obscureText,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _directoryCtr,
                      decoration: const InputDecoration(
                        labelText: '路径',
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: ElasticPress(
                            maxGrowth: 4,
                            child: FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                shape: AppShape.all(AppCorner.md),
                              ),
                              onPressed: WebDav().backup,
                              child: const Text('备份设置'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElasticPress(
                            maxGrowth: 4,
                            child: FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                shape: AppShape.all(AppCorner.md),
                              ),
                              onPressed: WebDav().restore,
                              child: const Text('恢复设置'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      fab: Padding(
        padding: .only(
          right: kFloatingActionButtonMargin + (showAppBar ? padding.right : 0),
          bottom: kFloatingActionButtonMargin + padding.bottom,
        ),
        child: ViewInsetsSafeArea(
          child: ElasticPress(
            maxGrowth: 4,
            child: FloatingActionButton(
              child: const Icon(LucideIcons.save),
              onPressed: () async {
                await GStorage.setting.putAll({
                  SettingBoxKey.webdavUri: _uriCtr.text,
                  SettingBoxKey.webdavUsername: _usernameCtr.text,
                  SettingBoxKey.webdavPassword: _passwordCtr.text,
                  SettingBoxKey.webdavDirectory: _directoryCtr.text,
                });
                if (_uriCtr.text.isEmpty) {
                  return;
                }
                try {
                  final res = await WebDav().init();
                  if (res.first) {
                    SmartDialog.showToast('配置成功');
                  } else {
                    SmartDialog.showToast('配置失败: ${res.second}');
                  }
                } catch (e) {
                  SmartDialog.showToast('配置失败: ${e.toString()}');
                  return;
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
