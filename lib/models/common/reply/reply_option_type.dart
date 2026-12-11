import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum ReplyOptionType {
  allow('允许评论'),
  close('关闭评论'),
  choose('精选评论'),
  ;

  final String title;
  const ReplyOptionType(this.title);

  IconData get iconData => switch (this) {
    ReplyOptionType.allow => LucideIcons.messageSquareText,
    ReplyOptionType.close => LucideIcons.messageCircleOff,
    ReplyOptionType.choose => LucideIcons.messageCircleMore,
  };
}
