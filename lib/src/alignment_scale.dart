import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'scale_config.dart';
import 'scale_painters.dart';

/// A sensor-driven alignment widget that displays a horizontal or vertical scale
/// with a moving ball. The ball position reflects device tilt (roll for
/// horizontal, pitch for vertical). Appearance and thresholds are configurable.
class AlignmentScale extends StatefulWidget {
  final AlignmentScaleConfig config;

  /// Optional callback with latest angle in degrees and whether it's within
  /// +/- [inRangeDegrees] of the center (computed via [config.guideLineDegrees]
  /// first value if present, else 0).
  final void Function(double angleDegrees, bool inRange)? onAngleUpdate;

  /// If provided, overrides sensor input with a fixed angle (degrees).
  /// Useful for testing or external control.
  final double? overrideAngleDegrees;

  const AlignmentScale({
    super.key,
    this.config = const AlignmentScaleConfig(),
    this.onAngleUpdate,
    this.overrideAngleDegrees,
  });

  @override
  State<AlignmentScale> createState() => _AlignmentScaleState();
}

class _AlignmentScaleState extends State<AlignmentScale> {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _smoothedAngle = 0.0;
  double _lastVisualPos = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.overrideAngleDegrees == null) {
      _startSensors();
    } else {
      _smoothedAngle = widget.overrideAngleDegrees!.clamp(
        -widget.config.angleRangeDegrees,
        widget.config.angleRangeDegrees,
      );
    }
  }

  @override
  void didUpdateWidget(covariant AlignmentScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.overrideAngleDegrees != widget.overrideAngleDegrees) {
      if (widget.overrideAngleDegrees != null) {
        _accelSub?.cancel();
        _accelSub = null;
        setState(() {
          _smoothedAngle = widget.overrideAngleDegrees!.clamp(
            -widget.config.angleRangeDegrees,
            widget.config.angleRangeDegrees,
          );
        });
      } else {
        _startSensors();
      }
    }
  }

  void _startSensors() {
    _accelSub?.cancel();
    _accelSub = accelerometerEventStream().listen((event) {
      // Compute angle based on chosen axis.
      // Horizontal -> roll-like (left/right)
      // Vertical   -> pitch-like (up/down)
      double angleDegrees;
      if (widget.config.axis == Axis.horizontal) {
        // roll approx: atan2(y, z) -> range [-180, 180]
        angleDegrees = math.atan2(event.y, event.z) * (180 / math.pi);
      } else {
        // pitch approx: atan2(-x, sqrt(y^2 + z^2)) -> range [-180, 180]
        angleDegrees =
            math.atan2(-event.x, math.sqrt(event.y * event.y + event.z * event.z)) *
                (180 / math.pi);
      }

      final double clamped = angleDegrees.clamp(
        -widget.config.angleRangeDegrees,
        widget.config.angleRangeDegrees,
      );
      _smoothedAngle = _smoothedAngle +
          (widget.config.smoothingFactor * (clamped - _smoothedAngle));

      final double inRangeDeg = widget.config.guideLineDegrees.isNotEmpty
          ? widget.config.guideLineDegrees.first
          : 0.0;
      final bool isInRange = _smoothedAngle.abs() <= inRangeDeg;
      widget.onAngleUpdate?.call(_smoothedAngle, isInRange);

      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    super.dispose();
  }

  Color _resolveBallColor(double angleDegrees) {
    Color color = widget.config.defaultBallColor;
    final double absAngle = angleDegrees.abs();
    for (final AngleColorZone zone in widget.config.angleColorZones) {
      if (absAngle >= zone.minAbsDegrees) {
        color = zone.ballColor;
      } else {
        break;
      }
    }
    return color;
  }

  @override
  Widget build(BuildContext context) {
    final Size trackSize = widget.config.scaleSize;

    final double normalized =
        (_smoothedAngle / widget.config.angleRangeDegrees).clamp(-1.0, 1.0);

    final double targetPos = widget.config.axis == Axis.horizontal
        ? (trackSize.width - widget.config.ballSize) * (normalized * 0.5 + 0.5)
        : (trackSize.height - widget.config.ballSize) * (normalized * 0.5 + 0.5);

    _lastVisualPos = _lastVisualPos +
        ((widget.config.smoothingFactor) * (targetPos - _lastVisualPos));

    final Color ballColor = _resolveBallColor(_smoothedAngle);

    final Widget track = Container(
      width: trackSize.width,
      height: trackSize.height,
      decoration: BoxDecoration(
        color: widget.config.scaleBackgroundColor,
        borderRadius: BorderRadius.circular(widget.config.scaleBorderRadius),
      ),
      child: CustomPaint(
        painter: widget.config.axis == Axis.horizontal
            ? HorizontalScalePainter(widget.config)
            : VerticalScalePainter(widget.config),
        size: trackSize,
      ),
    );

    final Widget ball = Container(
      width: widget.config.ballSize,
      height: widget.config.ballSize,
      decoration: BoxDecoration(
        color: ballColor,
        shape: BoxShape.circle,
      ),
    );

    return RepaintBoundary(
      child: widget.config.axis == Axis.horizontal
          ? SizedBox(
              width: trackSize.width,
              height: math.max(trackSize.height, widget.config.ballSize),
              child: Stack(
                alignment: Alignment.centerLeft,
                children: <Widget>[
                  Align(alignment: Alignment.center, child: track),
                  Positioned(
                    left: _lastVisualPos,
                    top: (trackSize.height - widget.config.ballSize) / 2,
                    child: ball,
                  ),
                ],
              ),
            )
          : SizedBox(
              width: math.max(trackSize.width, widget.config.ballSize),
              height: trackSize.height,
              child: Stack(
                alignment: Alignment.topCenter,
                children: <Widget>[
                  Align(alignment: Alignment.center, child: track),
                  Positioned(
                    top: _lastVisualPos,
                    left: (trackSize.width - widget.config.ballSize) / 2,
                    child: ball,
                  ),
                ],
              ),
            ),
    );
  }
}


