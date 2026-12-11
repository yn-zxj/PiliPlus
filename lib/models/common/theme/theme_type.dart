import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum ThemeType implements EnumWithLabel {
  light('浅色'),
  dark('深色'),
  system('跟随系统'),
  ;

  @override
  final String label;
  const ThemeType(this.label);

  ThemeMode get toThemeMode => switch (this) {
    ThemeType.light => ThemeMode.light,
    ThemeType.dark => ThemeMode.dark,
    ThemeType.system => ThemeMode.system,
  };

  Icon get icon => switch (this) {
    ThemeType.light => const Icon(LucideIcons.sun),
    ThemeType.dark => const Icon(LucideIcons.moon),
    ThemeType.system => const Icon(LucideIcons.sunMoon),
  };
}
