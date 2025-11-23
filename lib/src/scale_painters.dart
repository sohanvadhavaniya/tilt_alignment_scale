import 'package:flutter/material.dart';

import 'scale_config.dart';

class HorizontalScalePainter extends CustomPainter {
  final AlignmentScaleConfig config;

  HorizontalScalePainter(this.config);

  @override
  void paint(Canvas canvas, Size size) {
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: config.lineOpacity)
      ..strokeWidth = 1.0;

    if (config.showTicks) {
      for (int i = 0; i <= config.tickDivisions; i++) {
        final double x = (size.width / config.tickDivisions) * i;
        final double markHeight = i == config.tickDivisions ~/ 2
            ? size.height * 0.6
            : size.height * 0.3;
        canvas.drawLine(
          Offset(x, (size.height - markHeight) / 2),
          Offset(x, (size.height + markHeight) / 2),
          tickPaint,
        );
      }
    }

    if (config.showCenterLine) {
      final centerPaint = Paint()
        ..color = Colors.white.withValues(alpha: 1.0)
        ..strokeWidth = 2.0;
      canvas.drawLine(
        Offset(size.width / 2, 5),
        Offset(size.width / 2, size.height - 5),
        centerPaint,
      );
    }

    if (config.showGuideLines && config.guideLineDegrees.isNotEmpty) {
      final guidePaint = Paint()
        ..color = Colors.white.withValues(alpha: config.lineOpacity)
        ..strokeWidth = 1.0;
      for (final double deg in config.guideLineDegrees) {
        final double norm = (deg / config.angleRangeDegrees).clamp(0.0, 1.0);
        final double dx = (size.width / 2) * norm;
        canvas.drawLine(
          Offset(size.width / 2 + dx, 10),
          Offset(size.width / 2 + dx, size.height - 10),
          guidePaint,
        );
        canvas.drawLine(
          Offset(size.width / 2 - dx, 10),
          Offset(size.width / 2 - dx, size.height - 10),
          guidePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant HorizontalScalePainter oldDelegate) {
    return oldDelegate.config != config;
  }
}

class VerticalScalePainter extends CustomPainter {
  final AlignmentScaleConfig config;

  VerticalScalePainter(this.config);

  @override
  void paint(Canvas canvas, Size size) {
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: config.lineOpacity)
      ..strokeWidth = 1.0;

    if (config.showTicks) {
      for (int i = 0; i <= config.tickDivisions; i++) {
        final double y = (size.height / config.tickDivisions) * i;
        final double markWidth = i == config.tickDivisions ~/ 2
            ? size.width * 0.6
            : size.width * 0.3;
        canvas.drawLine(
          Offset((size.width - markWidth) / 2, y),
          Offset((size.width + markWidth) / 2, y),
          tickPaint,
        );
      }
    }

    if (config.showCenterLine) {
      final centerPaint = Paint()
        ..color = Colors.white.withValues(alpha: 1.0)
        ..strokeWidth = 2.0;
      canvas.drawLine(
        Offset(5, size.height / 2),
        Offset(size.width - 5, size.height / 2),
        centerPaint,
      );
    }

    if (config.showGuideLines && config.guideLineDegrees.isNotEmpty) {
      final guidePaint = Paint()
        ..color = Colors.white.withValues(alpha: config.lineOpacity)
        ..strokeWidth = 1.0;
      for (final double deg in config.guideLineDegrees) {
        final double norm = (deg / config.angleRangeDegrees).clamp(0.0, 1.0);
        final double dy = (size.height / 2) * norm;
        canvas.drawLine(
          Offset(10, size.height / 2 + dy),
          Offset(size.width - 10, size.height / 2 + dy),
          guidePaint,
        );
        canvas.drawLine(
          Offset(10, size.height / 2 - dy),
          Offset(size.width - 10, size.height / 2 - dy),
          guidePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant VerticalScalePainter oldDelegate) {
    return oldDelegate.config != config;
  }
}


