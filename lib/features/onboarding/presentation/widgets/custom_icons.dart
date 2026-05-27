import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/entities/feature_entity.dart';

class OnboardingIcon extends StatelessWidget {
  final FeatureIconType type;
  final double size;

  const OnboardingIcon({
    super.key,
    required this.type,
    this.size = 56.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF131313),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF262626),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(8.0),
      child: CustomPaint(
        size: Size(size - 16, size - 16),
        painter: _IconPainter(type: type),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  final FeatureIconType type;

  _IconPainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Common phone layout bounds (centered, slightly smaller than container)
    final double phoneW = w * 0.55;
    final double phoneH = h * 0.85;
    final double phoneX = (w - phoneW) / 2;
    final double phoneY = (h - phoneH) / 2;

    final Paint phonePaint = Paint()
      ..color = const Color(0xFF282828)
      ..style = PaintingStyle.fill;

    final Paint phoneBorderPaint = Paint()
      ..color = const Color(0xFFFFD54F) // Yellow/gold accent for phone frame
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw background phone screen
    final RRect phoneRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(phoneX, phoneY, phoneW, phoneH),
      const Radius.circular(6.0),
    );
    canvas.drawRRect(phoneRect, phonePaint);
    canvas.drawRRect(phoneRect, phoneBorderPaint);

    // Draw notch/speaker at the top
    final Paint notchPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.42, phoneY + 2, w * 0.16, 2),
        const Radius.circular(1.0),
      ),
      notchPaint,
    );

    // Paint for internal graphics
    final Paint contentPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8;

    switch (type) {
      case FeatureIconType.singleTap:
        _drawSingleTap(canvas, w, h, contentPaint);
        break;
      case FeatureIconType.zeroFailures:
        _drawZeroFailures(canvas, w, h, contentPaint);
        break;
      case FeatureIconType.realTimeRefunds:
        _drawRealTimeRefunds(canvas, w, h, contentPaint);
        break;
    }
  }

  void _drawSingleTap(Canvas canvas, double w, double h, Paint paint) {
    // Draw waves emanating from tap point
    final double tapX = w * 0.65;
    final double tapY = h * 0.45;
    
    final Paint wavePaint = Paint()
      ..color = const Color(0x80FFD54F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(Offset(tapX, tapY), 4, wavePaint);
    canvas.drawCircle(Offset(tapX, tapY), 8, wavePaint..color = const Color(0x30FFD54F));

    // Draw Hand / Finger tapping the screen
    final Path handPath = Path();
    // Start index finger
    handPath.moveTo(tapX, tapY + 2);
    handPath.lineTo(tapX - 3, tapY + 8);
    // Knuckles and other fingers
    handPath.lineTo(tapX - 7, tapY + 11);
    handPath.lineTo(tapX - 7, tapY + 15);
    // Palm
    handPath.lineTo(tapX - 2, tapY + 18);
    handPath.lineTo(tapX + 4, tapY + 18);
    handPath.lineTo(tapX + 6, tapY + 13);
    // Thumb
    handPath.lineTo(tapX + 5, tapY + 9);
    handPath.lineTo(tapX + 1, tapY + 9);
    // Back to index finger base
    handPath.lineTo(tapX - 1, tapY + 8);
    handPath.close();

    final Paint handPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final Paint handBorder = Paint()
      ..color = const Color(0xFF131313)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawPath(handPath, handPaint);
    canvas.drawPath(handPath, handBorder);
  }

  void _drawZeroFailures(Canvas canvas, double w, double h, Paint paint) {
    // Draw contactless/wifi waves inside phone
    final double cx = w * 0.5;
    final double cy = h * 0.45;

    final Paint wavePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8;

    // Concentric wifi waves pointing upwards
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + 4), width: 16, height: 16),
      -pi * 0.75,
      pi * 0.5,
      false,
      wavePaint,
    );

    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + 4), width: 26, height: 26),
      -pi * 0.75,
      pi * 0.5,
      false,
      wavePaint,
    );

    // Mini green/yellow checkmark for zero failures at bottom right of screen
    final Paint checkPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;

    final Path checkPath = Path()
      ..moveTo(w * 0.55, h * 0.65)
      ..lineTo(w * 0.60, h * 0.70)
      ..lineTo(w * 0.72, h * 0.55);

    canvas.drawPath(checkPath, checkPaint);
  }

  void _drawRealTimeRefunds(Canvas canvas, double w, double h, Paint paint) {
    // Draw return/refund arrow loop
    final double cx = w * 0.5;
    final double cy = h * 0.45;
    final double r = 7.0;

    final Paint arrowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8;

    // Draw circular path with a gap
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: r * 2),
      -pi * 0.5, // Start top
      pi * 1.5,  // Three quarter circle
      false,
      arrowPaint,
    );

    // Draw arrow head on the end
    final double arrowEndX = cx;
    final double arrowEndY = cy - r;

    final Path head = Path()
      ..moveTo(arrowEndX - 3, arrowEndY - 3)
      ..lineTo(arrowEndX, arrowEndY)
      ..lineTo(arrowEndX - 3, arrowEndY + 3);

    canvas.drawPath(head, arrowPaint);

    // Draw a small rupee symbol in the center or a dollar symbol to represent cash refund
    final TextPainter textPainter = TextPainter(
      text: const TextSpan(
        text: '₹',
        style: TextStyle(
          color: Color(0xFFFFD54F),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _IconPainter oldDelegate) => false;
}
