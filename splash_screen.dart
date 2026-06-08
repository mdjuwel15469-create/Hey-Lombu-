import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/todo_provider.dart';
import '../utils/theme.dart';
import 'home_screen.dart';
import 'dart:math';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _glowController;
  int _loadingStep = 0;
  final List<String> _bootMessages = [
    'Initializing core systems...',
    'Loading neural networks...',
    'Calibrating voice recognition...',
    'Syncing AI modules...',
    'Establishing secure connection...',
    'JARVIS AI is ready.',
  ];

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _runBootSequence();
  }

  Future<void> _runBootSequence() async {
    for (int i = 0; i < _bootMessages.length; i++) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) setState(() => _loadingStep = i);
    }
    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {
      // Load data
      await context.read<ChatProvider>().loadHistory();
      await context.read<NotesProvider>().loadNotes();
      await context.read<TodoProvider>().loadTodos();

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, a1, a2) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JarvisTheme.bgDark,
      body: Container(
        decoration: const BoxDecoration(gradient: JarvisGradients.bgGrad),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Rotating JARVIS ring
              AnimatedBuilder(
                animation: _rotationController,
                builder: (_, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer glow
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (_, __) => Container(
                          width: 200 + _pulseController.value * 20,
                          height: 200 + _pulseController.value * 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: JarvisTheme.neonBlue.withOpacity(
                                    0.2 + _pulseController.value * 0.2),
                                blurRadius: 60,
                                spreadRadius: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Rotating ring
                      Transform.rotate(
                        angle: _rotationController.value * 2 * pi,
                        child: CustomPaint(
                          painter: _RingPainter(),
                          size: const Size(180, 180),
                        ),
                      ),
                      // Counter-rotate ring
                      Transform.rotate(
                        angle: -_rotationController.value * 2 * pi * 0.7,
                        child: CustomPaint(
                          painter: _RingPainter(dashes: 8, color: JarvisTheme.neonCyan.withOpacity(0.6)),
                          size: const Size(150, 150),
                        ),
                      ),
                      // Center arc reactor
                      AnimatedBuilder(
                        animation: _glowController,
                        builder: (_, __) => Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: JarvisTheme.bgDark,
                            border: Border.all(
                              color: JarvisTheme.neonBlue.withOpacity(0.8),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: JarvisTheme.neonBlue.withOpacity(
                                    0.4 + _glowController.value * 0.4),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              'J',
                              style: TextStyle(
                                color: JarvisTheme.neonCyan,
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 48),

              // JARVIS title
              FadeInDown(
                child: const Text(
                  'JARVIS AI',
                  style: TextStyle(
                    color: JarvisTheme.neonCyan,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    shadows: [
                      Shadow(
                        color: JarvisTheme.neonBlue,
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: const Text(
                  'Just A Rather Very Intelligent System',
                  style: TextStyle(
                    color: JarvisTheme.textDim,
                    fontSize: 11,
                    letterSpacing: 2,
                  ),
                ),
              ),

              const SizedBox(height: 60),

              // Boot messages
              SizedBox(
                height: 100,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _loadingStep + 1 > 4 ? 4 : _loadingStep + 1,
                    (i) {
                      final msgIdx = (_loadingStep - ((_loadingStep + 1 > 4 ? 4 : _loadingStep + 1) - 1 - i));
                      if (msgIdx < 0 || msgIdx >= _bootMessages.length) return const SizedBox();
                      return FadeIn(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Text(
                            '> ${_bootMessages[msgIdx]}',
                            style: TextStyle(
                              color: i == (_loadingStep + 1 > 4 ? 3 : _loadingStep)
                                  ? JarvisTheme.neonCyan
                                  : JarvisTheme.textDim.withOpacity(0.5),
                              fontSize: 12,
                              fontFamily: 'monospace',
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Progress bar
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  value: (_loadingStep + 1) / _bootMessages.length,
                  backgroundColor: JarvisTheme.bgMid,
                  valueColor: const AlwaysStoppedAnimation<Color>(JarvisTheme.neonBlue),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final int dashes;
  final Color color;

  _RingPainter({
    this.dashes = 12,
    this.color = const Color(0xFF00B4D8),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final angleStep = (2 * pi) / (dashes * 2);

    for (int i = 0; i < dashes; i++) {
      final startAngle = i * 2 * angleStep;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        angleStep * 0.8,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
