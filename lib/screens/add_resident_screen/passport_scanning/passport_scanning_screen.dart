import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../services/passport_ocr_service.dart';
import 'passport_details_screen.dart';

class PassportScanningScreen extends StatefulWidget {
  final String documentPath;

  const PassportScanningScreen({
    super.key,
    required this.documentPath,
  });

  @override
  State<PassportScanningScreen> createState() =>
      _PassportScanningScreenState();
}

class _PassportScanningScreenState
    extends State<PassportScanningScreen>
    with SingleTickerProviderStateMixin {
  late final PassportOcrService _ocrService;

  late AnimationController _animationController;
  late Animation<double> _scanAnimation;

  bool _isProcessing = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _ocrService = PassportOcrService();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _scanAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _animationController.repeat(
      reverse: true,
    );

    _processPassport();
  }

  Future<void> _processPassport() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final extractedText = await _ocrService.extractText(
        widget.documentPath,
      );

      if (!mounted) return;

      final details = _ocrService.extractPassportDetails(
        extractedText,
      );

      final result = await Navigator.push<Map<String, String?>>(
        context,
        MaterialPageRoute(
          builder: (context) => PassportDetailsScreen(
            details: details,
            extractedText: extractedText,
          ),
        ),
      );

      if (!mounted) return;

      if (result != null) {
        Navigator.pop(
          context,
          result,
        );
      } else {
        setState(() {
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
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
        elevation: 0,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'Scanning Passport',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              _buildHeader(),

              const SizedBox(height: 40),

              Expanded(
                child: _buildScanner(),
              ),

              const SizedBox(height: 20),

              if (_errorMessage != null) _buildError(),

              const SizedBox(height: 20),

              if (_isProcessing)
                _buildProcessingText()
              else
                _buildRetryButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          height: 72,
          width: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.public_rounded,
            color: AppColors.primaryBlue,
            size: 38,
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Reading Passport',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Please wait while we extract the passport details.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildScanner() {
    return Center(
      child: AnimatedBuilder(
        animation: _scanAnimation,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              maxWidth: 340,
            ),
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  margin: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 90,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),

                if (_isProcessing)
                  Positioned(
                    left: 28,
                    right: 28,
                    top: 30 + (_scanAnimation.value * 140),
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.5,
                            ),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProcessingText() {
    return Column(
      children: [
        const CircularProgressIndicator(
          color: AppColors.primaryBlue,
          strokeWidth: 2.5,
        ),

        const SizedBox(height: 14),

        const Text(
          'Extracting passport information...',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'This may take a few seconds',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.red,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              _errorMessage ?? 'Unable to scan passport.',
              style: const TextStyle(
                color: Colors.red,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetryButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _processPassport,
        icon: const Icon(
          Icons.refresh_rounded,
        ),
        label: const Text(
          'Try Again',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}