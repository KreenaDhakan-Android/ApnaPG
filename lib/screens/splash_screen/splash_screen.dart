
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:apna_pg/screens/login_screen/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int selectedDot = 0;
  Timer? dotTimer;
  Timer? navigationTimer;

  @override
  void initState() {
    super.initState();

    // Blue status bar theme
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF06498E),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    // Loading dot animation
    dotTimer = Timer.periodic(
      const Duration(milliseconds: 500),
          (timer) {
        if (!mounted) return;

        setState(() {
          selectedDot = (selectedDot + 1) % 3;
        });
      },
    );

    // Navigate to login screen after 2 seconds
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigationTimer = Timer(
        const Duration(seconds: 2),
            () {
          if (!mounted) return;

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const LoginScreen(),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);

    final double width = screenSize.width;
    final double height = screenSize.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FCFF),
      body: Stack(
        children: [
          // =====================================================
          // SOFT BACKGROUND GRADIENT
          // =====================================================
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF8FCFF),
                  Color(0xFFFFFFFF),
                  Color(0xFFEAF6FF),
                ],
              ),
            ),
          ),

          // =====================================================
          // TOP BLUE WAVES
          // =====================================================
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: height * 0.18,
              child: CustomPaint(
                painter: TopWavePainter(),
              ),
            ),
          ),

          // =====================================================
          // BACKGROUND DECORATIVE CIRCLES
          // =====================================================
          Positioned(
            top: height * 0.10,
            right: -55,
            child: Container(
              width: 145,
              height: 145,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD9EEFF)
                    .withValues(alpha: 0.65),
              ),
            ),
          ),

          Positioned(
            top: height * 0.35,
            left: -65,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE3F3FF)
                    .withValues(alpha: 0.65),
              ),
            ),
          ),

          Positioned(
            bottom: height * 0.30,
            right: -35,
            child: Container(
              width: 95,
              height: 95,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFDCEFFF)
                    .withValues(alpha: 0.65),
              ),
            ),
          ),

          // =====================================================
          // CENTER APNAPG LOGO
          // =====================================================
          Positioned(
            left: 0,
            right: 0,
            top: height * 0.265,
            child: Center(
              child: Image.asset(
                'assets/images/app_logo.png',
                width: width * 0.72,
                height: width * 0.72,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // =====================================================
          // ANIMATED BLUE LOADING DOTS
          // =====================================================
          Positioned(
            left: 0,
            right: 0,
            top: height * 0.585,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                    (index) {
                  final bool isSelected = selectedDot == index;

                  return AnimatedContainer(
                    duration: const Duration(
                      milliseconds: 250,
                    ),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 9,
                    ),
                    width: isSelected ? 16 : 12,
                    height: isSelected ? 16 : 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? const Color(0xFF009DFF)
                          : index == 0
                          ? const Color(0xFF0756AC)
                          : const Color(0xFF8CCFFF),
                      boxShadow: isSelected
                          ? [
                        BoxShadow(
                          color: const Color(0xFF009DFF)
                              .withValues(alpha: 0.25),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ]
                          : [],
                    ),
                  );
                },
              ),
            ),
          ),

          // =====================================================
          // BOTTOM PG BUILDING + BLUE WAVES
          // =====================================================
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: height * 0.42,
              child: CustomPaint(
                painter: BottomWavePainter(),
              ),
            ),
          ),

          // =====================================================
          // FOOTER
          // =====================================================
          Positioned(
            bottom: 35,
            left: 12,
            right: 12,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Manage',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),

                    SizedBox(width: 16),

                    Text(
                      '•',
                      style: TextStyle(
                        color: Color(0xFF16A8FF),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(width: 16),

                    Text(
                      'Connect',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),

                    SizedBox(width: 16),

                    Text(
                      '•',
                      style: TextStyle(
                        color: Color(0xFF16A8FF),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(width: 16),

                    Text(
                      'Grow',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// TOP WAVE PAINTER
// =============================================================

class TopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Light blue outer wave
    final lightPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.30)
      ..cubicTo(
        w * 0.70,
        h * 0.22,
        w * 0.42,
        h * 0.90,
        0,
        h,
      )
      ..close();

    canvas.drawPath(
      lightPath,
      Paint()
        ..color = const Color(0xFF19A8FF),
    );

    // Main dark blue wave
    final darkPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.87, 0)
      ..cubicTo(
        w * 0.66,
        h * 0.35,
        w * 0.35,
        h * 0.95,
        0,
        h * 0.84,
      )
      ..close();

    final darkPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF043F84),
          Color(0xFF0756AC),
          Color(0xFF0875D1),
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, w, h),
      );

    canvas.drawPath(darkPath, darkPaint);

    // Soft highlight wave
    final highlightPath = Path()
      ..moveTo(w * 0.72, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.12)
      ..cubicTo(
        w * 0.85,
        h * 0.08,
        w * 0.75,
        h * 0.15,
        w * 0.62,
        h * 0.32,
      )
      ..close();

    canvas.drawPath(
      highlightPath,
      Paint()
        ..color = const Color(0xFF0D8FE8),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// =============================================================
// BOTTOM WAVE PAINTER
// =============================================================

class BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // =========================================================
    // LIGHT BLUE BACKGROUND
    // =========================================================

    final backgroundPath = Path()
      ..moveTo(0, h * 0.52)
      ..cubicTo(
        w * 0.25,
        h * 0.47,
        w * 0.43,
        h * 0.62,
        w * 0.65,
        h * 0.51,
      )
      ..cubicTo(
        w * 0.83,
        h * 0.43,
        w * 0.93,
        h * 0.53,
        w,
        h * 0.47,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      backgroundPath,
      Paint()
        ..color = const Color(0xFFE2F3FF),
    );

    // =========================================================
    // DISTANT CITY SKYLINE
    // =========================================================

    _drawSkyline(canvas, size);

    // =========================================================
    // MAIN PG BUILDING
    // =========================================================

    _drawMainBuilding(canvas, size);

    // =========================================================
    // TREES
    // =========================================================

    _drawTree(
      canvas,
      Offset(w * 0.23, h * 0.77),
      w * 0.055,
    );

    _drawTree(
      canvas,
      Offset(w * 0.82, h * 0.77),
      w * 0.065,
    );

    // =========================================================
    // BRIGHT BLUE WAVE
    // =========================================================

    final brightWave = Path()
      ..moveTo(0, h * 0.80)
      ..cubicTo(
        w * 0.20,
        h * 0.75,
        w * 0.38,
        h * 0.98,
        w * 0.58,
        h * 0.93,
      )
      ..cubicTo(
        w * 0.78,
        h * 0.89,
        w * 0.91,
        h * 0.78,
        w,
        h * 0.70,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      brightWave,
      Paint()
        ..color = const Color(0xFF0D9AF4),
    );

    // =========================================================
    // DARK BLUE WAVE
    // =========================================================

    final darkWave = Path()
      ..moveTo(0, h * 0.86)
      ..cubicTo(
        w * 0.20,
        h * 0.79,
        w * 0.39,
        h * 1.02,
        w * 0.59,
        h * 0.96,
      )
      ..cubicTo(
        w * 0.79,
        h * 0.92,
        w * 0.91,
        h * 0.81,
        w,
        h * 0.76,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final darkPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0756AC),
          Color(0xFF043F84),
        ],
      ).createShader(
        Rect.fromLTWH(0, h * 0.75, w, h * 0.25),
      );

    canvas.drawPath(darkWave, darkPaint);

    // =========================================================
    // LOWER DEEP BLUE WAVE
    // =========================================================

    final deepWave = Path()
      ..moveTo(0, h * 0.93)
      ..cubicTo(
        w * 0.25,
        h * 0.84,
        w * 0.43,
        h * 1.04,
        w * 0.64,
        h * 0.97,
      )
      ..cubicTo(
        w * 0.80,
        h * 0.92,
        w * 0.92,
        h * 0.88,
        w,
        h * 0.85,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      deepWave,
      Paint()
        ..color = const Color(0xFF06498E),
    );
  }

  // ===========================================================
  // CITY SKYLINE
  // ===========================================================

  void _drawSkyline(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final skylinePaint = Paint()
      ..color = const Color(0xFFC9E7FA);

    final buildings = [
      [0.00, 0.60, 0.08, 0.20],
      [0.08, 0.55, 0.07, 0.25],
      [0.17, 0.63, 0.08, 0.17],
      [0.27, 0.57, 0.07, 0.23],
      [0.35, 0.64, 0.06, 0.16],
      [0.72, 0.60, 0.07, 0.20],
      [0.81, 0.54, 0.08, 0.26],
      [0.91, 0.61, 0.09, 0.19],
    ];

    for (final building in buildings) {
      canvas.drawRect(
        Rect.fromLTWH(
          w * building[0],
          h * building[1],
          w * building[2],
          h * building[3],
        ),
        skylinePaint,
      );
    }
  }

  // ===========================================================
  // MAIN MODERN PG BUILDING
  // ===========================================================

  void _drawMainBuilding(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final buildingPaint = Paint()
      ..color = const Color(0xFFB5DDF7);

    final sidePaint = Paint()
      ..color = const Color(0xFF91C9EE);

    final roofPaint = Paint()
      ..color = const Color(0xFF58A9E8);

    final windowPaint = Paint()
      ..color = const Color(0xFF75BCEC);

    final glassPaint = Paint()
      ..color = const Color(0xFFDDF3FF);

    final double x = w * 0.35;
    final double y = h * 0.48;
    final double bw = w * 0.34;
    final double bh = h * 0.32;

    // Main building body
    canvas.drawRect(
      Rect.fromLTWH(x, y, bw, bh),
      buildingPaint,
    );

    // Side building
    canvas.drawRect(
      Rect.fromLTWH(
        x + bw,
        y + h * 0.045,
        w * 0.13,
        bh - h * 0.045,
      ),
      sidePaint,
    );

    // Main roof
    final roofPath = Path()
      ..moveTo(x - w * 0.025, y)
      ..lineTo(x + bw * 0.50, y - h * 0.065)
      ..lineTo(x + bw + w * 0.025, y)
      ..lineTo(x + bw + w * 0.025, y + h * 0.025)
      ..lineTo(x + bw * 0.50, y - h * 0.040)
      ..lineTo(x - w * 0.025, y + h * 0.025)
      ..close();

    canvas.drawPath(roofPath, roofPaint);

    // Floor separators
    for (int i = 1; i <= 2; i++) {
      final double floorY = y + bh * (i / 3);

      canvas.drawRect(
        Rect.fromLTWH(
          x,
          floorY,
          bw,
          h * 0.008,
        ),
        roofPaint,
      );
    }

    // Windows
    for (int row = 0; row < 3; row++) {
      for (int column = 0; column < 2; column++) {
        final double wx =
            x + bw * (0.15 + column * 0.45);

        final double wy =
            y + bh * (0.10 + row * 0.30);

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              wx,
              wy,
              bw * 0.25,
              bh * 0.16,
            ),
            const Radius.circular(2),
          ),
          windowPaint,
        );

        canvas.drawRect(
          Rect.fromLTWH(
            wx + bw * 0.025,
            wy + bh * 0.015,
            bw * 0.20,
            bh * 0.13,
          ),
          glassPaint,
        );
      }
    }

    // Main entrance
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          x + bw * 0.36,
          y + bh * 0.78,
          bw * 0.28,
          bh * 0.22,
        ),
        const Radius.circular(3),
      ),
      roofPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        x + bw * 0.39,
        y + bh * 0.81,
        bw * 0.22,
        bh * 0.19,
      ),
      glassPaint,
    );

    // Side building windows
    for (int i = 0; i < 2; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          x + bw + w * 0.035,
          y + h * (0.10 + i * 0.09),
          w * 0.06,
          h * 0.045,
        ),
        glassPaint,
      );
    }
  }

  // ===========================================================
  // TREE ILLUSTRATION
  // ===========================================================

  void _drawTree(
      Canvas canvas,
      Offset position,
      double radius,
      ) {
    final trunkPaint = Paint()
      ..color = const Color(0xFF69B4E7);

    final leafPaint = Paint()
      ..color = const Color(0xFF55A9E7);

    // Tree trunk
    canvas.drawRect(
      Rect.fromLTWH(
        position.dx - radius * 0.10,
        position.dy - radius * 1.8,
        radius * 0.20,
        radius * 1.8,
      ),
      trunkPaint,
    );

    // Tree leaves
    canvas.drawCircle(
      Offset(
        position.dx,
        position.dy - radius * 2.5,
      ),
      radius,
      leafPaint,
    );

    canvas.drawCircle(
      Offset(
        position.dx - radius * 0.65,
        position.dy - radius * 1.9,
      ),
      radius * 0.85,
      leafPaint,
    );

    canvas.drawCircle(
      Offset(
        position.dx + radius * 0.65,
        position.dy - radius * 1.9,
      ),
      radius * 0.85,
      leafPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
