import 'package:flutter/material.dart';

/// Describes a color zone based on an absolute angle threshold in degrees.
/// When the computed angle magnitude crosses [minAbsDegrees] (<= angle < next),
/// the [ballColor] is used.
class AngleColorZone {
  final double minAbsDegrees;
  final Color ballColor;

  const AngleColorZone({
    required this.minAbsDegrees,
    required this.ballColor,
  });
}

/// Configuration for the scale UI and behavior.
class AlignmentScaleConfig {
  /// Choose the axis of the scale.
  final Axis axis;

  /// Diameter of the ball in logical pixels.
  final double ballSize;

  /// Default ball color when not matching any [angleColorZones].
  final Color defaultBallColor;

  /// Optional zones that change the ball color when thresholds are crossed.
  /// Zones should be provided in ascending [minAbsDegrees].
  final List<AngleColorZone> angleColorZones;

  /// Maximum absolute angle in degrees for mapping to the scale extremes.
  /// Values beyond this are clamped. Typical values: 45..90.
  final double angleRangeDegrees;

  /// Whether to draw tick marks on the scale.
  final bool showTicks;

  /// Number of tick divisions (including ends). For horizontal: vertical marks;
  /// for vertical: horizontal marks.
  final int tickDivisions;

  /// Whether to draw the center reference line.
  final bool showCenterLine;

  /// Whether to draw guide lines at the provided [guideLineDegrees].
  final bool showGuideLines;

  /// Absolute degrees at which to draw guide lines (e.g., [15, 35]).
  /// Lines are drawn symmetrically (+/-) from the center according to axis.
  final List<double> guideLineDegrees;

  /// Visual size for the scale track.
  final Size scaleSize;

  /// Background color of the scale track.
  final Color scaleBackgroundColor;

  /// Border radius of the track container.
  final double scaleBorderRadius;

  /// Opacity of tick/line paints (0..1).
  final double lineOpacity;

  /// Low-pass smoothing factor for ball movement (0..1). Lower = smoother/slower.
  final double smoothingFactor;

  const AlignmentScaleConfig({
    this.axis = Axis.horizontal,
    this.ballSize = 24.0,
    this.defaultBallColor = Colors.blue,
    this.angleColorZones = const <AngleColorZone>[],
    this.angleRangeDegrees = 60.0,
    this.showTicks = true,
    this.tickDivisions = 10,
    this.showCenterLine = true,
    this.showGuideLines = true,
    this.guideLineDegrees = const <double>[15, 35],
    this.scaleSize = const Size(340, 80),
    this.scaleBackgroundColor = const Color(0x88000000),
    this.scaleBorderRadius = 40.0,
    this.lineOpacity = 0.7,
    this.smoothingFactor = 0.2,
  })  : assert(tickDivisions >= 2),
        assert(angleRangeDegrees > 0),
        assert(smoothingFactor > 0 && smoothingFactor <= 1);
}


