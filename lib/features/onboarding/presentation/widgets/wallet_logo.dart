import 'dart:math';
import 'package:flutter/material.dart';

class WalletLogo extends StatefulWidget {
  final double size;
  final bool showText;

  const WalletLogo({
    super.key,
    this.size = 120.0,
    this.showText = false,
  });

  @override
  State<WalletLogo> createState() => _WalletLogoState();
}

class _WalletLogoState extends State<WalletLogo> with TickerProviderStateMixin {
  late AnimationController _walletController;
  late AnimationController _textController;
  
  // Wallet icon animations
  late Animation<double> _walletScale;
  late Animation<double> _walletOpacity;
  late Animation<double> _walletRotation;
  late Animation<double> _walletBounceY;

  // 'blinkit' text animations
  late Animation<double> _blinkitOpacity;
  late Animation<double> _blinkitSlide;

  // 'MONEY' text animations
  late Animation<double> _moneyOpacity;
  late Animation<double> _moneySlide;
  late Animation<double> _moneyLetterSpacing;

  @override
  void initState() {
    super.initState();
    _walletController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    // 1. Wallet Icon entry animation: t = 0ms to t = 900ms
    _walletScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _walletController,
        curve: const Interval(0.0, 0.90, curve: Curves.easeOut),
      ),
    );
    _walletOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _walletController,
        curve: const Interval(0.0, 0.60, curve: Curves.easeIn),
      ),
    );
    // Subtle physical bounce downward completes around 900ms
    _walletBounceY = Tween<double>(begin: -60.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _walletController,
        curve: const Interval(0.0, 1.0, curve: Curves.bounceOut),
      ),
    );
    // Dynamic angle adjustment: subtle tilt into final rotated position
    _walletRotation = Tween<double>(begin: -12 * pi / 180, end: 0.0).animate(
      CurvedAnimation(
        parent: _walletController,
        curve: const Interval(0.0, 0.90, curve: Curves.easeOutCubic),
      ),
    );

    // 2. 'blinkit' text entry animation: t = 0ms to t = 550ms of text controller
    _blinkitOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.0, 0.50, curve: Curves.easeOut),
      ),
    );
    _blinkitSlide = Tween<double>(begin: 18.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.0, 0.50, curve: Curves.easeOutCubic),
      ),
    );

    // 3. 'MONEY' text entry animation: t = 440ms to t = 990ms of text controller
    _moneyOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.40, 0.90, curve: Curves.easeOut),
      ),
    );
    _moneySlide = Tween<double>(begin: 24.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.40, 0.90, curve: Curves.easeOutCubic),
      ),
    );
    // Letter spacing collapses from spread out to dense/compact
    _moneyLetterSpacing = Tween<double>(begin: 16.0, end: 8.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.40, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    // Play wallet icon landing bounce immediately on mount
    _walletController.forward();

    // If showText is already active, play text animations immediately
    if (widget.showText) {
      _textController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant WalletLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showText && !oldWidget.showText) {
      _textController.forward();
    } else if (!widget.showText && oldWidget.showText) {
      _textController.reverse();
    }
  }

  @override
  void dispose() {
    _walletController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 3D styled Wallet icon with entry animations (bounce, scale, rotate, fade)
        AnimatedBuilder(
          animation: _walletController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0.0, _walletBounceY.value),
              child: Transform.scale(
                scale: _walletScale.value,
                child: Opacity(
                  opacity: _walletOpacity.value,
                  child: Transform.rotate(
                    angle: _walletRotation.value,
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: SizedBox(
            width: widget.size,
            height: widget.size * 0.75,
            child: CustomPaint(
              size: Size(widget.size, widget.size * 0.75),
              painter: _WalletPainter(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Logo Text: "blinkit" (fades and slides up)
        AnimatedBuilder(
          animation: _textController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0.0, _blinkitSlide.value),
              child: Opacity(
                opacity: _blinkitOpacity.value,
                child: child,
              ),
            );
          },
          child: const Text(
            'blinkit',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.1,
            ),
          ),
        ),
        
        // Logo Text: "MONEY" (fades, slides up, and letter spacing adjusts)
        AnimatedBuilder(
          animation: _textController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0.0, _moneySlide.value),
              child: Opacity(
                opacity: _moneyOpacity.value,
                child: Text(
                  'MONEY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 55,
                    fontWeight: FontWeight.w900,
                    letterSpacing: _moneyLetterSpacing.value,
                    height: 1.1,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WalletPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Center and rotate the canvas to give a 3D-angled look
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(-15 * pi / 180); // Rotate 15 degrees counter-clockwise

    final double walletW = w * 0.75;
    final double walletH = h * 0.75;

    // Draw shadow
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: const Offset(4, 8),
          width: walletW,
          height: walletH,
        ),
        const Radius.circular(16),
      ),
      shadowPaint,
    );

    // 1. Back flap (Darker Olive Green)
    final Paint backPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF2C5E0E),
          Color(0xFF1E3F0A),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(-walletW / 2, -walletH / 2, walletW, walletH))
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: const Offset(-2, -4),
          width: walletW - 4,
          height: walletH - 4,
        ),
        const Radius.circular(16),
      ),
      backPaint,
    );

    // 2. Wallet Card Insert (Golden yellow peak)
    final Paint cardPaint = Paint()
      ..color = const Color(0xFFFBC02D)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: const Offset(8, -12),
          width: walletW * 0.6,
          height: walletH * 0.4,
        ),
        const Radius.circular(8),
      ),
      cardPaint,
    );

    // 3. Front Flap (Vibrant Lime/Olive Green to Golden Gradient)
    final Paint frontPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF8BC34A), // Lime green
          Color(0xFFC0CA33), // Olive yellow-green
          Color(0xFFFBC02D), // Gold yellow
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(-walletW / 2, -walletH / 2 + 4, walletW, walletH))
      ..style = PaintingStyle.fill;

    final RRect frontRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: const Offset(2, 4),
        width: walletW,
        height: walletH,
      ),
      const Radius.circular(18),
    );
    canvas.drawRRect(frontRect, frontPaint);

    // Front pocket flap fold line
    final Paint linePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final Path foldPath = Path()
      ..moveTo(-walletW / 2 + 2, -walletH / 2 + 18)
      ..quadraticBezierTo(
        -walletW * 0.1,
        -walletH * 0.1,
        walletW / 2 + 2,
        -walletH / 2 + 10,
      );
    canvas.drawPath(foldPath, linePaint);

    // 4. White Rupee Symbol (₹) in the center
    final TextPainter textPainter = TextPainter(
      text: const TextSpan(
        text: '₹',
        style: TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2 + 2, -textPainter.height / 2 + 4),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
