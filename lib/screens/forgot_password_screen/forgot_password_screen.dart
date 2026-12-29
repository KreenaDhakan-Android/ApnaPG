import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final List<TextEditingController> otpDigitControllers =
  List.generate(4, (index) => TextEditingController());

  final List<FocusNode> otpFocusNodes =
  List.generate(4, (index) => FocusNode());

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int currentStep = 0;
  bool isLoading = false;

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  String resetToken = '';

  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    for (var controller in otpDigitControllers) {
      controller.dispose();
    }

    for (var node in otpFocusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  // SHOW MESSAGE

  void showMessage(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Colors.red.shade600
            : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // STEP 1: SEND OTP

  Future<void> sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.forgotPassword(
        email: emailController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        currentStep = 1;
      });

      showMessage(
        'If a verified account exists, an OTP has been sent to your email.',
        isError: false,
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // STEP 2: VERIFY OTP

  Future<void> verifyOtp() async {
    if (otpController.text.trim().length != 4) {
      showMessage('Please enter a valid 4-digit OTP.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiService.verifyResetOtp(
        email: emailController.text.trim(),
        otp: otpController.text.trim(),
      );

      if (!mounted) return;

      resetToken = response['data']['reset_token'];

      setState(() {
        currentStep = 2;
      });

      showMessage(
        'OTP verified successfully.',
        isError: false,
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // STEP 3: RESET PASSWORD

  Future<void> resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.resetPassword(
        resetToken: resetToken,
        newPassword: passwordController.text,
        confirmPassword: confirmPasswordController.text,
      );

      if (!mounted) return;

      showMessage(
        'Password reset successfully. Please login with your new password.',
        isError: false,
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // RESEND OTP

  Future<void> resendOtp() async {
    otpController.clear();

    for (var controller in otpDigitControllers) {
      controller.clear();
    }

    FocusScope.of(context).unfocus();

    await sendOtp();
  }

  // UPDATE COMBINED OTP VALUE

  void updateOtp() {
    otpController.text = otpDigitControllers
        .map((controller) => controller.text)
        .join();
  }

  // BUILD FOUR SEPARATE OTP BOXES

  Widget buildOtpFields() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return Padding(
          padding: EdgeInsets.only(
            right: index == 3 ? 0 : 12,
          ),
          child: SizedBox(
            width: 58,
            height: 58,
            child: TextField(
              controller: otpDigitControllers[index],
              focusNode: otpFocusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 1,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextBlue,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Color(0xFFB8CDE5),
                    width: 1.2,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Color(0xFFB8CDE5),
                    width: 1.2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: AppColors.primaryBlue,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (value) {
                updateOtp();

                if (value.isNotEmpty) {
                  if (index < 3) {
                    FocusScope.of(context).requestFocus(
                      otpFocusNodes[index + 1],
                    );
                  } else {
                    otpFocusNodes[index].unfocus();
                  }
                } else {
                  if (index > 0) {
                    FocusScope.of(context).requestFocus(
                      otpFocusNodes[index - 1],
                    );
                  }
                }

                setState(() {});
              },
            ),
          ),
        );
      }),
    );
  }

  // BUILD STEP INDICATOR

  Widget buildStepIndicator() {
    final steps = ['Email', 'Verify OTP', 'New Password'];

    return Row(
      children: List.generate(steps.length, (index) {
        final isCompleted = index < currentStep;
        final isCurrent = index == currentStep;

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: index == 0
                        ? const SizedBox()
                        : Container(
                      height: 2,
                      color: index <= currentStep
                          ? AppColors.primaryBlue
                          : AppColors.border,
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted || isCurrent
                          ? AppColors.primaryBlue
                          : AppColors.white,
                      border: Border.all(
                        color: isCompleted || isCurrent
                            ? AppColors.primaryBlue
                            : AppColors.border,
                      ),
                    ),
                    child: Icon(
                      isCompleted ? Icons.check : Icons.circle,
                      size: isCompleted ? 18 : 10,
                      color: isCompleted || isCurrent
                          ? AppColors.white
                          : AppColors.textLight,
                    ),
                  ),
                  Expanded(
                    child: index == steps.length - 1
                        ? const SizedBox()
                        : Container(
                      height: 2,
                      color: index < currentStep
                          ? AppColors.primaryBlue
                          : AppColors.border,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                steps[index],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isCurrent
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isCurrent || isCompleted
                      ? AppColors.primaryBlue
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // REUSABLE TEXT FIELD

  Widget buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.darkTextBlue,
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          maxLength: maxLength,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.darkTextBlue,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
            prefixIcon: Icon(
              icon,
              color: AppColors.primaryBlue,
            ),
            suffixIcon: suffixIcon,
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFF3FAFF),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: AppColors.primaryBlue,
                width: 1.5,
              ),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  // REUSABLE BUTTON

  Widget buildButton({
    required String title,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColors.primaryBlue,
              AppColors.darkBlue,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withOpacity(0.22),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: AppColors.white,
            shadowColor: Colors.transparent,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: isLoading
              ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // BUILD CURRENT STEP

  Widget buildCurrentStep() {
    if (currentStep == 0) {
      return Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildTextField(
              label: 'Email address',
              hint: 'Enter your registered email',
              controller: emailController,
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Please enter your email address';
                }

                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(email)) {
                  return 'Please enter a valid email address';
                }

                return null;
              },
            ),
            const SizedBox(height: 25),
            buildButton(
              title: 'Send OTP',
              onPressed: sendOtp,
            ),
          ],
        ),
      );
    }

    if (currentStep == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter OTP',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.darkTextBlue,
            ),
          ),
          const SizedBox(height: 10),
          buildOtpFields(),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: isLoading ? null : resendOtp,
              child: const Text(
                'Resend OTP',
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          buildButton(
            title: 'Verify OTP',
            onPressed: verifyOtp,
          ),
        ],
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTextField(
            label: 'New password',
            hint: 'Enter new password',
            controller: passwordController,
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
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textSecondary,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a new password';
              }

              if (value.length < 8) {
                return 'Password must contain at least 8 characters';
              }

              return null;
            },
          ),
          const SizedBox(height: 20),
          buildTextField(
            label: 'Confirm password',
            hint: 'Re-enter new password',
            controller: confirmPasswordController,
            icon: Icons.lock_reset_rounded,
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
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textSecondary,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }

              if (value != passwordController.text) {
                return 'Passwords do not match';
              }

              return null;
            },
          ),
          const SizedBox(height: 25),
          buildButton(
            title: 'Reset Password',
            onPressed: resetPassword,
          ),
        ],
      ),
    );
  }

  // GET DESCRIPTION FOR CURRENT STEP

  String get stepDescription {
    switch (currentStep) {
      case 0:
        return 'Enter the email address associated with your ApnaPG account and we will send you an OTP.';

      case 1:
        return 'Enter the 4-digit OTP sent to ${emailController.text.trim()} to verify your email address.';

      default:
        return 'Create a strong new password for your ApnaPG account.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9FF),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.darkTextBlue,
          ),
        ),
      ),
      body: Container(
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
        child: Stack(
          children: [
            Positioned(
              top: 35,
              right: -55,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryBlue.withOpacity(0.035),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              left: -65,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryBlue.withOpacity(0.04),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 25, 24, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryBlue.withOpacity(0.10),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withOpacity(0.10),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          currentStep == 0
                              ? Icons.lock_reset_rounded
                              : currentStep == 1
                              ? Icons.mark_email_read_outlined
                              : Icons.password_rounded,
                          size: 52,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: Text(
                        currentStep == 0
                            ? 'Forgot Password?'
                            : currentStep == 1
                            ? 'Verify Your Email'
                            : 'Create New Password',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkTextBlue,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      stepDescription,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 30),
                    buildStepIndicator(),
                    const SizedBox(height: 35),
                    buildCurrentStep(),
                    const SizedBox(height: 25),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Back to Login',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}