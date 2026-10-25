import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';

class AddWardenScreen extends StatefulWidget {
  final List<String> pgOptions;

  const AddWardenScreen({
    super.key,
    required this.pgOptions,
  });

  @override
  State<AddWardenScreen> createState() => _AddWardenScreenState();
}

class _AddWardenScreenState extends State<AddWardenScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  int _currentStep = 0;

  String? _selectedPg;
  String? _selectedFloor;
  DateTime? _joiningDate;

  final List<String> _floorOptions = [
    'Ground Floor',
    '1st Floor',
    '2nd Floor',
    '3rd Floor',
    '4th Floor',
  ];

  final Map<String, bool> _permissions = {
    'Student Management': true,
    'Room Management': true,
    'Attendance Management': true,
    'Complaint Management': true,
    'Visitor Management': true,
    'Maintenance Management': true,
    'View Payment Details': false,
  };

  static const Color _lightBlue = Color(0xFFEFF6FF);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // DATE PICKER
  // ------------------------------------------------------------

  Future<void> _pickJoiningDate() async {
    final DateTime now = DateTime.now();

    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _joiningDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primaryBlue,
              surface: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      setState(() {
        _joiningDate = date;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // ------------------------------------------------------------
  // NEXT / SAVE
  // ------------------------------------------------------------

  void _continue() {
    if (_currentStep == 0) {
      if (!_formKey.currentState!.validate()) return;
    }

    if (_currentStep == 1) {
      if (_selectedPg == null) {
        _showMessage('Please select a PG.');
        return;
      }

      if (_selectedFloor == null) {
        _showMessage('Please select an assigned floor.');
        return;
      }

      if (_joiningDate == null) {
        _showMessage('Please select the joining date.');
        return;
      }

      if (!_permissions.values.any((value) => value)) {
        _showMessage('Select at least one responsibility.');
        return;
      }
    }

    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else {
      _saveWarden();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _saveWarden() {
    final String name = _nameController.text.trim();
    final String phone = _phoneController.text.trim();

    final bool duplicate = _currentWardenExists(phone);

    if (duplicate) {
      _showMessage(
        'A warden with this mobile number already exists in this form.',
      );
      return;
    }

    final List<String> selectedPermissions = _permissions.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    final Map<String, dynamic> newWarden = {
      'name': name,
      'phone': phone,
      'email': _emailController.text.trim(),
      'pg': _selectedPg!,
      'floor': _selectedFloor!,
      'students': 0,
      'status': 'Active',
      'permissions': selectedPermissions,
      'joiningDate': _joiningDate!,
    };

    Navigator.pop(context, newWarden);
  }

  bool _currentWardenExists(String phone) {
    // The parent screen should also check existing phone numbers
    // when connected to persistent storage.
    return false;
  }

  // ------------------------------------------------------------
  // INPUT DECORATION
  // ------------------------------------------------------------

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        size: 21,
        color: AppColors.textSecondary,
      ),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.primaryBlue,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
          decoration: _decoration(
            hint: hint,
            icon: icon,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // SECTION HEADER
  // ------------------------------------------------------------

  Widget _sectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: _lightBlue,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: AppColors.primaryBlue,
            size: 24,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // STEP 1: PERSONAL DETAILS
  // ------------------------------------------------------------

  Widget _personalDetails() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            title: 'Personal Details',
            subtitle: 'Enter the warden’s contact information.',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 28),

          Center(
            child: Column(
              children: [
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _lightBlue,
                    border: Border.all(
                      color: AppColors.primaryBlue.withValues(alpha: 0.25),
                      width: 2,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 49,
                        color: AppColors.primaryBlue.withValues(alpha: 0.65),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 2,
                        child: Container(
                          height: 33,
                          width: 33,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 3,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 11),
                Text(
                  'Profile Photo',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Optional',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          _field(
            label: 'Full Name *',
            hint: 'Enter full name',
            controller: _nameController,
            icon: Icons.person_outline_rounded,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter the warden name';
              }

              if (value.trim().length < 2) {
                return 'Enter a valid name';
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          _field(
            label: 'Mobile Number *',
            hint: 'Enter 10-digit mobile number',
            controller: _phoneController,
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null ||
                  !RegExp(r'^[6-9]\d{9}$').hasMatch(value.trim())) {
                return 'Enter a valid 10-digit mobile number';
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          _field(
            label: 'Email Address *',
            hint: 'Enter email address',
            controller: _emailController,
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null ||
                  !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(value.trim())) {
                return 'Enter a valid email address';
              }

              return null;
            },
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // STEP 2: PG ASSIGNMENT AND PERMISSIONS
  // ------------------------------------------------------------

  Widget _assignmentDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          title: 'PG Assignment',
          subtitle: 'Assign a property, floor, and responsibilities.',
          icon: Icons.apartment_rounded,
        ),

        const SizedBox(height: 27),

        _formLabel('Select PG *'),
        const SizedBox(height: 9),

        DropdownButtonFormField<String>(
          initialValue: _selectedPg,
          isExpanded: true,
          decoration: _decoration(
            hint: 'Choose PG',
            icon: Icons.apartment_rounded,
          ),
          items: widget.pgOptions.map((pg) {
            return DropdownMenuItem<String>(
              value: pg,
              child: Text(
                pg,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedPg = value;
            });
          },
        ),

        const SizedBox(height: 21),

        _formLabel('Assigned Floor *'),
        const SizedBox(height: 9),

        DropdownButtonFormField<String>(
          initialValue: _selectedFloor,
          isExpanded: true,
          decoration: _decoration(
            hint: 'Choose floor',
            icon: Icons.layers_outlined,
          ),
          items: _floorOptions.map((floor) {
            return DropdownMenuItem<String>(
              value: floor,
              child: Text(
                floor,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedFloor = value;
            });
          },
        ),

        const SizedBox(height: 21),

        _formLabel('Joining Date *'),
        const SizedBox(height: 9),

        InkWell(
          onTap: _pickJoiningDate,
          borderRadius: BorderRadius.circular(13),
          child: InputDecorator(
            decoration: _decoration(
              hint: 'Select joining date',
              icon: Icons.calendar_month_outlined,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _joiningDate == null
                        ? 'Select joining date'
                        : _formatDate(_joiningDate!),
                    style: TextStyle(
                      fontSize: 13,
                      color: _joiningDate == null
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 29),

        Divider(color: AppColors.border),

        const SizedBox(height: 23),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                color: _lightBlue,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                Icons.admin_panel_settings_outlined,
                color: AppColors.primaryBlue,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Responsibilities & Permissions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Select the modules this warden can access.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 17),

        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: _permissions.keys.map((permission) {
              final bool selected = _permissions[permission] ?? false;

              return Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: selected ? _lightBlue : AppColors.surface,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: selected
                        ? AppColors.primaryBlue.withValues(alpha: 0.22)
                        : AppColors.border,
                  ),
                ),
                child: CheckboxListTile(
                  value: selected,
                  onChanged: (value) {
                    setState(() {
                      _permissions[permission] = value ?? false;
                    });
                  },
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 1,
                  ),
                  dense: true,
                  activeColor: AppColors.primaryBlue,
                  checkboxShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    permission,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _formLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  // ------------------------------------------------------------
  // STEP 3: REVIEW
  // ------------------------------------------------------------

  Widget _reviewDetails() {
    final List<String> selectedPermissions = _permissions.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          title: 'Review Details',
          subtitle: 'Check the information before saving.',
          icon: Icons.fact_check_outlined,
        ),

        const SizedBox(height: 25),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withValues(alpha: 0.16),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                height: 75,
                width: 75,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    _nameController.text.trim().isEmpty
                        ? 'W'
                        : _nameController.text
                        .trim()
                        .substring(0, 1)
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 13),

              Text(
                _nameController.text.trim(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 7),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.apartment_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _selectedPg ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Warden Account • Active',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 23),

        Row(
          children: [
            Icon(
              Icons.contact_page_outlined,
              size: 20,
              color: AppColors.primaryBlue,
            ),
            const SizedBox(width: 9),
            Text(
              'Contact & Assignment',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 13),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _reviewRow(
                'Mobile',
                _phoneController.text.trim(),
                Icons.phone_outlined,
              ),
              _reviewRow(
                'Email',
                _emailController.text.trim(),
                Icons.email_outlined,
              ),
              _reviewRow(
                'Assigned Floor',
                _selectedFloor ?? '',
                Icons.layers_outlined,
              ),
              _reviewRow(
                'Joining Date',
                _formatDate(_joiningDate!),
                Icons.calendar_month_outlined,
                isLast: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 23),

        Row(
          children: [
            Icon(
              Icons.admin_panel_settings_outlined,
              size: 21,
              color: AppColors.primaryBlue,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Selected Permissions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: _lightBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${selectedPermissions.length} selected',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 13),

        if (selectedPermissions.isEmpty)
          Text(
            'No permissions selected.',
            style: TextStyle(color: AppColors.textSecondary),
          )
        else
          ...selectedPermissions.map((permission) {
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      color: _lightBlue,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: AppColors.primaryBlue,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      permission,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _lightBlue,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: AppColors.primaryBlue.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: AppColors.primaryBlue,
                size: 21,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Confirm the details before adding this warden '
                      'to the current list.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reviewRow(
      String label,
      String value,
      IconData icon, {
        bool isLast = false,
      }) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: isLast ? 0 : 17,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: _lightBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 17,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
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
  // BUILD STEP
  // ------------------------------------------------------------

  Widget _buildStep() {
    switch (_currentStep) {
      case 0:
        return _personalDetails();
      case 1:
        return _assignmentDetails();
      default:
        return _reviewDetails();
    }
  }

  // ------------------------------------------------------------
  // STEP INDICATOR
  // ------------------------------------------------------------

  Widget _buildStepIndicator() {
    final List<String> labels = [
      'Personal',
      'Assignment',
      'Review',
    ];

    final List<IconData> icons = [
      Icons.person_outline_rounded,
      Icons.apartment_rounded,
      Icons.fact_check_outlined,
    ];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: List.generate(3, (index) {
          final bool completed = index <= _currentStep;
          final bool current = index == _currentStep;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          color: completed
                              ? AppColors.primaryBlue
                              : AppColors.background,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: completed
                                ? AppColors.primaryBlue
                                : AppColors.border,
                            width: current ? 2 : 1,
                          ),
                        ),
                        child: Icon(
                          index < _currentStep
                              ? Icons.check_rounded
                              : icons[index],
                          size: 20,
                          color: completed
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: current
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: completed
                              ? AppColors.primaryBlue
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < 2)
                  Container(
                    height: 2,
                    width: 15,
                    margin: const EdgeInsets.only(
                      left: 2,
                      right: 2,
                      bottom: 23,
                    ),
                    decoration: BoxDecoration(
                      color: index < _currentStep
                          ? AppColors.primaryBlue
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ------------------------------------------------------------
  // ADD WARDEN SCREEN UI
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 18,
        title: const Text(
          'Add Warden',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildStepIndicator(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.035),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: _buildStep(),
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(16, 13, 16, 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.border),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.035),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _currentStep--;
                          });
                        },
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                        ),
                        label: const Text('Back'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryBlue,
                          minimumSize: const Size(0, 50),
                          side: BorderSide(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],

                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _continue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 50),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              _currentStep == 2
                                  ? 'Confirm & Save'
                                  : 'Continue',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _currentStep == 2
                                ? Icons.check_circle_outline_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}