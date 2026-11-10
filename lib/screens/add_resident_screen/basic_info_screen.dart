import 'package:flutter/material.dart';
import 'package:apna_pg/screens/add_resident_screen/documents_screen.dart';
import 'package:apna_pg/core/constants/app_colors.dart';

class BasicInfoScreen extends StatefulWidget {
  final List<Map<String, dynamic>> pgs;

  const BasicInfoScreen({super.key, required this.pgs});

  @override
  State<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends State<BasicInfoScreen> {
  // ------------------------------------------------------------
  // CONTROLLERS
  // ------------------------------------------------------------

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _joiningDateController = TextEditingController();

  // ------------------------------------------------------------
  // DROPDOWN VALUES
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
    _joiningDateController.dispose();

    super.dispose();
  }

  // ------------------------------------------------------------
  // DATE PICKER - DATE OF BIRTH
  // ------------------------------------------------------------

  Future<void> _selectDateOfBirth() async {
    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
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
  // DATE PICKER - JOINING DATE
  // ------------------------------------------------------------

  Future<void> _selectJoiningDate() async {
    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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
        _joiningDateController.text =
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
    final String email = _emailController.text.trim();

    if (email.isEmpty) {
      _showMessage('Please enter email address');
      return;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showMessage('Please enter a valid email address');
      return;
    }

    if (_joiningDateController.text.trim().isEmpty) {
      _showMessage('Please select joining date');
      return;
    }

    final Map<String, dynamic> residentData = {
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': email,
      'dob': _dobController.text.trim(),
      'joining_date': _joiningDateController.text.trim(),
      'gender': _selectedGender,
    };

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DocumentsScreen(residentData: residentData, pgs: widget.pgs),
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
  // MESSAGE
  // ------------------------------------------------------------

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryBlue,
      ),
    );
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
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          filled: true,
          fillColor: const Color(0xFFF3FAFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.primaryBlue,
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DATE FIELD - DATE OF BIRTH
  // ------------------------------------------------------------

  Widget _dateField() {
    return SizedBox(
      height: 46,
      child: TextField(
        controller: _dobController,
        readOnly: true,
        onTap: _selectDateOfBirth,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'DD / MM / YYYY',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 17,
            color: AppColors.textSecondary,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          filled: true,
          fillColor: const Color(0xFFF3FAFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.primaryBlue,
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DATE FIELD - JOINING DATE
  // ------------------------------------------------------------

  Widget _joiningDateField() {
    return SizedBox(
      height: 46,
      child: TextField(
        controller: _joiningDateController,
        readOnly: true,
        onTap: _selectJoiningDate,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'DD / MM / YYYY',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
          suffixIcon: const Icon(
            Icons.calendar_today_outlined,
            size: 17,
            color: AppColors.textSecondary,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          filled: true,
          fillColor: const Color(0xFFF3FAFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.primaryBlue,
              width: 1.3,
            ),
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
  // CUSTOM DROPDOWN FIELD
  // ------------------------------------------------------------

  Widget _dropdownField({
    required String hintText,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return GestureDetector(
      onTap: () {
        _showDropdownOptions(
          title: hintText,
          items: items,
          selectedValue: value,
          onSelected: onChanged,
        );
      },
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3FAFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value ?? hintText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: value == null
                        ? AppColors.textLight
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DROPDOWN POPUP
  // ------------------------------------------------------------

  void _showDropdownOptions({
    required String title,
    required List<String> items,
    required String? selectedValue,
    required ValueChanged<String?> onSelected,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.25),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          elevation: 8,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 35,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: items.length,
                    separatorBuilder: (_, __) {
                      return const Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: AppColors.border,
                      );
                    },
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final bool isSelected = selectedValue == item;

                      return InkWell(
                        onTap: () {
                          onSelected(item);
                          Navigator.pop(dialogContext);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 20,
                                  color: AppColors.primaryBlue,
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
        );
      },
    );
  }

  // ------------------------------------------------------------
  // STEP INDICATOR
  // ------------------------------------------------------------

  Widget _buildStepIndicator() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        children: [
          Row(
            children: [
              _stepCircle(number: '1', isActive: true),
              Expanded(child: Container(height: 1.5, color: AppColors.border)),
              _stepCircle(number: '2', isActive: false),
              Expanded(child: Container(height: 1.5, color: AppColors.border)),
              _stepCircle(number: '3', isActive: false),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Basic Info',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              const Expanded(
                child: Text(
                  'Documents',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const Expanded(
                child: Text(
                  'Assign Room',
                  textAlign: TextAlign.right,
                  style: TextStyle(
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

  Widget _stepCircle({required String number, required bool isActive}) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryBlue : AppColors.border,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        number,
        style: TextStyle(
          color: isActive ? AppColors.textWhite : AppColors.textSecondary,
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

      // ----------------------------------------------------------
      // APP BAR
      // ----------------------------------------------------------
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: const Text(
          'Add Resident',
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ----------------------------------------------------------
      // BODY
      // ----------------------------------------------------------
      body: SafeArea(
        child: Column(
          children: [
            // ----------------------------------------------------
            // STEP INDICATOR
            // ----------------------------------------------------

            _buildStepIndicator(),

            // ----------------------------------------------------
            // FORM
            // ----------------------------------------------------
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ------------------------------------------------
                    // PERSONAL INFORMATION
                    // ------------------------------------------------

                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ------------------------------------------------
                    // FULL NAME
                    // ------------------------------------------------
                    _fieldLabel(title: 'Full Name'),

                    _textField(
                      controller: _nameController,
                      hintText: 'Enter full name',
                    ),

                    const SizedBox(height: 16),

                    // ------------------------------------------------
                    // MOBILE NUMBER
                    // ------------------------------------------------
                    _fieldLabel(title: 'Mobile Number'),

                    _textField(
                      controller: _phoneController,
                      hintText: 'Enter mobile number',
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: 16),

                    // ------------------------------------------------
                    // EMAIL ADDRESS
                    // ------------------------------------------------
                    _fieldLabel(title: 'Email Address'),

                    _textField(
                      controller: _emailController,
                      hintText: 'Enter email address',
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 16),

                    // ------------------------------------------------
                    // DATE OF BIRTH
                    // ------------------------------------------------
                    _fieldLabel(title: 'Date of Birth'),

                    _dateField(),

                    const SizedBox(height: 16),

                    // ------------------------------------------------
                    // JOINING DATE
                    // ------------------------------------------------
                    _fieldLabel(title: 'Joining Date'),

                    _joiningDateField(),

                    const SizedBox(height: 16),

                    // ------------------------------------------------
                    // GENDER
                    // ------------------------------------------------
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

                    // ------------------------------------------------
                    // NEXT BUTTON
                    // ------------------------------------------------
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
