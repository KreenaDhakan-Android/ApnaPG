import 'dart:async';

import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/services/pan_ocr_service.dart';
import 'package:apna_pg/screens/add_resident_screen/pan_card_scanning/pan_details_screen.dart';

class PanScanningScreen extends StatefulWidget {
final String documentPath;

const PanScanningScreen({
super.key,
required this.documentPath,
});

@override
State<PanScanningScreen> createState() => _PanScanningScreenState();
}

class _PanScanningScreenState extends State<PanScanningScreen>
with SingleTickerProviderStateMixin {
late AnimationController _scanController;

final PanOcrService _ocrService = PanOcrService();

bool _isProcessing = true;
String? _errorMessage;

@override
void initState() {
super.initState();

_scanController = AnimationController(
vsync: this,
duration: const Duration(seconds: 2),
)..repeat();

_processPan();
}

// ------------------------------------------------------------
// PROCESS PAN
// ------------------------------------------------------------

Future<void> _processPan() async {
try {
debugPrint(
'============= PAN SCANNING START =============',
);

debugPrint(
'PAN DOCUMENT PATH: ${widget.documentPath}',
);

final String extractedText =
await _ocrService.extractText(
widget.documentPath,
);

debugPrint(
'============= PAN OCR TEXT =============',
);
debugPrint(extractedText);
debugPrint(
'=========================================',
);

final Map<String, String?> details =
_ocrService.extractPanDetails(
extractedText,
);

debugPrint(
'============= PAN DETAILS =============',
);
debugPrint(
'Name: ${details['name']}',
);
debugPrint(
'Father Name: ${details['fatherName']}',
);
debugPrint(
'DOB: ${details['dateOfBirth']}',
);
debugPrint(
'PAN Number: ${details['panNumber']}',
);
debugPrint(
'=======================================',
);

if (!mounted) {
return;
}

setState(() {
_isProcessing = false;
});

final result = await Navigator.push(
context,
MaterialPageRoute(
builder: (context) => PanDetailsScreen(
details: details,
extractedText: extractedText,
),
),
);

if (!mounted) {
return;
}

if (result != null) {
Navigator.pop(
context,
result,
);
}
} catch (e, stackTrace) {
debugPrint(
'============= PAN SCANNING ERROR =============',
);
debugPrint(e.toString());
debugPrint(stackTrace.toString());
debugPrint(
'===============================================',
);

if (!mounted) {
return;
}

setState(() {
_isProcessing = false;
_errorMessage = 'OCR Error: $e';
});
}
}

// ------------------------------------------------------------
// RETRY
// ------------------------------------------------------------

void _retryScanning() {
setState(() {
_isProcessing = true;
_errorMessage = null;
});

_scanController.repeat();

_processPan();
}

// ------------------------------------------------------------
// BUILD
// ------------------------------------------------------------

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: AppColors.background,
appBar: AppBar(
backgroundColor: AppColors.surface,
elevation: 0,
centerTitle: true,
leading: IconButton(
icon: const Icon(
Icons.arrow_back_rounded,
color: AppColors.textPrimary,
),
onPressed: () {
Navigator.pop(context);
},
),
title: const Text(
'PAN Verification',
style: TextStyle(
color: AppColors.textPrimary,
fontSize: 18,
fontWeight: FontWeight.w700,
),
),
),
body: SafeArea(
child: _errorMessage != null
? _buildErrorView()
    : _buildScanningView(),
),
);
}

// ------------------------------------------------------------
// SCANNING VIEW
// ------------------------------------------------------------

Widget _buildScanningView() {
return SingleChildScrollView(
padding: const EdgeInsets.symmetric(
horizontal: 24,
vertical: 28,
),
child: Column(
children: [
_buildProgressIndicator(),

const SizedBox(height: 36),

const Text(
'Scanning PAN Card',
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.w700,
color: AppColors.textPrimary,
),
),

const SizedBox(height: 10),

Text(
_isProcessing
? 'Please wait while we read your PAN card details'
    : 'PAN card scanned successfully',
textAlign: TextAlign.center,
style: const TextStyle(
fontSize: 14,
color: AppColors.textSecondary,
height: 1.5,
),
),

const SizedBox(height: 36),

_buildScanningCard(),

const SizedBox(height: 32),

_buildInformationBox(),
],
),
);
}

// ------------------------------------------------------------
// PROGRESS INDICATOR
// ------------------------------------------------------------

Widget _buildProgressIndicator() {
return Row(
children: [
_buildProgressItem(
icon: Icons.check_rounded,
label: 'Document',
isCompleted: true,
isActive: false,
),
_buildProgressLine(),
_buildProgressItem(
icon: Icons.document_scanner_rounded,
label: 'Scanning',
isCompleted: false,
isActive: true,
),
_buildProgressLine(),
_buildProgressItem(
icon: Icons.fact_check_outlined,
label: 'Review',
isCompleted: false,
isActive: false,
),
],
);
}

