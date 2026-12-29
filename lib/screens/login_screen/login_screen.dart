import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/core/network/auth_storage.dart';
import 'package:apna_pg/screens/dashboard_screen/dashboard_screen.dart';
import 'package:apna_pg/screens/forgot_password_screen/forgot_password_screen.dart';
import 'package:apna_pg/screens/signup_screen/signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isLoggingIn = false;

  late AnimationController _animationController;
  late Animation<double> _illustrationScale;
  late Animation<double> _illustrationFade;
  late Animation<Offset> _illustrationSlide;
  late Animation<double> _headingFade;
  late Animation<Offset> _headingSlide;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;
  late Animation<double> _footerFade;

  // PG building animation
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

    // Continuous PG building animation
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
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  double _interval(
      double value,
      double begin,
      double end, [
        Curve curve = Curves.linear,
      ]) {
    final progress = ((value - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(progress).clamp(0.0, 1.0);
  }

  // Login navigation
  Future<void> _onLoginPressed() async {
    if (isLoggingIn) return;

    FocusScope.of(context).unfocus();

    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter email and password'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      isLoggingIn = true;
    });

    try {
      final result = await ApiService.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final token = result['data']?['token'];

        if (token is! String || token.isEmpty) {
          throw Exception('Authentication token was not received');
        }

        // Save token securely
        await AuthStorage.saveToken(token);

        final savedToken = await AuthStorage.getToken();

        print(
          'TOKEN SAVED: ${savedToken != null && savedToken.isNotEmpty}',
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? 'Login successful',
              style: const TextStyle(color: Colors.white),
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );

        await Future.delayed(const Duration(milliseconds: 700));

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DashboardScreen(),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
            style: const TextStyle(color: Colors.white),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 1),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoggingIn = false;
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
          // ApnaPG theme background gradient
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

          // Background decorations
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

          // Login content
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

                        // Animated PG building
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

                        // Welcome text
                        FadeTransition(
                          opacity: _headingFade,
                          child: SlideTransition(
                            position: _headingSlide,
                            child: Column(
                              children: [
                                const Text(
                                  'Welcome Back!',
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
                                  'Login to manage your PG',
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

                        // Login card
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

                                  // Email field
                                  TextField(
                                    controller: emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.darkTextBlue,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: _inputDecoration(
                                      label: 'Email address',
                                      icon: Icons.email_outlined,
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  // Password field
                                  TextField(
                                    controller: passwordController,
                                    obscureText: !isPasswordVisible,
                                    textInputAction: TextInputAction.done,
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

                                  // Forgot password
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ForgotPasswordScreen(),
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

                                  // Login button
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
                                        onPressed: isLoggingIn
                                            ? null
                                            : _onLoginPressed,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: AppColors.white,
                                          shadowColor: Colors.transparent,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                        ),
                                        child: isLoggingIn
                                            ? const SizedBox(
                                          width: 21,
                                          height: 21,
                                          child:
                                          CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                            AlwaysStoppedAnimation<
                                                Color>(
                                              AppColors.white,
                                            ),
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
                                              Icons.arrow_forward_rounded,
                                              size: 20,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 15),

                                  // Register section
                                  Center(
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                      children: [
                                        const Text(
                                          "Don't have an account?",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textSecondary,
                                            fontSize: 13,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    SignUpScreen(),
                                              ),
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 4,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: const Text(
                                            'Register',
                                            style: TextStyle(
                                              color: AppColors.primaryBlue,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: isCompact ? 16 : 25),

                        // OR divider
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
                                      'OR',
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

                              // Continue with Google button
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: OutlinedButton(
                                  onPressed: () {
                                    // Add Google Sign-In logic here.
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppColors.surface,
                                    foregroundColor: AppColors.darkTextBlue,
                                    side: BorderSide(
                                      color: AppColors.border.withOpacity(0.85),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: SvgPicture.string(
                                          '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 262"><path fill="#4285F4" d="M255.878 133.451c0-10.734-.871-18.567-2.756-26.69H130.55v48.448h71.947c-1.45 12.04-9.283 30.172-26.69 42.356l-.244 1.622 38.755 30.023 2.685.268c24.659-22.774 38.875-56.282 38.875-96.027"/><path fill="#34A853" d="M130.55 261.1c35.248 0 64.839-11.605 86.453-31.622l-41.196-31.913c-11.024 7.688-25.82 13.055-45.257 13.055-34.523 0-63.824-22.773-74.269-54.25l-1.531.13-40.298 31.187-.527 1.465C35.393 231.798 79.49 261.1 130.55 261.1"/><path fill="#FBBC05" d="M56.281 156.37c-2.756-8.123-4.351-16.827-4.351-25.82 0-8.994 1.595-17.697 4.206-25.82l-.073-1.73L15.26 71.312l-1.335.635C5.077 89.644 0 109.517 0 130.55s5.077 40.905 13.925 58.602l42.356-32.782"/><path fill="#EB4335" d="M130.55 50.479c24.514 0 41.05 10.589 50.479 19.438l36.844-35.974C195.245 12.91 165.798 0 130.55 0 79.49 0 35.393 29.301 13.925 71.947l42.211 32.783c10.59-31.477 39.891-54.251 74.414-54.251"/></svg>''',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'Continue with Google',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.darkTextBlue,
                                        ),
                                      ),
                                    ],
                                  ),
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

  // Animated PG building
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
              // Blue glow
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

              // PG building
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
                          // Roof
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

                          // PG sign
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

                          // Windows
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

                          // Entrance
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

              // Floating blue sparkle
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

              // Floating orange sparkle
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

  // Background circle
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

  // Sparkle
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

  // Input decoration with floating label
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

// Animated window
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