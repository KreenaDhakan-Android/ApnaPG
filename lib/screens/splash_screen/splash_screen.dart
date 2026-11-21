import 'dart:async';
import 'dart:math' as math;

// import 'package:apna_pg/screens/warden/warden_login_screen/warden_login_screen.dart';
import 'package:apna_pg/screens/dashboard_screen/dashboard_screen.dart';
import 'package:apna_pg/screens/login_screen/login_screen.dart';
import 'package:apna_pg/screens/resident/resident_login_screen/resident_login_screen.dart';
import 'package:apna_pg/screens/warden/warden_login_screen/warden_login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:apna_pg/screens/resident/resident_login_screen/resident_login_screen.dart';
// import 'package:apna_pg/screens/login_screen/login_screen.dart';
import 'package:apna_pg/screens/role_selection_screen/role_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  int selectedDot = 0;
  Timer? dotTimer;
  Timer? navigationTimer;

  late final AnimationController _controller;
  late final AnimationController _waveController;
  late final AnimationController _pulseController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoSlide;
  late final Animation<double> _dotsFade;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF06498E),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    // Logo entrance animation.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(
      begin: 0.82,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.0,
          0.65,
          curve: Curves.easeOutBack,
        ),
      ),
    );

    _logoSlide = Tween<double>(
      begin: 28,
      end: 0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.0,
          0.65,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _dotsFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.4,
        0.8,
        curve: Curves.easeIn,
      ),
    );

    _footerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.55,
        1.0,
        curve: Curves.easeIn,
      ),
    );

    // Smooth flowing blue waves.
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();

    // Gentle breathing glow behind the logo.
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    // Loading dots.
    dotTimer = Timer.periodic(
      const Duration(milliseconds: 450),
          (timer) {
        if (!mounted) return;

        setState(() {
          selectedDot = (selectedDot + 1) % 3;
        });
      },
    );

    // Navigate to LoginScreen after 2 seconds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigationTimer = Timer(
        const Duration(seconds: 2),
            () {
          if (!mounted) return;

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const RoleSelectionScreen(),
            ),
          );
        },
      );
    });
  }

  @override
  void dispose() {
    dotTimer?.cancel();
    navigationTimer?.cancel();

    _controller.dispose();
    _waveController.dispose();
    _pulseController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final double width = screenSize.width;
    final double height = screenSize.height;

    // Responsive sizing for different screen sizes.
    final double logoSize = math.min(width * 0.66, 290.0);
    final double waveHeight = height * 0.22;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9FF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // -----------------------------------------------------
          // BACKGROUND GRADIENT
          // -----------------------------------------------------
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFF5FAFF),
                  Color(0xFFE6F3FF),
                ],
                stops: [0.0, 0.52, 1.0],
              ),
            ),
          ),

          // -----------------------------------------------------
          // SOFT TOP BLUE WAVE
          // -----------------------------------------------------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: height * 0.14,
              child: const CustomPaint(
                painter: TopWavePainter(),
              ),
            ),
          ),

          // -----------------------------------------------------
          // BACKGROUND DECORATIVE CIRCLES
          // -----------------------------------------------------
          Positioned(
            top: height * 0.20,
            right: -width * 0.24,
            child: _softCircle(
              width * 0.48,
              const Color(0xFFB8DEFF),
              0.32,
            ),
          ),

          Positioned(
            top: height * 0.25,
            right: width * 0.055,
            child: _softCircle(
              width * 0.09,
              const Color(0xFF64B5F6),
              0.16,
            ),
          ),

          Positioned(
            bottom: waveHeight + height * 0.04,
            left: -width * 0.20,
            child: _softCircle(
              width * 0.38,
              const Color(0xFF9FD1FF),
              0.28,
            ),
          ),

          Positioned(
            bottom: waveHeight + height * 0.17,
            right: width * 0.14,
            child: const _Sparkle(
              size: 15,
              color: Color(0xFF56A8EE),
            ),
          ),

          Positioned(
            top: height * 0.31,
            left: width * 0.12,
            child: const _Sparkle(
              size: 11,
              color: Color(0xFF85C5FA),
            ),
          ),

          // -----------------------------------------------------
          // CENTER LOGO AND LOADING INDICATOR
          // -----------------------------------------------------
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    const Spacer(flex: 5),

                    // Animated logo and glow.
                    FadeTransition(
                      opacity: _logoFade,
                      child: AnimatedBuilder(
                        animation: _logoSlide,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(
                              0,
                              _logoSlide.value,
                            ),
                            child: child,
                          );
                        },
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: SizedBox(
                            width: logoSize * 1.3,
                            height: logoSize * 1.3,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Outer soft glow.
                                AnimatedBuilder(
                                  animation: _pulseController,
                                  builder: (context, child) {
                                    final double t =
                                    Curves.easeInOut.transform(
                                      _pulseController.value,
                                    );

                                    return Transform.scale(
                                      scale: 0.90 + (0.13 * t),
                                      child: Container(
                                        width: logoSize * 1.28,
                                        height: logoSize * 1.28,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              const Color(0xFF168BEB)
                                                  .withValues(
                                                alpha: 0.14 +
                                                    (0.07 * t),
                                              ),
                                              const Color(0xFF168BEB)
                                                  .withValues(
                                                alpha: 0.07,
                                              ),
                                              const Color(0xFF168BEB)
                                                  .withValues(
                                                alpha: 0.0,
                                              ),
                                            ],
                                            stops: const [
                                              0.0,
                                              0.55,
                                              1.0,
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                // Thin decorative ring.
                                Container(
                                  width: logoSize * 1.10,
                                  height: logoSize * 1.10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF168BEB)
                                          .withValues(alpha: 0.07),
                                      width: 1.2,
                                    ),
                                  ),
                                ),

                                // Existing ApnaPG logo.
                                Image.asset(
                                  'assets/images/app_logo.png',
                                  width: logoSize,
                                  height: logoSize,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.012),

                    // Animated loading dots.
                    FadeTransition(
                      opacity: _dotsFade,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          3,
                              (index) {
                            final bool isSelected =
                                selectedDot == index;

                            return AnimatedContainer(
                              duration: const Duration(
                                milliseconds: 300,
                              ),
                              curve: Curves.easeInOut,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              width: isSelected ? 26 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.circular(20),
                                color: isSelected
                                    ? const Color(0xFF0875D1)
                                    : const Color(0xFFA8D9FF),
                                boxShadow: isSelected
                                    ? [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF0875D1,
                                    ).withValues(alpha: 0.24),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ]
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const Spacer(flex: 5),

                    // Reserve space for the bottom waves.
                    SizedBox(height: waveHeight),
                  ],
                );
              },
            ),
          ),

          // -----------------------------------------------------
          // ANIMATED BOTTOM WAVES
          // -----------------------------------------------------
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: waveHeight,
              child: CustomPaint(
                painter: BottomWavePainter(
                  animation: _waveController,
                ),
              ),
            ),
          ),

          // -----------------------------------------------------
          // FOOTER
          // -----------------------------------------------------
          Positioned(
            bottom: 0,
            left: 12,
            right: 12,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(
                  bottom: 12,
                  top: 8,
                ),
                child: FadeTransition(
                  opacity: _footerFade,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          _FooterLabel(text: 'Manage'),
                          SizedBox(width: 13),
                          _FooterDot(),
                          SizedBox(width: 13),
                          _FooterLabel(text: 'Connect'),
                          SizedBox(width: 13),
                          _FooterDot(),
                          SizedBox(width: 13),
                          _FooterLabel(text: 'Grow'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _softCircle(
      double size,
      Color color,
      double alpha,
      ) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: alpha),
      ),
    );
  }
}