Widget _buildProgressItem({
required IconData icon,
required String label,
required bool isCompleted,
required bool isActive,
}) {
final Color circleColor = isCompleted || isActive
? AppColors.primaryBlue
    : AppColors.border;

final Color iconColor = isCompleted || isActive
? Colors.white
    : AppColors.textLight;

final Color textColor = isCompleted || isActive
? AppColors.textPrimary
    : AppColors.textLight;

return Column(
mainAxisSize: MainAxisSize.min,
children: [
Container(
width: 42,
height: 42,
decoration: BoxDecoration(
color: circleColor,
shape: BoxShape.circle,
),
child: Icon(
icon,
size: 20,
color: iconColor,
),
),
const SizedBox(height: 8),
Text(
label,
style: TextStyle(
fontSize: 11,
fontWeight: isActive || isCompleted
? FontWeight.w600
    : FontWeight.w500,
color: textColor,
),
),
],
);
}

Widget _buildProgressLine() {
return Expanded(
child: Container(
height: 2,
margin: const EdgeInsets.only(
bottom: 24,
left: 8,
right: 8,
),
color: const Color(0xFFEFF6FF),
),
);
}

// ------------------------------------------------------------
// SCANNING CARD
// ------------------------------------------------------------

Widget _buildScanningCard() {
return Container(
width: double.infinity,
height: 310,
decoration: BoxDecoration(
color: AppColors.surface,
borderRadius: BorderRadius.circular(20),
border: Border.all(
color: AppColors.border,
),
boxShadow: [
BoxShadow(
color: Colors.black.withValues(alpha: 0.04),
blurRadius: 15,
offset: const Offset(0, 5),
),
],
),
child: Stack(
alignment: Alignment.center,
children: [
// PAN card illustration
Container(
width: 270,
height: 170,
decoration: BoxDecoration(
color: AppColors.background,
borderRadius: BorderRadius.circular(14),
border: Border.all(
color: const Color(0xFFEFF6FF),
width: 1.5,
),
),
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Container(
width: 34,
height: 34,
decoration: const BoxDecoration(
color: Color(0xFFEFF6FF),
shape: BoxShape.circle,
),
child: const Icon(
Icons.account_balance_rounded,
size: 18,
color: AppColors.primaryBlue,
),
),
const SizedBox(width: 10),
const Expanded(
child: Text(
'INCOME TAX DEPARTMENT',
style: TextStyle(
fontSize: 9,
fontWeight: FontWeight.w700,
color: AppColors.textPrimary,
),
),
),
],
),

const SizedBox(height: 18),

_buildFakeLine(
width: 150,
),

const SizedBox(height: 8),

_buildFakeLine(
width: 120,
),

const SizedBox(height: 8),

_buildFakeLine(
width: 90,
),

const Spacer(),

Align(
alignment: Alignment.centerRight,
child: Container(
width: 90,
height: 20,
decoration: BoxDecoration(
color: const Color(0xFFEFF6FF),
borderRadius: BorderRadius.circular(4),
),
),
),
],
),
),
),

// Scan frame
Positioned.fill(
child: Padding(
padding: const EdgeInsets.symmetric(
horizontal: 24,
vertical: 45,
),
child: CustomPaint(
painter: _ScanFramePainter(),
),
),
),

// Animated scanning line
if (_isProcessing)
AnimatedBuilder(
animation: _scanController,
builder: (context, child) {
return Positioned(
top: 55 + (_scanController.value * 195),
left: 38,
right: 38,
child: Container(
height: 2,
decoration: BoxDecoration(
color: AppColors.primaryBlue,
boxShadow: [
BoxShadow(
color: AppColors.primaryBlue.withValues(
alpha: 0.35,
),
blurRadius: 8,
spreadRadius: 2,
),
],
),
),
);
},
),

// Processing indicator
Positioned(
bottom: 22,
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
if (_isProcessing)
const SizedBox(
width: 18,
height: 18,
child: CircularProgressIndicator(
strokeWidth: 2,
color: AppColors.primaryBlue,
),
)
else
const Icon(
Icons.check_circle_rounded,
size: 20,
color: Colors.green,
),
const SizedBox(width: 8),
Text(
_isProcessing
? 'Reading PAN details...'
    : 'Scan complete',
style: const TextStyle(
fontSize: 13,
fontWeight: FontWeight.w600,
color: AppColors.textSecondary,
),
),
],
),
),
],
),
);
}

// ------------------------------------------------------------
// FAKE PAN LINE
// ------------------------------------------------------------

