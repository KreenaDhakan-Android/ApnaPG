import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';

class PanDetailsScreen extends StatefulWidget {
  final Map<String, String?> details;
  final String extractedText;

  const PanDetailsScreen({
    super.key,
    required this.details,
    required this.extractedText,
  });

  @override
  State<PanDetailsScreen> createState() => _PanDetailsScreenState();
}

class _PanDetailsScreenState extends State<PanDetailsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _fatherNameController;
  late final TextEditingController _dobController;
  late final TextEditingController _panNumberController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.details['name'] ?? '');

    _fatherNameController = TextEditingController(
      text: widget.details['fatherName'] ?? '',
    );

    _dobController = TextEditingController(
      text: widget.details['dateOfBirth'] ?? '',
    );

    _panNumberController = TextEditingController(
      text: widget.details['panNumber'] ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fatherNameController.dispose();
    _dobController.dispose();
    _panNumberController.dispose();
    super.dispose();
  }

  void _confirmAndContinue() {
    final Map<String, String?> updatedDetails = {
      'name': _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
      'fatherName': _fatherNameController.text.trim().isEmpty
          ? null
          : _fatherNameController.text.trim(),
      'dateOfBirth': _dobController.text.trim().isEmpty
          ? null
          : _dobController.text.trim(),
      'panNumber': _panNumberController.text.trim().isEmpty
          ? null
          : _panNumberController.text.trim().toUpperCase(),
    };

    Navigator.pop(context, updatedDetails);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        title: const Text(
          'PAN Card Details',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSuccessHeader(),
                    const SizedBox(height: 24),

                    const Text(
                      'Extracted Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Review the details extracted from the PAN card. '
                      'You can edit them if required.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildTextField(
                      label: 'Full Name',
                      hintText: 'Enter full name',
                      controller: _nameController,
                      icon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                    ),

                    const SizedBox(height: 16),

                    _buildTextField(
                      label: "Father's Name",
                      hintText: "Enter father's name",
                      controller: _fatherNameController,
                      icon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                    ),

                    const SizedBox(height: 16),

                    _buildTextField(
                      label: 'Date of Birth',
                      hintText: 'DD/MM/YYYY',
                      controller: _dobController,
                      icon: Icons.calendar_today_outlined,
                      keyboardType: TextInputType.datetime,
                    ),

                    const SizedBox(height: 16),

                    _buildTextField(
                      label: 'PAN Number',
                      hintText: 'ABCDE1234F',
                      controller: _panNumberController,
                      icon: Icons.badge_outlined,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 10,
                    ),

                    const SizedBox(height: 20),

                    _buildInfoCard(),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PAN Card Scanned',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Details were successfully extracted from your document.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hintText,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLength: maxLength,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: AppColors.primaryBlue, size: 21),
        counterText: '',
        filled: true,
        fillColor: AppColors.surface,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
        hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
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

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primaryBlue,
            size: 21,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Please verify the extracted information before continuing. '
              'You can edit any incorrect details above.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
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
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Confirm & Continue',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
