import 'dart:io' show Platform;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

/// Standard edge-fade extent (logical pixels) for scrollable boundaries.
const double edgeFadeExtent = 20.0;

/// Peak opacity of the edge fade at the outermost pixel (0.0 = off, 1.0 = full
/// erase). Keeping this subtle prevents harsh washed-out bands while still
/// easing smoothly from 100% to 0% fade strength.
const double edgeFadeMaxOpacity = 0.45;

const Set<PointerDeviceKind> desktopDragDevices = {
  .touch,
  .mouse,
  .trackpad,
  .stylus,
  .invertedStylus,
  .unknown,
};

/// Keeps a subtle fade at both edges of scrollable lists, grids, and horizontal
/// strips (mirroring Assetly's `AssetlyScrollBehavior`), while skipping text
/// editors, full-screen page swipers, and image viewers.
class PiliScrollBehavior extends MaterialScrollBehavior {
  const PiliScrollBehavior({
    this.enableDesktopDrag = false,
    this.enableEdgeFade = true,
  });

  final bool enableDesktopDrag;
  final bool enableEdgeFade;

  bool _shouldSkipFade(BuildContext context, ScrollableDetails details) {
    if (context.findAncestorWidgetOfExactType<EditableText>() != null) {
      return true;
    }
    // Skip PageView / TabBarView swipers so full-screen page edges stay crisp.
    if (details.controller is PageController ||
        details.physics is PageScrollPhysics) {
      return true;
    }
    if (context.findAncestorWidgetOfExactType<InteractiveViewer>() != null) {
      return true;
    }
    return false;
  }

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (!enableEdgeFade || _shouldSkipFade(context, details)) {
      return child;
    }
    return ScrollEdgeFade(
      axis: axisDirectionToAxis(details.direction),
      child: child,
    );
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (Platform.isAndroid) {
      return StretchingOverscrollIndicator(
        axisDirection: details.direction,
        clipBehavior: details.decorationClipBehavior ?? .hardEdge,
        child: child,
      );
    }
    return child;
  }

  @override
  Set<PointerDeviceKind> get dragDevices =>
      enableDesktopDrag ? desktopDragDevices : super.dragDevices;
}

class ScrollEdgeFade extends StatelessWidget {
  const ScrollEdgeFade({
    super.key,
    required this.axis,
    required this.child,
    this.extent = edgeFadeExtent,
    this.maxOpacity = edgeFadeMaxOpacity,
  });

  final Axis axis;
  final Widget child;
  final double extent;
  final double maxOpacity;

  // Normalized ease-out fade strength curve from 100% at the edge down to 0%.
  static const List<double> _curvePositions = [0.0, 0.25, 0.55, 0.82, 1.0];
  static const List<double> _curveStrengths = [1.0, 0.65, 0.30, 0.08, 0.0];

  @override
  Widget build(BuildContext context) {
    final vertical = axis == Axis.vertical;
    final start = vertical ? Alignment.topCenter : Alignment.centerLeft;
    final peak = maxOpacity.clamp(0.0, 1.0);
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        final size = vertical ? bounds.height : bounds.width;
        if (size <= 0 || peak <= 0) {
          return const LinearGradient(
            colors: [Colors.black, Colors.black],
          ).createShader(bounds);
        }
        final stop = (extent / size).clamp(0.0, .45);
        final colors = <Color>[
          for (final s in _curveStrengths)
            Colors.black.withValues(alpha: 1.0 - peak * s),
          for (final s in _curveStrengths.reversed)
            Colors.black.withValues(alpha: 1.0 - peak * s),
        ];
        final stops = <double>[
          for (final p in _curvePositions) p * stop,
          for (final p in _curvePositions.reversed) 1.0 - p * stop,
        ];
        return LinearGradient(
          begin: start,
          end: -start,
          colors: colors,
          stops: stops,
        ).createShader(bounds);
      },
      child: child,
    );
  }
}

class CustomScrollBehavior extends PiliScrollBehavior {
  const CustomScrollBehavior({super.enableEdgeFade})
    : super(enableDesktopDrag: true);
}

class NoOverscrollIndicator extends CustomScrollBehavior {
  const NoOverscrollIndicator() : super(enableEdgeFade: false);

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
