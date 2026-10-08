import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/signup_screen/signup_screen.dart';

class LoginScreen extends StatefulWidget {
const LoginScreen({super.key});

@override
State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
final TextEditingController _emailController = TextEditingController();
final TextEditingController _passwordController = TextEditingController();

bool _obscurePassword = true;

@override
void dispose() {
_emailController.dispose();
_passwordController.dispose();
super.dispose();
}

void _handleLogin() {
FocusScope.of(context).unfocus();

if (_emailController.text.trim().isEmpty ||
_passwordController.text.trim().isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Please enter your email/mobile number and password'),
),
);
return;
}

// Add your login authentication logic here.
}

void _handleForgotPassword() {
// Add your forgot password navigation/logic here.
}

void _handleGoogleLogin() {
// Add your Google login authentication logic here.
}

void _handleSignup() {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) => const SignupScreen(),
),
);
}

@override
Widget build(BuildContext context) {
final Size screenSize = MediaQuery.sizeOf(context);

return Scaffold(
backgroundColor: AppColors.white,
resizeToAvoidBottomInset: true,
body: Container(
width: double.infinity,
height: double.infinity,
color: AppColors.white,
child: SafeArea(
child: SingleChildScrollView(
physics: const BouncingScrollPhysics(),
child: ConstrainedBox(
constraints: BoxConstraints(
minHeight:
screenSize.height -
MediaQuery.of(context).padding.top -
MediaQuery.of(context).padding.bottom,
),
child: IntrinsicHeight(
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
// ==================================================
// MAIN LOGIN CONTENT
// ==================================================
Expanded(
child: Center(
child: Padding(
padding: const EdgeInsets.symmetric(horizontal: 28),
child: Column(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.center,
children: [
// ==================================================
// APP LOGO
// ==================================================
Container(
width: screenSize.width * 0.27,
height: screenSize.width * 0.27,
padding: const EdgeInsets.all(11),
decoration: BoxDecoration(
color: AppColors.white,
shape: BoxShape.circle,
boxShadow: [
BoxShadow(
color: AppColors.primaryBlue.withValues(
alpha: 0.12,
),
blurRadius: 20,
spreadRadius: 1,
offset: const Offset(0, 6),
),
],
),
child: Image.asset(
'assets/images/app_logo.png',
fit: BoxFit.contain,
),
),

const SizedBox(height: 12),

// ==================================================
// LOGIN TITLE
// ==================================================
const Text(
'Welcome Back!',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 26,
fontWeight: FontWeight.w800,
color: AppColors.darkTextBlue,
letterSpacing: -0.3,
),
),

const SizedBox(height: 5),

Text(
'Login to manage your PG with ease',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 13,
fontWeight: FontWeight.w500,
color: AppColors.darkTextBlue.withValues(
alpha: 0.55,
),
),
),

const SizedBox(height: 18),

// ==================================================
// LOGIN FORM CARD
// ==================================================
Container(
width: double.infinity,
padding: const EdgeInsets.symmetric(
horizontal: 18,
vertical: 15,
),
decoration: BoxDecoration(
color: AppColors.white,
borderRadius: BorderRadius.circular(18),
border: Border.all(
color: AppColors.primaryBlue.withValues(
alpha: 0.08,
),
),
boxShadow: [
BoxShadow(
color: AppColors.primaryBlue.withValues(
alpha: 0.08,
),
blurRadius: 25,
offset: const Offset(0, 10),
),
],
),
child: Column(
children: [
// ==================================================
// EMAIL / MOBILE FIELD
// ==================================================
_LoginTextField(
controller: _emailController,
hintText: 'Email / Mobile Number',
prefixIcon: Icons.person_outline_rounded,
keyboardType: TextInputType.emailAddress,
textInputAction: TextInputAction.next,
),

const SizedBox(height: 10),

// ==================================================
// PASSWORD FIELD
// ==================================================
_LoginTextField(
controller: _passwordController,
hintText: 'Password',
prefixIcon: Icons.lock_outline_rounded,
obscureText: _obscurePassword,
textInputAction: TextInputAction.done,
onSubmitted: (_) => _handleLogin(),
suffixIcon: IconButton(
onPressed: () {
setState(() {
_obscurePassword =
!_obscurePassword;
});
},
icon: Icon(
_obscurePassword
? Icons.visibility_outlined
    : Icons.visibility_off_outlined,
color: AppColors.darkTextBlue
    .withValues(alpha: 0.65),
size: 20,
),
),
),

const SizedBox(height: 8),

// ==================================================
// FORGOT PASSWORD
// ==================================================
Align(
alignment: Alignment.centerRight,
child: GestureDetector(
onTap: _handleForgotPassword,
child: const Text(
'Forgot Password?',
textAlign: TextAlign.right,
style: TextStyle(
fontSize: 12,
fontWeight: FontWeight.w600,
color: AppColors.brightBlue,
),
),
),
),

const SizedBox(height: 13),

// ==================================================
// LOGIN BUTTON
// ==================================================
SizedBox(
width: double.infinity,
height: 47,
child: ElevatedButton(
onPressed: _handleLogin,
style: ElevatedButton.styleFrom(
backgroundColor:
AppColors.primaryBlue,
foregroundColor: AppColors.white,
elevation: 4,
shadowColor: AppColors.primaryBlue
    .withValues(alpha: 0.25),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(
10,
),
),
),
child: const Text(
'Login',
style: TextStyle(
fontSize: 15,
fontWeight: FontWeight.w700,
letterSpacing: 0.2,
),
),
),
),

const SizedBox(height: 13),

// ==================================================
// OR DIVIDER
// ==================================================
Row(
children: [
Expanded(
child: Container(
height: 1,
color: AppColors.darkTextBlue
    .withValues(alpha: 0.10),
),
),
Padding(
padding: const EdgeInsets.symmetric(
horizontal: 12,
),
child: Text(
'OR',
style: TextStyle(
fontSize: 11,
fontWeight: FontWeight.w600,
color: AppColors.darkTextBlue
    .withValues(alpha: 0.45),
),
),
),
Expanded(
child: Container(
height: 1,
color: AppColors.darkTextBlue
    .withValues(alpha: 0.10),
),
),
],
),

const SizedBox(height: 13),

// ==================================================
// GOOGLE LOGIN BUTTON
// ==================================================
SizedBox(
width: double.infinity,
height: 45,
child: OutlinedButton(
onPressed: _handleGoogleLogin,
style: OutlinedButton.styleFrom(
foregroundColor:
AppColors.darkTextBlue,
backgroundColor: AppColors.white,
side: BorderSide(
color: AppColors.darkTextBlue
    .withValues(alpha: 0.15),
),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(
10,
),
),
),
child: Row(
mainAxisAlignment:
MainAxisAlignment.center,
children: [
Image.asset(
'assets/images/google_logo.png',
width: 20,
height: 20,
fit: BoxFit.contain,
errorBuilder:
(context, error, stackTrace) {
return const Icon(
Icons
    .account_circle_outlined,
size: 20,
color: AppColors
    .darkTextBlue,
);
},
),
const SizedBox(width: 10),
const Text(
'Continue with Google',
style: TextStyle(
fontSize: 14,
fontWeight: FontWeight.w600,
),
),
],
),
),
),

const SizedBox(height: 13),

// ==================================================
// NEW USER / SIGNUP
// ==================================================
Row(
mainAxisAlignment:
MainAxisAlignment.center,
children: [
Text(
'New to ApnaPG? ',
style: TextStyle(
fontSize: 12,
fontWeight: FontWeight.w500,
color: AppColors.darkTextBlue
    .withValues(alpha: 0.55),
),
),
GestureDetector(
onTap: _handleSignup,
child: const Text(
'Create Account',
style: TextStyle(
fontSize: 12,
fontWeight: FontWeight.w700,
color: AppColors.brightBlue,
),
),
),
],
),
],
),
),
],
),
),
),
),

// ==================================================
// BOTTOM MOUNTAIN + IMAGE
// FULL SCREEN WIDTH
// ==================================================
SizedBox(
height: screenSize.height * 0.27,
width: screenSize.width,
child: Stack(
children: [
Positioned.fill(
child: CustomPaint(
painter: LoginBottomPainter(),
),
),
Positioned.fill(
child: Image.asset(
'assets/images/login_bottom_image.png',
fit: BoxFit.contain,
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
),
),
);
}
}

// ============================================================================
// LOGIN TEXT FIELD
// ============================================================================

class _LoginTextField extends StatelessWidget {
final TextEditingController controller;
final String hintText;
final IconData prefixIcon;
final Widget? suffixIcon;
final bool obscureText;
final TextInputType? keyboardType;
final TextInputAction? textInputAction;
final ValueChanged<String>? onSubmitted;

const _LoginTextField({
required this.controller,
required this.hintText,
required this.prefixIcon,
this.suffixIcon,
this.obscureText = false,
this.keyboardType,
this.textInputAction,
this.onSubmitted,
});

@override
Widget build(BuildContext context) {
return Container(
height: 50,
decoration: BoxDecoration(
color: AppColors.white,
borderRadius: BorderRadius.circular(11),
border: Border.all(
color: AppColors.primaryBlue.withValues(alpha: 0.15),
width: 1,
),
boxShadow: [
BoxShadow(
color: AppColors.primaryBlue.withValues(alpha: 0.035),
blurRadius: 8,
offset: const Offset(0, 3),
),
],
),
child: TextField(
controller: controller,
obscureText: obscureText,
keyboardType: keyboardType,
textInputAction: textInputAction ?? TextInputAction.next,
onSubmitted: onSubmitted,
style: const TextStyle(
fontSize: 14,
fontWeight: FontWeight.w500,
color: AppColors.darkTextBlue,
),
decoration: InputDecoration(
border: InputBorder.none,
isCollapsed: false,
contentPadding: const EdgeInsets.symmetric(
horizontal: 12,
vertical: 14,
),
prefixIcon: Icon(
prefixIcon,
color: AppColors.darkTextBlue.withValues(alpha: 0.65),
size: 20,
),
suffixIcon: suffixIcon,
hintText: hintText,
hintStyle: TextStyle(
fontSize: 13,
fontWeight: FontWeight.w500,
color: AppColors.darkTextBlue.withValues(alpha: 0.45),
),
),
),
);
}
}

// ============================================================================
// BOTTOM BACKGROUND WAVE
// ============================================================================

class LoginBottomPainter extends CustomPainter {
@override
void paint(Canvas canvas, Size size) {
final Paint lightBluePaint = Paint()
..color = AppColors.primaryBlue.withValues(alpha: 0.08)
..style = PaintingStyle.fill;

final Path lightBluePath = Path();

lightBluePath.moveTo(0, size.height * 0.55);

lightBluePath.cubicTo(
size.width * 0.16,
size.height * 0.42,
size.width * 0.29,
size.height * 0.61,
size.width * 0.43,
size.height * 0.56,
);

lightBluePath.cubicTo(
size.width * 0.60,
size.height * 0.50,
size.width * 0.70,
size.height * 0.35,
size.width * 0.84,
size.height * 0.49,
);

lightBluePath.cubicTo(
size.width * 0.91,
size.height * 0.56,
size.width * 0.96,
size.height * 0.53,
size.width,
size.height * 0.47,
);

lightBluePath.lineTo(size.width, size.height);

lightBluePath.lineTo(0, size.height);

lightBluePath.close();

canvas.drawPath(lightBluePath, lightBluePaint);

final Paint secondWavePaint = Paint()
..color = AppColors.primaryBlue.withValues(alpha: 0.045)
..style = PaintingStyle.fill;

final Path secondWavePath = Path();

secondWavePath.moveTo(0, size.height * 0.70);

secondWavePath.cubicTo(
size.width * 0.20,
size.height * 0.53,
size.width * 0.34,
size.height * 0.77,
size.width * 0.51,
size.height * 0.66,
);

secondWavePath.cubicTo(
size.width * 0.68,
size.height * 0.56,
size.width * 0.81,
size.height * 0.53,
size.width,
size.height * 0.63,
);

secondWavePath.lineTo(size.width, size.height);

secondWavePath.lineTo(0, size.height);

secondWavePath.close();

canvas.drawPath(secondWavePath, secondWavePaint);
}

@override
bool shouldRepaint(covariant CustomPainter oldDelegate) {
return false;
}
}
