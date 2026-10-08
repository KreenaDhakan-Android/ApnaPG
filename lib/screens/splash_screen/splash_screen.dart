import 'dart:async';

import 'package:flutter/material.dart';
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

    // Change the selected dot every 500 milliseconds
    dotTimer = Timer.periodic(
      const Duration(milliseconds: 500),
          (timer) {
        if (!mounted) return;

        setState(() {
          selectedDot = (selectedDot + 1) % 3;
        });
      },
    );

    // Move to Login screen after 2 seconds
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

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF8),
      body: Stack(
        children: [
          // =========================================================
          // TOP WAVES
          // =========================================================
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: screenSize.height * 0.19,
              child: CustomPaint(
                painter: TopWavePainter(),
              ),
            ),
          ),

          // =========================================================
          // SOFT BACKGROUND CIRCLES
          // =========================================================
          Positioned(
            top: screenSize.height * 0.09,
            right: -55,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEAF4FB).withValues(alpha: 0.65),
              ),
            ),
          ),

          Positioned(
            top: screenSize.height * 0.45,
            left: -70,
            child: Container(
              width: 145,
              height: 145,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFF4DF).withValues(alpha: 0.65),
              ),
            ),
          ),

          Positioned(
            bottom: screenSize.height * 0.23,
            right: -35,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEAF4FB).withValues(alpha: 0.7),
              ),
            ),
          ),

          // =========================================================
          // CENTER LOGO
          // =========================================================
          Positioned(
            left: 0,
            right: 0,
            top: screenSize.height * 0.235,
            child: Center(
              child: Image.asset(
                'assets/images/app_logo.png',
                width: screenSize.width * 0.65,
                height: screenSize.width * 0.65,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // =========================================================
          // LOADING DOTS
          // =========================================================
          Positioned(
            left: 0,
            right: 0,
            top: screenSize.height * 0.61,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                    (index) {
                  final bool isSelected = selectedDot == index;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.symmetric(horizontal: 7),
                    width: isSelected ? 38 : 12,
                    height: 12,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: isSelected
                          ? const Color(0xFFFF9215)
                          : const Color(0xFF71B8E6),
                    ),
                  );
                },
              ),
            ),
          ),

          // =========================================================
          // BOTTOM BUILDING ILLUSTRATION + WAVES
          // =========================================================
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: screenSize.height * 0.42,
              child: CustomPaint(
                painter: BottomWavePainter(),
              ),
            ),
          ),

          // =========================================================
          // FOOTER
          // =========================================================
          Positioned(
            left: 12,
            right: 12,
            bottom: 24,
            child: SizedBox(
              width: double.infinity,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 85,
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),

                      const SizedBox(width: 28),

                      const Text(
                        'Manage',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 2.2,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 17),

                      const Text(
                        '•',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFA62B),
                        ),
                      ),

                      const SizedBox(width: 17),

                      const Text(
                        'Connect',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 2.2,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 17),

                      const Text(
                        '•',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFA62B),
                        ),
                      ),

                      const SizedBox(width: 17),

                      const Text(
                        'Grow',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 2.2,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 28),

                      Container(
                        width: 85,
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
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

// =============================================================
// TOP WAVE
// =============================================================

class TopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // ---------------------------------------------------------
    // DARK BLUE BASE WAVE
    // ---------------------------------------------------------
    final bluePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF075A9D),
          Color(0xFF0D6CB4),
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          0,
          size.width,
          size.height,
        ),
      );

    final bluePath = Path();

    bluePath.moveTo(0, 0);

    bluePath.lineTo(size.width * 0.62, 0);

    bluePath.cubicTo(
      size.width * 0.50,
      size.height * 0.25,
      size.width * 0.37,
      size.height * 0.58,
      0,
      size.height * 0.72,
    );

    bluePath.lineTo(0, 0);

    bluePath.close();

    canvas.drawPath(bluePath, bluePaint);

    // ---------------------------------------------------------
    // LIGHT BLUE INNER WAVE
    // ---------------------------------------------------------
    final lightBluePaint = Paint()
      ..color = const Color(0xFFE3F0F8)
      ..style = PaintingStyle.fill;

    final lightBluePath = Path();

    lightBluePath.moveTo(0, size.height * 0.67);

    lightBluePath.cubicTo(
      size.width * 0.28,
      size.height * 0.62,
      size.width * 0.45,
      size.height * 0.45,
      size.width * 0.67,
      0,
    );

    lightBluePath.lineTo(size.width, 0);

    lightBluePath.lineTo(size.width, size.height * 0.12);

    lightBluePath.cubicTo(
      size.width * 0.70,
      size.height * 0.14,
      size.width * 0.48,
      size.height * 0.37,
      size.width * 0.24,
      size.height * 0.59,
    );

    lightBluePath.cubicTo(
      size.width * 0.13,
      size.height * 0.68,
      size.width * 0.05,
      size.height * 0.69,
      0,
      size.height * 0.69,
    );

    lightBluePath.close();

    canvas.drawPath(
      lightBluePath,
      lightBluePaint,
    );

    // ---------------------------------------------------------
    // ORANGE WAVE
    // ---------------------------------------------------------
    final orangePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFA800),
          Color(0xFFFF8F00),
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          0,
          size.width,
          size.height,
        ),
      );

    final orangePath = Path();

    orangePath.moveTo(size.width * 0.63, 0);

    orangePath.cubicTo(
      size.width * 0.52,
      size.height * 0.20,
      size.width * 0.40,
      size.height * 0.45,
      size.width * 0.24,
      size.height * 0.57,
    );

    orangePath.cubicTo(
      size.width * 0.14,
      size.height * 0.64,
      size.width * 0.06,
      size.height * 0.69,
      0,
      size.height * 0.71,
    );

    orangePath.lineTo(0, size.height * 0.78);

    orangePath.cubicTo(
      size.width * 0.22,
      size.height * 0.68,
      size.width * 0.43,
      size.height * 0.47,
      size.width * 0.57,
      size.height * 0.24,
    );

    orangePath.cubicTo(
      size.width * 0.65,
      size.height * 0.12,
      size.width * 0.69,
      size.height * 0.05,
      size.width * 0.73,
      0,
    );

    orangePath.close();

    canvas.drawPath(
      orangePath,
      orangePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// =============================================================
// BOTTOM WAVE
// =============================================================

class BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // ---------------------------------------------------------
    // LIGHT BLUE BACKGROUND WAVE
    // ---------------------------------------------------------
    final lightBluePaint = Paint()
      ..color = const Color(0xFFE5F2FA)
      ..style = PaintingStyle.fill;

    final lightBluePath = Path();

    lightBluePath.moveTo(0, size.height * 0.37);

    lightBluePath.cubicTo(
      size.width * 0.15,
      size.height * 0.48,
      size.width * 0.23,
      size.height * 0.72,
      size.width * 0.42,
      size.height * 0.66,
    );

    lightBluePath.cubicTo(
      size.width * 0.59,
      size.height * 0.61,
      size.width * 0.64,
      size.height * 0.43,
      size.width * 0.80,
      size.height * 0.55,
    );

    lightBluePath.cubicTo(
      size.width * 0.89,
      size.height * 0.62,
      size.width * 0.94,
      size.height * 0.57,
      size.width,
      size.height * 0.51,
    );

    lightBluePath.lineTo(size.width, size.height);

    lightBluePath.lineTo(0, size.height);

    lightBluePath.close();

    canvas.drawPath(
      lightBluePath,
      lightBluePaint,
    );

    // ---------------------------------------------------------
    // BUILDING ILLUSTRATION
    // ---------------------------------------------------------
    _drawBuildings(
      canvas,
      size,
    );

    // ---------------------------------------------------------
    // ORANGE WAVE
    // ---------------------------------------------------------
    final orangePaint = Paint()
      ..color = const Color(0xFFFFA000)
      ..style = PaintingStyle.fill;

    final orangePath = Path();

    orangePath.moveTo(0, size.height * 0.80);

    orangePath.cubicTo(
      size.width * 0.18,
      size.height * 0.72,
      size.width * 0.35,
      size.height * 0.91,
      size.width * 0.54,
      size.height * 0.85,
    );

    orangePath.cubicTo(
      size.width * 0.73,
      size.height * 0.79,
      size.width * 0.86,
      size.height * 0.72,
      size.width,
      size.height * 0.61,
    );

    orangePath.lineTo(
      size.width,
      size.height * 0.73,
    );

    orangePath.cubicTo(
      size.width * 0.84,
      size.height * 0.84,
      size.width * 0.69,
      size.height * 0.94,
      size.width * 0.52,
      size.height * 0.96,
    );

    orangePath.cubicTo(
      size.width * 0.31,
      size.height,
      size.width * 0.14,
      size.height * 0.84,
      0,
      size.height * 0.90,
    );

    orangePath.close();

    canvas.drawPath(
      orangePath,
      orangePaint,
    );

    // ---------------------------------------------------------
    // DARK BLUE WAVE
    // ---------------------------------------------------------
    final bluePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF075D9F),
          Color(0xFF0A467D),
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          size.height * 0.72,
          size.width,
          size.height * 0.28,
        ),
      );

    final bluePath = Path();

    bluePath.moveTo(0, size.height * 0.86);

    bluePath.cubicTo(
      size.width * 0.18,
      size.height * 0.76,
      size.width * 0.34,
      size.height * 0.96,
      size.width * 0.55,
      size.height * 0.90,
    );

    bluePath.cubicTo(
      size.width * 0.76,
      size.height * 0.85,
      size.width * 0.88,
      size.height * 0.73,
      size.width,
      size.height * 0.67,
    );

    bluePath.lineTo(size.width, size.height);

    bluePath.lineTo(0, size.height);

    bluePath.close();

    canvas.drawPath(
      bluePath,
      bluePaint,
    );

    // ---------------------------------------------------------
    // DARKER BLUE LOWER WAVE
    // ---------------------------------------------------------
    final darkBluePaint = Paint()
      ..color = const Color(0xFF084C86)
      ..style = PaintingStyle.fill;

    final darkBluePath = Path();

    darkBluePath.moveTo(0, size.height * 0.93);

    darkBluePath.cubicTo(
      size.width * 0.22,
      size.height * 0.81,
      size.width * 0.39,
      size.height,
      size.width * 0.60,
      size.height * 0.93,
    );

    darkBluePath.cubicTo(
      size.width * 0.77,
      size.height * 0.88,
      size.width * 0.89,
      size.height * 0.80,
      size.width,
      size.height * 0.75,
    );

    darkBluePath.lineTo(
      size.width,
      size.height,
    );

    darkBluePath.lineTo(
      0,
      size.height,
    );

    darkBluePath.close();

    canvas.drawPath(
      darkBluePath,
      darkBluePaint,
    );
  }

  // ===========================================================
  // BUILDING ILLUSTRATION
  // ===========================================================

  void _drawBuildings(
      Canvas canvas,
      Size size,
      ) {
    final buildingPaint = Paint()
      ..color = const Color(0xFFD0E8F6)
      ..style = PaintingStyle.fill;

    final windowPaint = Paint()
      ..color = const Color(0xFFF4FBFF)
      ..style = PaintingStyle.fill;

    final baseY = size.height * 0.84;

    // ---------------------------------------------------------
    // LEFT BUILDING
    // ---------------------------------------------------------
    final leftBuildingX = size.width * 0.59;
    final leftBuildingWidth = size.width * 0.13;
    final leftBuildingHeight = size.height * 0.25;

    final leftBuilding = Rect.fromLTWH(
      leftBuildingX,
      baseY - leftBuildingHeight,
      leftBuildingWidth,
      leftBuildingHeight,
    );

    canvas.drawRect(
      leftBuilding,
      buildingPaint,
    );

    final leftRoof = Path();

    leftRoof.moveTo(
      leftBuildingX - size.width * 0.018,
      baseY - leftBuildingHeight,
    );

    leftRoof.lineTo(
      leftBuildingX + leftBuildingWidth / 2,
      baseY - leftBuildingHeight - size.height * 0.055,
    );

    leftRoof.lineTo(
      leftBuildingX + leftBuildingWidth + size.width * 0.018,
      baseY - leftBuildingHeight,
    );

    leftRoof.close();

    canvas.drawPath(
      leftRoof,
      buildingPaint,
    );

    _drawWindow(
      canvas,
      windowPaint,
      leftBuildingX + leftBuildingWidth * 0.22,
      baseY - leftBuildingHeight * 0.67,
      leftBuildingWidth * 0.22,
      leftBuildingWidth * 0.28,
    );

    _drawWindow(
      canvas,
      windowPaint,
      leftBuildingX + leftBuildingWidth * 0.58,
      baseY - leftBuildingHeight * 0.67,
      leftBuildingWidth * 0.22,
      leftBuildingWidth * 0.28,
    );

    _drawWindow(
      canvas,
      windowPaint,
      leftBuildingX + leftBuildingWidth * 0.22,
      baseY - leftBuildingHeight * 0.35,
      leftBuildingWidth * 0.22,
      leftBuildingWidth * 0.28,
    );

    // ---------------------------------------------------------
    // CENTER MAIN BUILDING
    // ---------------------------------------------------------
    final centerBuildingX = size.width * 0.72;
    final centerBuildingWidth = size.width * 0.16;
    final centerBuildingHeight = size.height * 0.38;

    final centerBuilding = Rect.fromLTWH(
      centerBuildingX,
      baseY - centerBuildingHeight,
      centerBuildingWidth,
      centerBuildingHeight,
    );

    canvas.drawRect(
      centerBuilding,
      buildingPaint,
    );

    final centerRoof = Path();

    centerRoof.moveTo(
      centerBuildingX - size.width * 0.025,
      baseY - centerBuildingHeight,
    );

    centerRoof.lineTo(
      centerBuildingX + centerBuildingWidth / 2,
      baseY - centerBuildingHeight - size.height * 0.075,
    );

    centerRoof.lineTo(
      centerBuildingX + centerBuildingWidth + size.width * 0.025,
      baseY - centerBuildingHeight,
    );

    centerRoof.close();

    canvas.drawPath(
      centerRoof,
      buildingPaint,
    );

    // Center building windows
    for (int row = 0; row < 3; row++) {
      for (int column = 0; column < 2; column++) {
        _drawWindow(
          canvas,
          windowPaint,
          centerBuildingX +
              centerBuildingWidth * 0.20 +
              column * centerBuildingWidth * 0.42,
          baseY -
              centerBuildingHeight * 0.78 +
              row * centerBuildingHeight * 0.22,
          centerBuildingWidth * 0.20,
          centerBuildingWidth * 0.25,
        );
      }
    }

    // ---------------------------------------------------------
    // RIGHT BUILDING
    // ---------------------------------------------------------
    final rightBuildingX = size.width * 0.84;
    final rightBuildingWidth = size.width * 0.12;
    final rightBuildingHeight = size.height * 0.28;

    final rightBuilding = Rect.fromLTWH(
      rightBuildingX,
      baseY - rightBuildingHeight,
      rightBuildingWidth,
      rightBuildingHeight,
    );

    canvas.drawRect(
      rightBuilding,
      buildingPaint,
    );

    final rightRoof = Path();

    rightRoof.moveTo(
      rightBuildingX - size.width * 0.015,
      baseY - rightBuildingHeight,
    );

    rightRoof.lineTo(
      rightBuildingX + rightBuildingWidth / 2,
      baseY - rightBuildingHeight - size.height * 0.055,
    );

    rightRoof.lineTo(
      rightBuildingX + rightBuildingWidth + size.width * 0.015,
      baseY - rightBuildingHeight,
    );

    rightRoof.close();

    canvas.drawPath(
      rightRoof,
      buildingPaint,
    );

    _drawWindow(
      canvas,
      windowPaint,
      rightBuildingX + rightBuildingWidth * 0.20,
      baseY - rightBuildingHeight * 0.70,
      rightBuildingWidth * 0.22,
      rightBuildingWidth * 0.28,
    );

    _drawWindow(
      canvas,
      windowPaint,
      rightBuildingX + rightBuildingWidth * 0.58,
      baseY - rightBuildingHeight * 0.70,
      rightBuildingWidth * 0.22,
      rightBuildingWidth * 0.28,
    );

    _drawWindow(
      canvas,
      windowPaint,
      rightBuildingX + rightBuildingWidth * 0.20,
      baseY - rightBuildingHeight * 0.39,
      rightBuildingWidth * 0.22,
      rightBuildingWidth * 0.28,
    );

    // ---------------------------------------------------------
    // SMALL TREE
    // ---------------------------------------------------------
    final treeTrunkPaint = Paint()
      ..color = const Color(0xFFBCDDED)
      ..style = PaintingStyle.fill;

    final treeLeafPaint = Paint()
      ..color = const Color(0xFFC7E4F3)
      ..style = PaintingStyle.fill;

    final treeX = size.width * 0.55;
    final treeBaseY = baseY;

    canvas.drawRect(
      Rect.fromLTWH(
        treeX - 2,
        treeBaseY - size.height * 0.15,
        4,
        size.height * 0.15,
      ),
      treeTrunkPaint,
    );

    canvas.drawCircle(
      Offset(
        treeX,
        treeBaseY - size.height * 0.18,
      ),
      size.width * 0.035,
      treeLeafPaint,
    );

    canvas.drawCircle(
      Offset(
        treeX - size.width * 0.025,
        treeBaseY - size.height * 0.14,
      ),
      size.width * 0.038,
      treeLeafPaint,
    );

    canvas.drawCircle(
      Offset(
        treeX + size.width * 0.025,
        treeBaseY - size.height * 0.14,
      ),
      size.width * 0.038,
      treeLeafPaint,
    );
  }

  void _drawWindow(
      Canvas canvas,
      Paint paint,
      double left,
      double top,
      double width,
      double height,
      ) {
    canvas.drawRect(
      Rect.fromLTWH(
        left,
        top,
        width,
        height,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}