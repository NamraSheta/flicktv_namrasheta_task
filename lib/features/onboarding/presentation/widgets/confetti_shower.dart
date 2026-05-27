import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';

enum ConfettiShape {
  rectangle,
  circle,
  strip,
}

class ConfettiParticle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  double rotation;
  double rotationSpeed;
  double wobble;
  double wobbleSpeed;
  Color color;
  ConfettiShape shape;

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.wobble,
    required this.wobbleSpeed,
    required this.color,
    required this.shape,
  });

  void update(double dt, double width, double height) {
    // Apply gravity
    vy += 9.8 * 28.0 * dt; // Gravity scale to pull particles down
    
    // Terminal velocity
    if (vy > 450.0) vy = 450.0;

    // Apply horizontal drag (wind resistance) to slow blast drift gradually
    vx *= 0.94;

    // Update coordinates
    y += vy * dt;
    x += (vx + sin(wobble) * 35.0) * dt;

    // Update rotation & wobble
    rotation += rotationSpeed * dt;
    wobble += wobbleSpeed * dt;
  }
}

class ConfettiShower extends StatefulWidget {
  final bool isEnabled;

  const ConfettiShower({
    super.key,
    required this.isEnabled,
  });

  @override
  State<ConfettiShower> createState() => _ConfettiShowerState();
}

class _ConfettiShowerState extends State<ConfettiShower> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<ConfettiParticle> _particles = [];
  final Random _random = Random();
  DateTime? _lastTick;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    _controller.addListener(_onTick);
    
    if (widget.isEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final size = MediaQuery.of(context).size;
          _initializeParticles(size.width, size.height);
          _controller.repeat();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiShower oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isEnabled && !oldWidget.isEnabled) {
      final size = MediaQuery.of(context).size;
      _initializeParticles(size.width, size.height);
      _controller.repeat();
    } else if (!widget.isEnabled && oldWidget.isEnabled) {
      _controller.stop();
      _particles.clear();
    }
  }

  void _initializeParticles(double width, double height) {
    _particles.clear();
    _lastTick = DateTime.now();

    // Spawn 70 particles: 35 from the left edge, 35 from the right edge
    for (int i = 0; i < 30; i++) {
      final bool isLeft = i % 2 == 0;
      
      // X start: left side starts around 0, right side starts around width
      final double startX = isLeft 
          ? -20.0 + _random.nextDouble() * 20.0 
          : width + 20.0 - _random.nextDouble() * 20.0;
      
      // Y start: upper-mid portion of the screen, e.g. 20% to 45% of height
      final double startY = height * 0.2 + _random.nextDouble() * (height * 0.25);
      
      // Horizontal blast speed: left shoots right (positive), right shoots left (negative)
      final double vx = isLeft 
          ? _random.nextDouble() * 300.0 + 200.0  // 200 to 500
          : -(_random.nextDouble() * 300.0 + 200.0); // -500 to -200
      
      // Vertical blast speed: shoot upwards (negative Y velocity) to create an arching effect
      final double vy = -(_random.nextDouble() * 250.0 + 150.0); // -150 to -400

      _particles.add(
        ConfettiParticle(
          x: startX,
          y: startY,
          vx: vx,
          vy: vy,
          size: _random.nextDouble() * 3.0 + 6.0,
          rotation: _random.nextDouble() * pi * 2,
          rotationSpeed: (_random.nextDouble() - 0.5) * 10.0,
          wobble: _random.nextDouble() * pi * 2,
          wobbleSpeed: _random.nextDouble() * 7.0 + 3.0,
          color: AppColors.confettiColors[_random.nextInt(AppColors.confettiColors.length)],
          shape: ConfettiShape.values[_random.nextInt(ConfettiShape.values.length)],
        ),
      );
    }
  }

  void _onTick() {
    if (!mounted || _particles.isEmpty) return;

    final now = DateTime.now();
    if (_lastTick == null) {
      _lastTick = now;
      return;
    }

    final double dt = now.difference(_lastTick!).inMicroseconds / 1000000.0;
    _lastTick = now;

    // Use media query size or default layout size
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;

    setState(() {
      for (final particle in _particles) {
        // Wrap X coordinate if it drifts off screen edges
        if (particle.x < -25.0) particle.x = width + 25.0;
        if (particle.x > width + 25.0) particle.x = -25.0;

        particle.update(dt, width, height);
      }
      
      // Filter out particles that fall below the screen
      _particles.removeWhere((p) => p.y > height + 20);
    });

    if (_particles.isEmpty) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isEnabled || _particles.isEmpty) {
      return const SizedBox.shrink();
    }

    return CustomPaint(
      size: Size.infinite,
      painter: _ConfettiPainter(particles: _particles),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;

  _ConfettiPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;

    for (final particle in particles) {
      paint.color = particle.color;

      canvas.save();
      // Translate to particle center
      canvas.translate(particle.x, particle.y);
      canvas.rotate(particle.rotation);

      // Scale to simulate depth or tumbling
      final double scaleX = sin(particle.wobble);
      canvas.scale(scaleX, 1.0);

      final double r = particle.size;

      switch (particle.shape) {
        case ConfettiShape.rectangle:
          canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: r * 1.5, height: r * 0.8),
            paint,
          );
          break;
        case ConfettiShape.circle:
          canvas.drawCircle(Offset.zero, r * 0.6, paint);
          break;
        case ConfettiShape.strip:
          // Slightly curved thin strip
          final Path path = Path()
            ..moveTo(-r, -r * 0.3)
            ..quadraticBezierTo(0, -r * 0.6, r, -r * 0.3)
            ..lineTo(r, r * 0.3)
            ..quadraticBezierTo(0, r * 0.6, -r, r * 0.3)
            ..close();
          canvas.drawPath(path, paint);
          break;
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
