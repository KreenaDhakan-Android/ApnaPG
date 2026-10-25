
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/add_resident_screen/aadhaar_card_scanning/aadhaar_details_screen.dart';
import 'package:apna_pg/services/aadhaar_ocr_service.dart';

class AadhaarScanningScreen extends StatefulWidget {
  const AadhaarScanningScreen({super.key, required this.documentPath});

  final String documentPath;

  @override
  State<AadhaarScanningScreen> createState() => _AadhaarScanningScreenState();
}

class _AadhaarScanningScreenState extends State<AadhaarScanningScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scanAnimation;

  final AadhaarOcrService _ocrService = AadhaarOcrService();

  bool _isProcessing = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanAnimation = Tween<double>(begin: 0.15, end: 0.85).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _processAadhaar();
  }

  Future<void> _processAadhaar() async {
    try {
      // Read actual text from the selected Aadhaar image or PDF.
      final String extractedText = await _ocrService.extractText(
        widget.documentPath,
      );

      debugPrint('================ FINAL OCR TEXT ================');
      debugPrint(extractedText);
      debugPrint('=================================================');

      if (!mounted) return;

      // Extract structured Aadhaar details from OCR text.
      final Map<String, String?> details =
      _ocrService.extractAadhaarDetails(extractedText);

      debugPrint('================ EXTRACTED DETAILS ================');
      debugPrint('Name: ${details['name']}');
      debugPrint('DOB: ${details['dateOfBirth']}');
      debugPrint('Gender: ${details['gender']}');
      debugPrint('Aadhaar: ${details['aadhaarNumber']}');
      debugPrint('Address: ${details['address']}');
      debugPrint('===================================================');

      if (!mounted) return;

      _animationController.stop();

      final Map<String, String?>? result =
      await Navigator.push<Map<String, String?>>(
        context,
        MaterialPageRoute(
          builder: (context) => AadhaarDetailsScreen(
            details: details,
            extractedText: extractedText,
          ),
        ),
      );

      if (!mounted) return;

      if (result != null) {
        Navigator.pop(context, result);
      }
    } catch (e, stackTrace) {
      debugPrint('================ AADHAAR OCR ERROR ================');
      debugPrint('$e');
      debugPrint('$stackTrace');
      debugPrint('=====================================================');

      if (!mounted) return;

      _animationController.stop();

      setState(() {
        _isProcessing = false;
        _errorMessage = 'OCR Error: $e';
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Aadhaar Verification'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: _isProcessing
                            ? Colors.grey.shade300
                            : AppColors.primaryBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 50),

              const Text(
                'Scanning Aadhaar',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                _errorMessage ??
                    'We are extracting information from your Aadhaar card.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: _errorMessage != null
                      ? Colors.red
                      : AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 40),

              Container(
                width: double.infinity,
                height: 230,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 260,
                      height: 155,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primaryBlue.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 55,
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.person,
                              size: 32,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 110,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: 85,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: 125,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  width: 100,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // FIXED SCANNING ANIMATION
                    // Positioned is now directly inside Stack.
                    Positioned(
                      left: 35,
                      right: 35,
                      top: 0,
                      bottom: 0,
                      child: AnimatedBuilder(
                        animation: _scanAnimation,
                        builder: (context, child) {
                          return Align(
                            alignment: Alignment(
                              0,
                              (_scanAnimation.value * 2) - 1,
                            ),
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryBlue.withValues(
                                      alpha: 0.4,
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
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              if (_isProcessing)
                const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.primaryBlue,
                  ),
                )
              else
                const Icon(
                  Icons.error_outline_rounded,
                  size: 30,
                  color: Colors.red,
                ),

              const SizedBox(height: 18),

              Text(
                _isProcessing ? 'Please wait...' : 'Scanning failed',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),

              const Spacer(),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primaryBlue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your Aadhaar details will be shown for review after scanning.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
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
    );
  }
}
