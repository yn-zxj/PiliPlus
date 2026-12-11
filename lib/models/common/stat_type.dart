import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show IconData;

enum StatType {
  view(LucideIcons.eye, '观看'),
  danmaku(LucideIcons.captions, '弹幕'),
  like(LucideIcons.thumbsUp, '点赞'),
  reply(LucideIcons.messageCircle, '评论'),
  follow(LucideIcons.heart, '关注'),
  play(LucideIcons.circlePlay, '播放'),
  listen(LucideIcons.headphones, '播放'),
  ;

  final IconData iconData;
  final String label;
  const StatType(this.iconData, this.label);
}
