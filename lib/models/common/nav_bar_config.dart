import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:PiliPlus/pages/dynamics/view.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/mine/view.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum NavigationBarType implements EnumWithLabel {
  home(
    '首页',
    Icon(LucideIcons.house),
    Icon(LucideIcons.house500),
    HomePage(),
  ),
  dynamics(
    '动态',
    Icon(LucideIcons.compass),
    Icon(LucideIcons.compass500),
    DynamicsPage(),
  ),
  mine(
    '我的',
    Icon(LucideIcons.userRound),
    Icon(LucideIcons.userRound500),
    MinePage(),
  ),
  ;

  @override
  final String label;
  final Icon icon;
  final Icon selectIcon;
  final Widget page;

  const NavigationBarType(this.label, this.icon, this.selectIcon, this.page);
}
