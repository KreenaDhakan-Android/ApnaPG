import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/screens/resident/resident_dashboard_screen/resident_dashboard_screen.dart';

class ResidentLoginScreen extends StatefulWidget {
  const ResidentLoginScreen({super.key});

  @override
  State<ResidentLoginScreen> createState() =>
      _ResidentLoginScreenState();
}

class _ResidentLoginScreenState extends State<ResidentLoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController usernameController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  bool isPasswordVisible = false;
  bool isLoading = false;

  late AnimationController _animationController;
  late Animation<double> _illustrationScale;
  late Animation<double> _illustrationFade;
  late Animation<Offset> _illustrationSlide;
  late Animation<double> _headingFade;
  late Animation<Offset> _headingSlide;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;
  late Animation<double> _footerFade;

  // PG BUILDING ANIMATION
  late AnimationController _buildingController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _illustrationScale = Tween<double>(
      begin: 0.82,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(
          0.0,
          0.45,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _illustrationFade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(
        0.0,
        0.30,
        curve: Curves.easeIn,
      ),
    );

    _illustrationSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(
          0.0,
          0.45,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _headingFade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(
        0.20,
        0.55,
        curve: Curves.easeIn,
      ),
    );

    _headingSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(
          0.20,
          0.55,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _formFade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(
        0.35,
        0.75,
        curve: Curves.easeIn,
      ),
    );

    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(
          0.35,
          0.75,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _footerFade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(
        0.65,
        1.0,
        curve: Curves.easeIn,
      ),
    );

    // CONTINUOUS PG BUILDING ANIMATION
    _buildingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _buildingController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // RESIDENT LOGIN
  Future<void> _onLoginPressed() async {
    FocusScope.of(context).unfocus();

    final email = usernameController.text.trim();
    final password = passwordController.text;

    // VALIDATE EMAIL
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email address'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // VALIDATE PASSWORD
    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your password'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.residentLogin(
        email: email,
        password: password,
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ResidentDashboardScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted && isLoading) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      body: Stack(
        children: [
          // APNAPG THEME BACKGROUND GRADIENT
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFF5F9FF),
                    Color(0xFFF8FAFC),
                    Color(0xFFEAF3FF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // BACKGROUND DECORATIONS
          Positioned(
            top: -100,
            right: -75,
            child: _backgroundCircle(
              size: 250,
              color: AppColors.primaryBlue.withOpacity(0.09),
            ),
          ),

          Positioned(
            top: size.height * 0.19,
            left: -95,
            child: _backgroundCircle(
              size: 185,
              color: AppColors.brightBlue.withOpacity(0.10),
            ),
          ),

          Positioned(
            bottom: -110,
            right: -65,
            child: _backgroundCircle(
              size: 245,
              color: AppColors.primaryBlue.withOpacity(0.07),
            ),
          ),

          Positioned(
            top: size.height * 0.12,
            right: size.width * 0.15,
            child: _sparkle(
              size: 9,
              color: AppColors.primaryBlue,
            ),
          ),

          Positioned(
            top: size.height * 0.22,
            right: size.width * 0.10,
            child: _sparkle(
              size: 6,
              color: AppColors.darkBlue.withOpacity(0.55),
            ),
          ),

          // RESIDENT LOGIN CONTENT
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxHeight < 760;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    22,
                    isCompact ? 6 : 16,
                    22,
                    20,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 42).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: isCompact ? 0 : 6),

                        // ANIMATED PG BUILDING
                        FadeTransition(
                          opacity: _illustrationFade,
                          child: SlideTransition(
                            position: _illustrationSlide,
                            child: ScaleTransition(
                              scale: _illustrationScale,
                              child: _buildLoginIllustration(
                                isCompact: isCompact,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: isCompact ? 7 : 12),

                        // WELCOME TEXT
                        FadeTransition(
                          opacity: _headingFade,
                          child: SlideTransition(
                            position: _headingSlide,
                            child: Column(
                              children: [
                                const Text(
                                  'Welcome, Resident!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 29,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkTextBlue,
                                    letterSpacing: -0.7,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Login to access your PG account',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: isCompact ? 16 : 25),

                        // RESIDENT LOGIN CARD
                        FadeTransition(
                          opacity: _formFade,
                          child: SlideTransition(
                            position: _formSlide,
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.fromLTRB(
                                20,
                                isCompact ? 18 : 23,
                                20,
                                isCompact ? 17 : 22,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: AppColors.border.withOpacity(0.65),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryBlue.withOpacity(
                                      0.055,
                                    ),
                                    blurRadius: 30,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 12),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.025),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 2),

                                  // USERNAME / EMAIL FIELD
                                  TextField(
                                    controller: usernameController,
                                    keyboardType: TextInputType.emailAddress,
                                    textCapitalization:
                                    TextCapitalization.none,
                                    textInputAction: TextInputAction.next,
                                    autocorrect: false,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.darkTextBlue,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: _inputDecoration(
                                      label: 'Username',
                                      icon: Icons.person_outline_rounded,
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  // PASSWORD FIELD
                                  TextField(
                                    controller: passwordController,
                                    obscureText: !isPasswordVisible,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _onLoginPressed(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.darkTextBlue,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: _inputDecoration(
                                      label: 'Password',
                                      icon: Icons.lock_outline_rounded,
                                      suffix: IconButton(
                                        onPressed: () {
                                          setState(() {
                                            isPasswordVisible =
                                            !isPasswordVisible;
                                          });
                                        },
                                        tooltip: isPasswordVisible
                                            ? 'Hide password'
                                            : 'Show password',
                                        icon: Icon(
                                          isPasswordVisible
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: AppColors.textSecondary,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 9),

                                  // FORGOT PASSWORD
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Please contact your PG owner '
                                                  'to reset your password.',
                                            ),
                                            behavior:
                                            SnackBarBehavior.floating,
                                          ),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                          vertical: 4,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'Forgot Password?',
                                        style: TextStyle(
                                          color: AppColors.primaryBlue,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // LOGIN BUTTON
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.primaryBlue,
                                            AppColors.darkBlue,
                                          ],
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primaryBlue
                                                .withOpacity(0.23),
                                            blurRadius: 14,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        onPressed: isLoading
                                            ? null
                                            : _onLoginPressed,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: AppColors.white,
                                          disabledBackgroundColor:
                                          Colors.transparent,
                                          disabledForegroundColor:
                                          AppColors.white,
                                          shadowColor: Colors.transparent,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(16),
                                          ),
                                        ),
                                        child: isLoading
                                            ? const SizedBox(
                                          height: 22,
                                          width: 22,
                                          child:
                                          CircularProgressIndicator(
                                            color: AppColors.white,
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                            : const Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Login',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight:
                                                FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(width: 9),
                                            Icon(
                                              Icons
                                                  .arrow_forward_rounded,
                                              size: 20,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: isCompact ? 16 : 25),

                        // FOOTER
                        FadeTransition(
                          opacity: _footerFade,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: AppColors.divider.withOpacity(0.8),
                                      thickness: 1,
                                    ),
                                  ),
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.border.withOpacity(
                                          0.7,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'APNAPG',
                                      style: TextStyle(
                                        color: AppColors.textLight,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.7,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: AppColors.divider.withOpacity(0.8),
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 19),

                              const Text(
                                'Your PG life, made simpler.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 8),

                              const Text(
                                'Login with the credentials provided '
                                    'by your PG owner.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // ANIMATED PG BUILDING - APNA PG THEME
  // ================================================================

  Widget _buildLoginIllustration({required bool isCompact}) {
    return AnimatedBuilder(
      animation: _buildingController,
      builder: (context, child) {
        final animationValue = _buildingController.value;

        final waveValue = 1 - (animationValue * 2 - 1).abs();

        final buildingProgress = Curves.easeOutBack.transform(
          animationValue < 0.45 ? animationValue / 0.45 : 1.0,
        );

        final windowProgress = Curves.easeInOut.transform(
          animationValue < 0.65 ? animationValue / 0.65 : 1.0,
        );

        return SizedBox(
          width: 150,
          height: isCompact ? 118 : 128,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // BLUE GLOW
              Positioned(
                bottom: 3,
                child: Container(
                  width: 88 + waveValue * 8,
                  height: 88 + waveValue * 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryBlue.withOpacity(
                      0.06 + waveValue * 0.035,
                    ),
                  ),
                ),
              ),

              // PG BUILDING
              Positioned(
                bottom: 8,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - buildingProgress)),
                  child: Opacity(
                    opacity: buildingProgress.clamp(0.0, 1.0),
                    child: Container(
                      width: 76,
                      height: 78,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                          bottomLeft: Radius.circular(5),
                          bottomRight: Radius.circular(5),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryBlue.withOpacity(0.22),
                            blurRadius: 18,
                            offset: const Offset(0, 9),
                          ),
                        ],
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // ROOF
                          Positioned(
                            top: -6,
                            left: -5,
                            right: -5,
                            child: Container(
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppColors.darkBlue,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),

                          // PG SIGN
                          Positioned(
                            top: 9,
                            left: 18,
                            right: 18,
                            child: Container(
                              height: 14,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'PG',
                                style: TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),

                          // WINDOWS
                          Positioned(
                            top: 30,
                            left: 10,
                            child: _AnimatedWindow(
                              progress: windowProgress,
                              delay: 0,
                            ),
                          ),

                          Positioned(
                            top: 30,
                            right: 10,
                            child: _AnimatedWindow(
                              progress: windowProgress,
                              delay: 0.18,
                            ),
                          ),

                          Positioned(
                            top: 47,
                            left: 10,
                            child: _AnimatedWindow(
                              progress: windowProgress,
                              delay: 0.32,
                            ),
                          ),

                          Positioned(
                            top: 47,
                            right: 10,
                            child: _AnimatedWindow(
                              progress: windowProgress,
                              delay: 0.48,
                            ),
                          ),

                          // ENTRANCE
                          Positioned(
                            bottom: 0,
                            left: 28,
                            child: Container(
                              width: 20,
                              height: 27,
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCEBFA),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(9),
                                  topRight: Radius.circular(9),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.white.withOpacity(
                                      0.15 + waveValue * 0.20,
                                    ),
                                    blurRadius: 5 + waveValue * 4,
                                  ),
                                ],
                              ),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  width: 3,
                                  height: 3,
                                  margin: const EdgeInsets.only(right: 3),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryBlue,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // FLOATING BLUE SPARKLE
              Positioned(
                top: 8 + waveValue * 5,
                right: 16,
                child: Opacity(
                  opacity: 0.35 + waveValue * 0.65,
                  child: _sparkle(
                    size: 7,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),

              // FLOATING ORANGE SPARKLE
              Positioned(
                top: 28 - waveValue * 4,
                left: 18,
                child: Opacity(
                  opacity: 0.3 + waveValue * 0.65,
                  child: _sparkle(
                    size: 5,
                    color: AppColors.primaryOrange,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // BACKGROUND CIRCLE
  Widget _backgroundCircle({
    required double size,
    required Color color,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  // SPARKLE
  Widget _sparkle({
    required double size,
    required Color color,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  // INPUT DECORATION WITH FLOATING LABEL
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primaryBlue,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 14, right: 10),
        child: Icon(
          icon,
          color: AppColors.primaryBlue,
          size: 21,
        ),
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 45,
        minHeight: 42,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: AppColors.border.withOpacity(0.75),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: AppColors.border.withOpacity(0.75),
        ),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(15)),
        borderSide: BorderSide(
          color: AppColors.primaryBlue,
          width: 1.5,
        ),
      ),
    );
  }
}

// ================================================================
// ANIMATED WINDOW
// ================================================================

class _AnimatedWindow extends StatelessWidget {
  final double progress;
  final double delay;

  const _AnimatedWindow({
    required this.progress,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final adjustedProgress = (progress - delay).clamp(0.0, 1.0);

    final opacity = Curves.easeInOut.transform(adjustedProgress);

    return Transform.scale(
      scale: 0.75 + (opacity * 0.25),
      child: Container(
        width: 16,
        height: 11,
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.30 + opacity * 0.55),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: AppColors.white.withOpacity(0.35),
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFBBD9FF).withOpacity(opacity * 0.22),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 1.5,
            height: 9,
            color: AppColors.primaryBlue.withOpacity(0.25),
          ),
        ),
      ),
    );
  }
}