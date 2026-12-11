import 'dart:ui';

import 'package:PiliPlus/common/theme/app_design_tokens.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CustomToast extends StatelessWidget {
  const CustomToast(this.msg, {super.key});

  final String msg;

  static double toastOpacity = Pref.defaultToastOp;

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    final theme = Theme.of(context);
    final bg = surface.card.withValues(
      alpha: (surface.isDark ? 0.88 : 0.92) * toastOpacity.clamp(0.4, 1.0),
    );
    return Container(
      margin: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewPaddingOf(context).bottom + 84,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppCorner.full),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: surface.isDark ? .42 : .10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppCorner.full),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            decoration: ShapeDecoration(
              color: bg,
              shape: AppShape.all(AppCorner.full, border: surface.border),
            ),
            child: Text(
              msg,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget(this.msg, {super.key});

  ///loading msg
  final String msg;

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    final colorScheme = ColorScheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
      decoration: ShapeDecoration(
        color: surface.card,
        shape: AppShape.all(AppCorner.xl, border: surface.border),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: surface.isDark ? .45 : .10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        spacing: 16,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.8,
              valueColor: AlwaysStoppedAnimation(colorScheme.primary),
            ),
          ),
          Text(
            msg,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class NotifyWarning extends StatelessWidget {
  const NotifyWarning(this.msg, {super.key});

  final String msg;

  @override
  Widget build(BuildContext context) {
    final surface = context.surfaceColors;
    final colorScheme = ColorScheme.of(context);
    return Container(
      decoration: ShapeDecoration(
        color: surface.card,
        shape: AppShape.all(AppCorner.lg, border: surface.border),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: surface.isDark ? .42 : .10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        spacing: 10,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.triangleAlert,
            size: 20,
            color: surface.isDark
                ? const Color(0xFFFBBF24)
                : const Color(0xFFD97706),
          ),
          Flexible(
            child: Text(
              msg,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
