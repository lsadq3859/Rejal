import 'dart:math' as math;

import 'package:flutter/material.dart';

/// زخرفة نجمية خفيفة خلف بطاقة البطل (مستوحاة من الزخرفة الإسلامية)
class StarOrnamentPainter extends CustomPainter {
  final List<Color> palette;

  StarOrnamentPainter({List<Color>? palette})
      : palette = palette ??
            const [
              Color(0x226E8B7A),
              Color(0x1FC67B54),
              Color(0x1A8B7344),
            ];

  static final _stars = <Offset, double>{
    Offset(0.06, 0.18): 9,
    Offset(0.30, 0.08): 6,
    Offset(0.55, 0.24): 7,
    Offset(0.90, 0.10): 10,
    Offset(0.95, 0.58): 7,
    Offset(0.72, 0.88): 8,
    Offset(0.35, 0.93): 6,
    Offset(0.07, 0.76): 9,
    Offset(0.52, 0.60): 5,
    Offset(0.22, 0.46): 5,
  };

  @override
  void paint(Canvas canvas, Size size) {
    var i = 0;
    _stars.forEach((offset, radius) {
      final paint = Paint()
        ..color = palette[i % palette.length]
        ..style = PaintingStyle.fill;
      _drawStar(
        canvas,
        Offset(offset.dx * size.width, offset.dy * size.height),
        radius,
        paint,
      );
      i++;
    });

    // أقواس زخرفية في الزاويتين
    final arcPaint = Paint()
      ..color = const Color(0x1F6E8B7A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width - 34, 34), radius: 48),
      0,
      math.pi * 1.5,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(34, size.height - 34), radius: 48),
      math.pi * 0.5,
      math.pi * 1.5,
      false,
      arcPaint,
    );
  }

  /// نجمة ثمانية: مربعان متقاطعان (نقاط على دائرتين)
  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final radius = i.isEven ? r : r * 0.45;
      final x = c.dx + radius * math.cos(angle);
      final y = c.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant StarOrnamentPainter oldDelegate) => false;
}
