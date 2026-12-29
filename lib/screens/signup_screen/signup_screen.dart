import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/screens/login_screen/login_screen.dart';
import 'package:apna_pg/screens/email_verification_screen/email_verification_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with TickerProviderStateMixin {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
  TextEditingController();

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isSigningUp = false;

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

    // INTRO ANIMATION - MATCHING LOGIN SCREEN
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _illustrationScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
      ),
    );

    _illustrationFade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.30, curve: Curves.easeIn),
    );

    _illustrationSlide =
        Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
          ),
        );

    _headingFade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.20, 0.55, curve: Curves.easeIn),
    );

    _headingSlide =
        Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.20, 0.55, curve: Curves.easeOutCubic),
          ),
        );

    _formFade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.35, 0.75, curve: Curves.easeIn),
    );

    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _footerFade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.65, 1.0, curve: Curves.easeIn),
    );

    // CONTINUOUS PG BUILDING ANIMATION - MATCHING LOGIN SCREEN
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
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (isSigningUp) return;

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();

    // Remove accidental spaces before comparing the passwords.
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      isSigningUp = true;
    });

    try {
      final result = await ApiService.registerOwner(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Sign up successful!'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1),
          ),
        );

        await Future.delayed(const Duration(seconds: 1));

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => EmailVerificationScreen(email: email),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSigningUp = false;
        });
      }
    }
  }

  // ================================================================
  // ANIMATED PG BUILDING - SAME AS LOGIN SCREEN
  // ================================================================

  Widget _buildPgBuildingAnimation({required bool isCompact}) {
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

                          // FIRST WINDOW
                          Positioned(
                            top: 30,
                            left: 10,
                            child: _AnimatedWindow(
                              progress: windowProgress,
                              delay: 0,
                            ),
                          ),

                          // SECOND WINDOW
                          Positioned(
                            top: 30,
                            right: 10,
                            child: _AnimatedWindow(
                              progress: windowProgress,
                              delay: 0.18,
                            ),
                          ),

                          // THIRD WINDOW
                          Positioned(
                            top: 47,
                            left: 10,
                            child: _AnimatedWindow(
                              progress: windowProgress,
                              delay: 0.32,
                            ),
                          ),

                          // FOURTH WINDOW
                          Positioned(
                            top: 47,
                            right: 10,
                            child: _AnimatedWindow(
                              progress: windowProgress,
                              delay: 0.48,
                            ),
                          ),

                          // ENTRANCE WITH GLOW
                          Positioned(
                            bottom: 0,
                            left: 28,
                            child: Container(
                              width: 20,
                              height: 27,
                              decoration: const BoxDecoration(
                                color: Color(0xFFDCEBFA),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(9),
                                  topRight: Radius.circular(9),
                                ),
                              ).copyWith(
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
  Widget _backgroundCircle({required double size, required Color color}) {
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
  Widget _sparkle({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      body: SizedBox.expand(
        child: Stack(
          children: [
            // BACKGROUND GRADIENT
            Container(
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

            // BACKGROUND DECORATIONS
            Positioned(
              top: -90,
              right: -70,
              child: _backgroundCircle(
                size: 220,
                color: AppColors.primaryBlue.withOpacity(0.08),
              ),
            ),
            Positioned(
              top: 150,
              left: -100,
              child: _backgroundCircle(
                size: 180,
                color: AppColors.brightBlue.withOpacity(0.10),
              ),
            ),
            Positioned(
              bottom: -100,
              right: -60,
              child: _backgroundCircle(
                size: 230,
                color: AppColors.primaryBlue.withOpacity(0.06),
              ),
            ),

            // SIGN UP CONTENT
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: size.height * 0.015),

                    // ANIMATED PG BUILDING
                    FadeTransition(
                      opacity: _illustrationFade,
                      child: SlideTransition(
                        position: _illustrationSlide,
                        child: ScaleTransition(
                          scale: _illustrationScale,
                          child: _buildPgBuildingAnimation(
                            isCompact: size.height < 750,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // APP LABEL
                    FadeTransition(
                      opacity: _headingFade,
                      child: SlideTransition(
                        position: _headingSlide,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue.withOpacity(0.07),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: AppColors.primaryBlue.withOpacity(
                                    0.10,
                                  ),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 15,
                                    color: AppColors.primaryBlue,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'ApnaPG',
                                    style: TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 13),

                            const Text(
                              'Sign Up',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkTextBlue,
                                letterSpacing: -0.6,
                              ),
                            ),

                            const SizedBox(height: 7),

                            const Text(
                              'Create your account to manage your PG',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // SIGN UP CARD
                    FadeTransition(
                      opacity: _formFade,
                      child: SlideTransition(
                        position: _formSlide,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.border.withOpacity(0.65),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withOpacity(0.055),
                                blurRadius: 28,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputField(
                                controller: nameController,
                                label: 'Full Name',
                                icon: Icons.person_outline_rounded,
                              ),

                              const SizedBox(height: 15),

                              _buildInputField(
                                controller: phoneController,
                                label: 'Phone Number',
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                              ),

                              const SizedBox(height: 15),

                              _buildInputField(
                                controller: emailController,
                                label: 'Email Address',
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                              ),

                              const SizedBox(height: 15),

                              _buildInputField(
                                controller: passwordController,
                                label: 'Password',
                                icon: Icons.lock_outline_rounded,
                                obscureText: !isPasswordVisible,
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      isPasswordVisible = !isPasswordVisible;
                                    });
                                  },
                                  icon: Icon(
                                    isPasswordVisible
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: AppColors.textSecondary,
                                    size: 20,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 15),

                              _buildInputField(
                                controller: confirmPasswordController,
                                label: 'Confirm Password',
                                icon: Icons.lock_outline_rounded,
                                obscureText: !isConfirmPasswordVisible,
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      isConfirmPasswordVisible =
                                      !isConfirmPasswordVisible;
                                    });
                                  },
                                  icon: Icon(
                                    isConfirmPasswordVisible
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: AppColors.textSecondary,
                                    size: 20,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 23),

                              // SIGN UP BUTTON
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
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryBlue
                                            .withOpacity(0.23),
                                        blurRadius: 15,
                                        offset: const Offset(0, 7),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: isSigningUp ? null : _signUp,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      foregroundColor: AppColors.white,
                                      disabledBackgroundColor:
                                      Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    child: isSigningUp
                                        ? const SizedBox(
                                      width: 21,
                                      height: 21,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                        AlwaysStoppedAnimation<Color>(
                                          AppColors.white,
                                        ),
                                      ),
                                    )
                                        : const Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Signup',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(width: 9),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 19,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // LOGIN SECTION INSIDE SIGN UP CARD
                              Center(
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment:
                                  WrapCrossAlignment.center,
                                  children: [
                                    const Text(
                                      'Already have an account?',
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
                                            const LoginScreen(),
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
                                        'Login',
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

                    const SizedBox(height: 25),

                    // DIVIDER WITH OR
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
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.border.withOpacity(0.65),
                                  ),
                                ),
                                child: const Text(
                                  'OR',
                                  style: TextStyle(
                                    color: AppColors.textLight,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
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

                          const SizedBox(height: 18),

                          // GOOGLE SIGN UP BUTTON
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

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // REUSABLE INPUT FIELD
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return SizedBox(
      height: 54,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.darkTextBlue,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          labelStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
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
            minHeight: 45,
          ),
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: const Color(0xFFF3FAFF),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: AppColors.border.withOpacity(0.65),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: AppColors.border.withOpacity(0.75),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: AppColors.primaryBlue,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================================
// ANIMATED WINDOW - SAME AS LOGIN SCREEN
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