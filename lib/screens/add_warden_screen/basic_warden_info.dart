
import 'package:flutter/material.dart';
import 'package:apna_pg/screens/add_warden_screen/warden_document_screen.dart';
import 'package:apna_pg/core/constants/app_colors.dart';

class BasicWardenInfo extends StatefulWidget {
  final int pgId;

  const BasicWardenInfo({
    super.key,
    required this.pgId,
  });

  @override
  State<BasicWardenInfo> createState() => _BasicWardenInfoState();
}

class _BasicWardenInfoState extends State<BasicWardenInfo> {
  // ------------------------------------------------------------
  // CONTROLLERS
  // ------------------------------------------------------------

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  // ------------------------------------------------------------
  // GENDER VALUES
  // ------------------------------------------------------------

  String? _selectedGender;

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];

  // ------------------------------------------------------------
  // DISPOSE
  // ------------------------------------------------------------

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dobController.dispose();

    super.dispose();
  }

  // ------------------------------------------------------------
  // DATE PICKER
  // ------------------------------------------------------------

  Future<void> _selectDateOfBirth() async {
    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: AppColors.textWhite,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      setState(() {
        _dobController.text =
        '${selectedDate.day.toString().padLeft(2, '0')} / '
            '${selectedDate.month.toString().padLeft(2, '0')} / '
            '${selectedDate.year}';
      });
    }
  }

  // ------------------------------------------------------------
  // NEXT BUTTON
  // ------------------------------------------------------------

  Future<void> _goToNextStep() async {
    final Map<String, dynamic> wardenData = {
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'dob': _dobController.text.trim(),
      'gender': _selectedGender,
    };

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WardenDocumentScreen(
          wardenData: wardenData,
          pgId: widget.pgId,
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    if (result != null) {
      Navigator.pop(context, result);
    }
  }

  // ------------------------------------------------------------
  // REQUIRED LABEL
  // ------------------------------------------------------------

  Widget _fieldLabel({required String title, bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // INPUT DECORATION (shared by text + date field)
  // ------------------------------------------------------------

  InputDecoration _inputDecoration({
    required String hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: AppColors.textLight,
      ),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.border,
          width: 1,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.border,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.primaryBlue,
          width: 1.3,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // TEXT FIELD
  // ------------------------------------------------------------

  Widget _textField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return SizedBox(
      height: 46,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        decoration: _inputDecoration(hintText: hintText),
      ),
    );
  }

  // ------------------------------------------------------------
  // DATE FIELD
  // ------------------------------------------------------------

  Widget _dateField() {
    return SizedBox(
      height: 46,
      child: TextField(
        controller: _dobController,
        readOnly: true,
        onTap: _selectDateOfBirth,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        decoration: _inputDecoration(
          hintText: 'DD / MM / YYYY',
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 17,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // GENDER RADIO BUTTONS
  // ------------------------------------------------------------

  Widget _genderRadioGroup({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Row(
      children: items.map((item) {
        final bool isSelected = value == item;

        return Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => onChanged(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 22,
                    color: isSelected
                        ? AppColors.primaryBlue
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ------------------------------------------------------------
  // STEP INDICATOR (Basic Info -> Documents -> Work Details)
  // ------------------------------------------------------------

  Widget _buildStepIndicator() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        children: [
          Row(
            children: [
              _stepCircle(
                number: '1',
                isActive: true,
                isCompleted: false,
              ),
              Expanded(
                child: Container(
                  height: 1.5,
                  color: AppColors.border,
                ),
              ),
              _stepCircle(
                number: '2',
                isActive: false,
                isCompleted: false,
              ),
              Expanded(
                child: Container(
                  height: 1.5,
                  color: AppColors.border,
                ),
              ),
              _stepCircle(
                number: '3',
                isActive: false,
                isCompleted: false,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Basic Info',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Documents',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Work Details',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // STEP CIRCLE
  // ------------------------------------------------------------

  Widget _stepCircle({
    required String number,
    required bool isActive,
    required bool isCompleted,
  }) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: isActive || isCompleted
            ? AppColors.primaryBlue
            : AppColors.border,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: isCompleted
          ? const Icon(
        Icons.check_rounded,
        color: AppColors.textWhite,
        size: 17,
      )
          : Text(
        number,
        style: TextStyle(
          color: isActive
              ? AppColors.textWhite
              : AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
          ),
        ),
        title: const Text(
          'Add Warden',
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // BODY
      body: SafeArea(
        child: Column(
          children: [
            _buildStepIndicator(),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // FULL NAME
                    _fieldLabel(title: 'Full Name'),
                    _textField(
                      controller: _nameController,
                      hintText: 'Enter full name',
                    ),

                    const SizedBox(height: 16),

                    // MOBILE NUMBER
                    _fieldLabel(title: 'Mobile Number'),
                    _textField(
                      controller: _phoneController,
                      hintText: 'Enter mobile number',
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: 16),

                    // EMAIL ADDRESS
                    _fieldLabel(title: 'Email Address'),
                    _textField(
                      controller: _emailController,
                      hintText: 'Enter email address',
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 16),

                    // DATE OF BIRTH
                    _fieldLabel(title: 'Date of Birth'),
                    _dateField(),

                    const SizedBox(height: 16),

                    // GENDER
                    _fieldLabel(title: 'Gender'),
                    _genderRadioGroup(
                      value: _selectedGender,
                      items: _genderOptions,
                      onChanged: (value) {
                        setState(() {
                          _selectedGender = value;
                        });
                      },
                    ),

                    const SizedBox(height: 22),

                    // NEXT BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: _goToNextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.textWhite,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: const Text(
                          'Next',
                          style: TextStyle(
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
