import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class PassportDetailsScreen extends StatefulWidget {
  final Map<String, String?> details;
  final String extractedText;

  const PassportDetailsScreen({
    super.key,
    required this.details,
    required this.extractedText,
  });

  @override
  State<PassportDetailsScreen> createState() =>
      _PassportDetailsScreenState();
}

class _PassportDetailsScreenState
    extends State<PassportDetailsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _passportNumberController;
  late final TextEditingController _dateOfBirthController;
  late final TextEditingController _nationalityController;
  late final TextEditingController _genderController;
  late final TextEditingController _dateOfIssueController;
  late final TextEditingController _dateOfExpiryController;
  late final TextEditingController _placeOfBirthController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.details['name'] ?? '',
    );

    _passportNumberController = TextEditingController(
      text: widget.details['passportNumber'] ?? '',
    );

    _dateOfBirthController = TextEditingController(
      text: widget.details['dateOfBirth'] ?? '',
    );

    _nationalityController = TextEditingController(
      text: widget.details['nationality'] ?? '',
    );

    _genderController = TextEditingController(
      text: widget.details['gender'] ?? '',
    );

    _dateOfIssueController = TextEditingController(
      text: widget.details['dateOfIssue'] ?? '',
    );

    _dateOfExpiryController = TextEditingController(
      text: widget.details['dateOfExpiry'] ?? '',
    );

    _placeOfBirthController = TextEditingController(
      text: widget.details['placeOfBirth'] ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passportNumberController.dispose();
    _dateOfBirthController.dispose();
    _nationalityController.dispose();
    _genderController.dispose();
    _dateOfIssueController.dispose();
    _dateOfExpiryController.dispose();
    _placeOfBirthController.dispose();

    super.dispose();
  }

  void _confirmAndContinue() {
    Navigator.pop(
      context,
      {
        'name': _nameController.text.trim(),
        'passportNumber': _passportNumberController.text.trim(),
        'dateOfBirth': _dateOfBirthController.text.trim(),
        'nationality': _nationalityController.text.trim(),
        'gender': _genderController.text.trim(),
        'dateOfIssue': _dateOfIssueController.text.trim(),
        'dateOfExpiry': _dateOfExpiryController.text.trim(),
        'placeOfBirth': _placeOfBirthController.text.trim(),
      },
    );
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
          'Passport Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  10,
                  20,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSuccessHeader(),

                    const SizedBox(height: 20),

                    _buildInfoCard(),

                    const SizedBox(height: 24),

                    _buildSectionTitle('Personal Information'),

                    const SizedBox(height: 12),

                    _buildTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      icon: Icons.person_outline_rounded,
                    ),

                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _passportNumberController,
                      label: 'Passport Number',
                      icon: Icons.badge_outlined,
                    ),

                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _dateOfBirthController,
                      label: 'Date of Birth',
                      icon: Icons.cake_outlined,
                    ),

                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _nationalityController,
                      label: 'Nationality',
                      icon: Icons.flag_outlined,
                    ),

                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _genderController,
                      label: 'Gender',
                      icon: Icons.wc_outlined,
                    ),

                    const SizedBox(height: 24),

                    _buildSectionTitle('Passport Information'),

                    const SizedBox(height: 12),

                    _buildTextField(
                      controller: _dateOfIssueController,
                      label: 'Date of Issue',
                      icon: Icons.event_available_outlined,
                    ),

                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _dateOfExpiryController,
                      label: 'Date of Expiry',
                      icon: Icons.event_busy_outlined,
                    ),

                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _placeOfBirthController,
                      label: 'Place of Birth',
                      icon: Icons.location_on_outlined,
                    ),
                  ],
                ),
              ),
            ),

            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessHeader() {
    return Row(
      children: [
        Container(
          height: 52,
          width: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.primaryBlue,
            size: 30,
          ),
        ),

        const SizedBox(width: 14),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Passport Scanned',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Review the extracted details before continuing.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.primaryBlue,
            size: 20,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'OCR automatically reads the passport. '
                  'Please verify the information and edit any '
                  'incorrect values before continuing.',
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: AppColors.primaryBlue,
          size: 21,
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        20,
        12,
        20,
        16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _confirmAndContinue,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text(
            'Confirm & Continue',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}