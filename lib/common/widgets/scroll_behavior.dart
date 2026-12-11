import 'dart:io' show Platform;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

/// Standard edge-fade extent mirroring Assetly's `edgeFadeExtent`.
const double edgeFadeExtent = 16.0;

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
  });

  final Axis axis;
  final Widget child;
  final double extent;

  @override
  Widget build(BuildContext context) {
    final vertical = axis == Axis.vertical;
    final start = vertical ? Alignment.topCenter : Alignment.centerLeft;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        final size = vertical ? bounds.height : bounds.width;
        if (size <= 0) {
          return const LinearGradient(
            colors: [Colors.black, Colors.black],
          ).createShader(bounds);
        }
        final stop = (extent / size).clamp(0.0, .45);
        return LinearGradient(
          begin: start,
          end: -start,
          colors: const [
            Colors.transparent,
            Colors.black,
            Colors.black,
            Colors.transparent,
          ],
          stops: [0, stop, 1 - stop, 1],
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
