import 'package:flutter/material.dart';
import 'dart:math';

class JarvisOrb extends StatefulWidget {
  const JarvisOrb({super.key});

  @override
  State<JarvisOrb> createState() => _JarvisOrbState();
}

class _JarvisOrbState extends State<JarvisOrb> with TickerProviderStateMixin {
  late AnimationController _rotateCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _innerCtrl;

  @override
  void initState() {
    super.initState();
    _rotateCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..repeat(reverse: true);
    _innerCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _rotateCtrl.dispose();
    _pulseCtrl.dispose();
    _innerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow pulse
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
              width: 200 + _pulseCtrl.value * 16,
              height: 200 + _pulseCtrl.value * 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00B4D8).withOpacity(0.15 + _pulseCtrl.value * 0.1),
                    blurRadius: 50,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
          ),

          // Rotating outer ring
          AnimatedBuilder(
            animation: _rotateCtrl,
            builder: (_, __) => Transform.rotate(
              angle: _rotateCtrl.value * 2 * pi,
              child: CustomPaint(
                painter: _OrbRingPainter(
                  color: const Color(0xFF00B4D8),
                  dashes: 16,
                  radius: 100,
                  strokeWidth: 1.5,
                ),
                size: const Size(200, 200),
              ),
            ),
          ),

          // Counter-rotating middle ring
          AnimatedBuilder(
            animation: _rotateCtrl,
            builder: (_, __) => Transform.rotate(
              angle: -_rotateCtrl.value * 2 * pi * 0.6,
              child: CustomPaint(
                painter: _OrbRingPainter(
                  color: const Color(0xFF00F5FF).withOpacity(0.7),
                  dashes: 8,
                  radius: 78,
                  strokeWidth: 1,
                ),
                size: const Size(156, 156),
              ),
            ),
          ),

          // Inner rotating ring
          AnimatedBuilder(
            animation: _innerCtrl,
            builder: (_, __) => Transform.rotate(
              angle: _innerCtrl.value * 2 * pi * 1.5,
              child: CustomPaint(
                painter: _OrbRingPainter(
                  color: const Color(0xFF7B2FBE).withOpacity(0.6),
                  dashes: 6,
                  radius: 56,
                  strokeWidth: 1,
                ),
                size: const Size(112, 112),
              ),
            ),
          ),

          // Center orb
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF00F5FF).withOpacity(0.3),
                    const Color(0xFF00B4D8).withOpacity(0.1),
                    const Color(0xFF000814),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFF00B4D8).withOpacity(0.8),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00B4D8).withOpacity(0.3 + _pulseCtrl.value * 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'J',
                  style: TextStyle(
                    color: Color(0xFF00F5FF),
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: Color(0xFF00B4D8), blurRadius: 15)],
                  ),
                ),
              ),
            ),
          ),

          // Scanning line
          AnimatedBuilder(
            animation: _rotateCtrl,
            builder: (_, __) => Transform.rotate(
              angle: _rotateCtrl.value * 2 * pi * 2,
              child: Container(
                width: 1.5,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF00F5FF).withOpacity(0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbRingPainter extends CustomPainter {
  final Color color;
  final int dashes;
  final double radius;
  final double strokeWidth;

  _OrbRingPainter({
    required this.color,
    required this.dashes,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final angleStep = (2 * pi) / (dashes * 2);

    for (int i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * 2 * angleStep,
        angleStep * 0.7,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