Widget _buildFakeLine({
required double width,
}) {
return Container(
width: width,
height: 7,
decoration: BoxDecoration(
color: AppColors.border,
borderRadius: BorderRadius.circular(10),
),
);
}

// ------------------------------------------------------------
// INFORMATION BOX
// ------------------------------------------------------------

Widget _buildInformationBox() {
return Container(
width: double.infinity,
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: const Color(0xFFEFF6FF),
borderRadius: BorderRadius.circular(14),
),
child: Row(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Container(
width: 34,
height: 34,
decoration: const BoxDecoration(
color: Colors.white,
shape: BoxShape.circle,
),
child: const Icon(
Icons.info_outline_rounded,
size: 19,
color: AppColors.primaryBlue,
),
),
const SizedBox(width: 12),
const Expanded(
child: Text(
'Your PAN details will be extracted automatically and shown for review after scanning.',
style: TextStyle(
fontSize: 13,
color: AppColors.textSecondary,
height: 1.5,
),
),
),
],
),
);
}

// ------------------------------------------------------------
// ERROR VIEW
// ------------------------------------------------------------

Widget _buildErrorView() {
return Center(
child: SingleChildScrollView(
padding: const EdgeInsets.all(24),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Container(
width: 72,
height: 72,
decoration: BoxDecoration(
color: Colors.red.withValues(alpha: 0.10),
shape: BoxShape.circle,
),
child: const Icon(
Icons.error_outline_rounded,
size: 38,
color: Colors.red,
),
),

const SizedBox(height: 20),

const Text(
'PAN Scanning Failed',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 22,
fontWeight: FontWeight.w700,
color: AppColors.textPrimary,
),
),

const SizedBox(height: 10),

Text(
_errorMessage ?? 'Unable to read the PAN card.',
textAlign: TextAlign.center,
style: const TextStyle(
fontSize: 14,
color: AppColors.textSecondary,
height: 1.5,
),
),

const SizedBox(height: 28),

SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton.icon(
onPressed: _retryScanning,
style: ElevatedButton.styleFrom(
backgroundColor: AppColors.primaryBlue,
foregroundColor: Colors.white,
elevation: 0,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
icon: const Icon(
Icons.refresh_rounded,
),
label: const Text(
'Try Again',
style: TextStyle(
fontSize: 15,
fontWeight: FontWeight.w600,
),
),
),
),

const SizedBox(height: 12),

SizedBox(
width: double.infinity,
height: 52,
child: OutlinedButton(
onPressed: () {
Navigator.pop(context);
},
style: OutlinedButton.styleFrom(
foregroundColor: AppColors.primaryBlue,
side: const BorderSide(
color: AppColors.primaryBlue,
),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
child: const Text(
'Go Back',
style: TextStyle(
fontSize: 15,
fontWeight: FontWeight.w600,
),
),
),
),
],
),
),
);
}

// ------------------------------------------------------------
// DISPOSE
// ------------------------------------------------------------

@override
void dispose() {
_scanController.dispose();
_ocrService.dispose();

super.dispose();
}
}

// --------------------------------------------------------------
// SCAN FRAME PAINTER
// --------------------------------------------------------------

class _ScanFramePainter extends CustomPainter {
@override
void paint(
Canvas canvas,
Size size,
) {
final Paint paint = Paint()
..color = AppColors.primaryBlue
..strokeWidth = 3
..style = PaintingStyle.stroke
..strokeCap = StrokeCap.round;

const double cornerLength = 24;

// Top-left
canvas.drawLine(
const Offset(0, cornerLength),
const Offset(0, 0),
paint,
);

canvas.drawLine(
const Offset(0, 0),
const Offset(cornerLength, 0),
paint,
);

// Top-right
canvas.drawLine(
Offset(
size.width - cornerLength,
0,
),
Offset(
size.width,
0,
),
paint,
);

canvas.drawLine(
Offset(
size.width,
0,
),
Offset(
size.width,
cornerLength,
),
paint,
);

// Bottom-left
canvas.drawLine(
Offset(
0,
size.height - cornerLength,
),
Offset(
0,
size.height,
),
paint,
);

canvas.drawLine(
Offset(
0,
size.height,
),
Offset(
cornerLength,
size.height,
),
paint,
);

// Bottom-right
canvas.drawLine(
Offset(
size.width - cornerLength,
size.height,
),
Offset(
size.width,
size.height,
),
paint,
);

canvas.drawLine(
Offset(
size.width,
size.height - cornerLength,
),
Offset(
size.width,
size.height,
),
paint,
);
}

@override
bool shouldRepaint(
covariant CustomPainter oldDelegate,
) {
return false;
}
}
