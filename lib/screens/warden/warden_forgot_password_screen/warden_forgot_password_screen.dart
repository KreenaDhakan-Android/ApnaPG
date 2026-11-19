
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';

class WardenForgotPasswordScreen extends StatefulWidget {
  const WardenForgotPasswordScreen({super.key});

  @override
  State<WardenForgotPasswordScreen> createState() =>
      _WardenForgotPasswordScreenState();
}

class _WardenForgotPasswordScreenState
    extends State<WardenForgotPasswordScreen> {

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController otpController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  final TextEditingController confirmPasswordController =
  TextEditingController();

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
    super.dispose();
  }

  // SEND RESET OTP
  Future<void> _sendOtp() async {
    FocusScope.of(context).unfocus();

    final email = emailController.text.trim();

    if (email.isEmpty) {
      _showMessage('Please enter your email address');
      return;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email)) {
      _showMessage('Please enter a valid email address');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.forgotPassword(email: email);

      if (!mounted) return;

      setState(() {
        currentStep = 1;
      });

      _showMessage('OTP sent successfully to your email');
    } catch (e) {
      if (!mounted) return;

      _showMessage(_errorMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // VERIFY RESET OTP
  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();

    final email = emailController.text.trim();
    final otp = otpController.text.trim();

    if (otp.isEmpty) {
      _showMessage('Please enter the OTP');
      return;
    }

    if (otp.length != 4) {
      _showMessage('Please enter a valid 4-digit OTP');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiService.verifyResetOtp(
        email: email,
        otp: otp,
      );

      if (!mounted) return;

      final data = response['data'];

      if (data is! Map || data['reset_token'] == null) {
        throw Exception('Reset token not received from server');
      }

      resetToken = data['reset_token'].toString();

      setState(() {
        currentStep = 2;
      });

      _showMessage('OTP verified successfully');
    } catch (e) {
      if (!mounted) return;

      _showMessage(_errorMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // RESET PASSWORD
  Future<void> _resetPassword() async {
    FocusScope.of(context).unfocus();

    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (password.isEmpty) {
      _showMessage('Please enter your new password');
      return;
    }

    if (password.length < 8) {
      _showMessage('Password must contain at least 8 characters');
      return;
    }

    if (confirmPassword.isEmpty) {
      _showMessage('Please confirm your password');
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Passwords do not match');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await ApiService.resetPassword(
        resetToken: resetToken,
        newPassword: password,
        confirmPassword: confirmPassword,
      );

      if (!mounted) return;

      _showMessage('Password reset successfully');

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      _showMessage(_errorMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // RESEND OTP
  Future<void> _resendOtp() async {
    otpController.clear();
    await _sendOtp();
  }

  // SHOW MESSAGE
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primaryBlue,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(
        icon,
        color: AppColors.primaryBlue,
        size: 21,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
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

  // MAIN BUTTON
  Widget _actionButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.white,
          disabledBackgroundColor:
          AppColors.primaryBlue.withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 2,
        ),
        child: isLoading
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // STEP INDICATOR
  Widget _stepIndicator() {
    final labels = ['Email', 'Verify OTP', 'New Password'];

    return Row(
      children: List.generate(3, (index) {
        final isCompleted = index <= currentStep;

        return Expanded(
          child: Column(
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? AppColors.primaryBlue
                      : const Color(0xFFE3ECF7),
                ),
                alignment: Alignment.center,
                child: Icon(
                  index < currentStep
                      ? Icons.check
                      : Icons.circle,
                  size: index < currentStep ? 17 : 10,
                  color: isCompleted
                      ? Colors.white
                      : AppColors.textLight,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                labels[index],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isCompleted
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isCompleted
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

  // STEP CONTENT
  Widget _stepContent() {
    if (currentStep == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Forgot Password?',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: AppColors.darkTextBlue,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Enter your registered email address. '
                'We will send you an OTP to reset your password.',
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 25),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: _inputDecoration(
              label: 'Email Address',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 25),
          _actionButton(
            text: 'Send OTP',
            onPressed: _sendOtp,
          ),
        ],
      );
    }

    if (currentStep == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Verify OTP',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: AppColors.darkTextBlue,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Enter the 4-digit OTP sent to your registered email address.',
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            emailController.text.trim(),
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            maxLength: 4,
            decoration: _inputDecoration(
              label: 'Enter OTP',
              icon: Icons.lock_clock_outlined,
            ).copyWith(counterText: ''),
          ),
          const SizedBox(height: 12),
          _actionButton(
            text: 'Verify OTP',
            onPressed: _verifyOtp,
          ),
          const SizedBox(height: 15),
          Center(
            child: TextButton(
              onPressed: isLoading ? null : _resendOtp,
              child: const Text(
                'Resend OTP',
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Create New Password',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: AppColors.darkTextBlue,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'Enter your new password and confirm it to update your account.',
          style: TextStyle(
            fontSize: 13,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 25),

        TextField(
          controller: passwordController,
          obscureText: !isPasswordVisible,
          decoration: _inputDecoration(
            label: 'New Password',
            icon: Icons.lock_outline_rounded,
            suffix: IconButton(
              onPressed: () {
                setState(() {
                  isPasswordVisible = !isPasswordVisible;
                });
              },
              icon: Icon(
                isPasswordVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        TextField(
          controller: confirmPasswordController,
          obscureText: !isConfirmPasswordVisible,
          decoration: _inputDecoration(
            label: 'Confirm New Password',
            icon: Icons.lock_outline_rounded,
            suffix: IconButton(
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
              ),
            ),
          ),
        ),

        const SizedBox(height: 25),

        _actionButton(
          text: 'Reset Password',
          onPressed: _resetPassword,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.darkTextBlue,
          ),
          onPressed: () {
            if (currentStep > 0) {
              setState(() {
                if (currentStep == 2) {
                  resetToken = '';
                }
                currentStep--;
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
          child: Column(
            children: [
              Container(
                height: 75,
                width: 75,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.09),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_reset_rounded,
                  color: AppColors.primaryBlue,
                  size: 39,
                ),
              ),

              const SizedBox(height: 30),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.border.withOpacity(0.65),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.06),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _stepIndicator(),
                    const SizedBox(height: 32),
                    _stepContent(),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'APNAPG',
                style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Your PG life, made simpler.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
