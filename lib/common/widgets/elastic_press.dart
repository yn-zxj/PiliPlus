import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

const double _liftSnap = 0.975;

final SpringDescription _pressSpring = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 311,
  ratio: 0.593,
);

/// Assetly / FlClash tactile spring swell on press.
///
/// Paint-time transform only: layout and hit testing stay stable. Respects
/// platform reduced-motion settings automatically.
class ElasticPress extends StatefulWidget {
  const ElasticPress({
    super.key,
    required this.child,
    this.enabled = true,
    this.maxGrowth = 10,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final bool enabled;
  final double maxGrowth;
  final Alignment alignment;

  @override
  State<ElasticPress> createState() => _ElasticPressState();
}

class _ElasticPressState extends State<ElasticPress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lift = AnimationController.unbounded(
    vsync: this,
  );
  int? _pointer;
  bool _releasing = false;
  double _growth = .03;

  @override
  void initState() {
    super.initState();
    _lift.addListener(_settle);
  }

  @override
  void dispose() {
    _lift.dispose();
    super.dispose();
  }

  void _springTo(double target) {
    _lift.animateWith(
      SpringSimulation(_pressSpring, _lift.value, target, _lift.velocity),
    );
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!widget.enabled ||
        _pointer != null ||
        event.buttons & kPrimaryButton == 0 ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _pointer = event.pointer;
    _releasing = false;
    final side = context.size?.longestSide ?? 0;
    _growth = side <= 0 ? .03 : math.min(.18, widget.maxGrowth / side);
    _springTo(1);
  }

  void _handlePointerEnd(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _releasing = true;
    _settle();
  }

  void _settle() {
    if (!_releasing || _lift.value < _liftSnap) return;
    _releasing = false;
    _springTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _handlePointerDown,
      onPointerUp: _handlePointerEnd,
      onPointerCancel: _handlePointerEnd,
      child: AnimatedBuilder(
        animation: _lift,
        builder: (context, child) => Transform.scale(
          scale: 1 + _lift.value * _growth,
          alignment: widget.alignment,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