// -------------------------------------------------------------
// FOOTER LABEL
// -------------------------------------------------------------

class _FooterLabel extends StatelessWidget {
  final String text;

  const _FooterLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
      ),
    );
  }
}

class _FooterDot extends StatelessWidget {
  const _FooterDot();

  @override
  Widget build(BuildContext context) {
    return const Text(
      '•',
      style: TextStyle(
        color: Color(0xFFB8E5FF),
        fontSize: 19,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// -------------------------------------------------------------
// DECORATIVE SPARKLE
// -------------------------------------------------------------

class _Sparkle extends StatelessWidget {
  final double size;
  final Color color;

  const _Sparkle({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_awesome_rounded,
      size: size,
      color: color,
    );
  }
}

// -------------------------------------------------------------
// TOP WAVE PAINTER
// -------------------------------------------------------------

class TopWavePainter extends CustomPainter {
  const TopWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Soft light-blue layer.
    final lightPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.35)
      ..cubicTo(
        w * 0.72,
        h * 0.20,
        w * 0.40,
        h * 0.95,
        0,
        h * 0.70,
      )
      ..close();

    canvas.drawPath(
      lightPath,
      Paint()
        ..color = const Color(0xFF9AD6FF)
            .withValues(alpha: 0.48),
    );

    // Deep-blue accent layer.
    final darkPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.80, 0)
      ..cubicTo(
        w * 0.60,
        h * 0.30,
        w * 0.32,
        h * 0.80,
        0,
        h * 0.50,
      )
      ..close();

    final darkPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF043F84),
          Color(0xFF0756AC),
          Color(0xFF168BE0),
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, w, h),
      );

    canvas.drawPath(darkPath, darkPaint);
  }

  @override
  bool shouldRepaint(covariant TopWavePainter oldDelegate) {
    return false;
  }
}

// -------------------------------------------------------------
// ANIMATED BOTTOM WAVE PAINTER
// -------------------------------------------------------------

class BottomWavePainter extends CustomPainter {
  final Animation<double> animation;

  BottomWavePainter({
    required this.animation,
  }) : super(repaint: animation);

  Path _wavePath(
      Size size, {
        required double baseline,
        required double amplitude,
        required double frequency,
        required double phase,
      }) {
    final double w = size.width;
    final double h = size.height;

    final path = Path()..moveTo(0, h);

    for (double x = 0; x <= w; x += 4) {
      final double y = h * baseline +
          amplitude *
              math.sin(
                (x / w) * frequency * 2 * math.pi + phase,
              );

      path.lineTo(x, y);
    }

    path
      ..lineTo(w, h)
      ..close();

    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final double t = animation.value * 2 * math.pi;

    // Back wave.
    canvas.drawPath(
      _wavePath(
        size,
        baseline: 0.30,
        amplitude: h * 0.07,
        frequency: 1.0,
        phase: t,
      ),
      Paint()
        ..color = const Color(0xFF9AD6FF)
            .withValues(alpha: 0.80),
    );

    // Middle wave.
    canvas.drawPath(
      _wavePath(
        size,
        baseline: 0.44,
        amplitude: h * 0.07,
        frequency: 1.3,
        phase: -t + 1.2,
      ),
      Paint()..color = const Color(0xFF0D9AF4),
    );

    // Front wave with a deep-blue gradient.
    final frontPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0875D1),
          Color(0xFF0756AC),
          Color(0xFF06498E),
          Color(0xFF043F84),
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, w, h),
      );

    canvas.drawPath(
      _wavePath(
        size,
        baseline: 0.58,
        amplitude: h * 0.06,
        frequency: 0.9,
        phase: t + 2.4,
      ),
      frontPaint,
    );
  }

  @override
  bool shouldRepaint(covariant BottomWavePainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}
