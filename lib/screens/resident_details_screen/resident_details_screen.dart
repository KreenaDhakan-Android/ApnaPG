import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:apna_pg/core/constants/app_colors.dart';

class ResidentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> student;

  const ResidentDetailsScreen({super.key, required this.student});

  @override
  State<ResidentDetailsScreen> createState() => _ResidentDetailsScreenState();
}

class _ResidentDetailsScreenState extends State<ResidentDetailsScreen> {
  late Map<String, dynamic> _student;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _student = Map<String, dynamic>.from(widget.student);

    // AUTO-DETECT THE DATE OF JOINING WHEN IT IS NOT SAVED YET.
    if ('${_student['joiningDate'] ?? ''}'.trim().isEmpty) {
      _student['joiningDate'] = _currentDate();
    }
  }

  // ------------------------------------------------------------
  // HELPERS
  // ------------------------------------------------------------

  // Today's date in DD/MM/YYYY format.
  String _currentDate() {
    final DateTime now = DateTime.now();

    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';
  }

  // Current month in yyyy-MM format.
  String _currentMonthKey() {
    final DateTime now = DateTime.now();

    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  String _text(dynamic value, {String fallback = 'Not provided'}) {
    if (value == null || '$value'.trim().isEmpty) {
      return fallback;
    }

    return '$value'.trim();
  }

  String _money(dynamic value) {
    if (value == null || '$value'.trim().isEmpty) {
      return 'Not set';
    }

    final text = '$value'.trim();

    return text.startsWith('₹') ? text : '₹$text';
  }

  double? _toNumber(dynamic value) {
    if (value == null) return null;

    final cleaned = '$value'.replaceAll('₹', '').replaceAll(',', '').trim();

    if (cleaned.isEmpty) return null;

    return double.tryParse(cleaned);
  }

  // ------------------------------------------------------------
  // PAYMENT CALCULATIONS
  // ------------------------------------------------------------

  // Rent paid for the CURRENT month.
  // Reads the monthly payment record maintained by PaymentScreen.
  // If monthly records exist, a new month starts with zero paid.
  // Older records without monthly payment data use the aggregate fields.
  double _rentPaid() {
    final dynamic monthlyPayments = _student['monthlyRentPayments'];

    if (monthlyPayments is Map && monthlyPayments.isNotEmpty) {
      final dynamic currentMonthPayment = monthlyPayments[_currentMonthKey()];

      if (currentMonthPayment == null) return 0;

      if (currentMonthPayment is Map) {
        return _toNumber(
              currentMonthPayment['paid'] ??
                  currentMonthPayment['amount'] ??
                  currentMonthPayment['rentPaid'],
            ) ??
            0;
      }

      return _toNumber(currentMonthPayment) ?? 0;
    }

    return _toNumber(
          _student['rentPaid'] ??
              _student['paidRent'] ??
              _student['paidAmount'],
        ) ??
        0;
  }

  // Remaining rent = monthly rent - rent paid.
  double? _remainingAmount() {
    final double? rent = _toNumber(
      _student['rent'] ?? _student['monthlyRent'] ?? _student['rentAmount'],
    );

    if (rent == null) return null;

    final double remaining = rent - _rentPaid();

    return remaining > 0 ? remaining : 0;
  }

  // Security deposit already paid.
  // PaymentScreen manages and updates this amount.
  double _depositPaid() {
    return _toNumber(_student['depositPaid'] ?? _student['paidDeposit']) ?? 0;
  }

  // Remaining security deposit = total deposit - deposit paid.
  double? _remainingDeposit() {
    final double? deposit = _toNumber(
      _student['deposit'] ?? _student['depositAmount'],
    );

    if (deposit == null) return null;

    final double remaining = deposit - _depositPaid();

    return remaining > 0 ? remaining : 0;
  }

  // Total outstanding = remaining rent + remaining security deposit.
  double _totalOutstanding() {
    return (_remainingAmount() ?? 0) + (_remainingDeposit() ?? 0);
  }

  String _formatAmount(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }

    return name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : '?';
  }

  // ------------------------------------------------------------
  // IMAGE: CHANGE + VIEW
  // ------------------------------------------------------------

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (picked == null) return;
      if (!mounted) return;

      setState(() {
        _student['photoPath'] = picked.path;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not pick image')));
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_camera_outlined,
                  color: AppColors.primaryBlue,
                ),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.primaryBlue,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openBigImage(String photoPath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4,
              child: Image.file(
                File(photoPath),
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 64,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // EDIT SECTION SHEET
  // ------------------------------------------------------------

  Future<void> _editSection({
    required String title,
    required List<_EditField> fields,
  }) async {
    final Map<String, String>? result =
        await showModalBottomSheet<Map<String, String>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (ctx) {
            return _EditSheet(
              title: title,
              fields: fields,
              initialValues: {
                for (final f in fields)
                  f.key: (_student[f.key] ?? '').toString(),
              },
            );
          },
        );

    if (!mounted || result == null) return;

    setState(() {
      _student.addAll(result);
    });
  }

  // ------------------------------------------------------------
  // PROFILE HEADER
  // ------------------------------------------------------------

  Widget _buildProfileHeader() {
    final String name = _text(_student['name'], fallback: 'Unnamed Resident');
    final String phone = _text(_student['phone'], fallback: 'No phone number');

    final String photoPath = (_student['photoPath'] ?? '').toString();
    final bool hasPhoto = photoPath.isNotEmpty && File(photoPath).existsSync();

    final Widget initialsText = Text(
      _getInitials(_student['name']?.toString() ?? ''),
      style: const TextStyle(
        color: AppColors.primaryBlue,
        fontSize: 34,
        fontWeight: FontWeight.w800,
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            width: 110,
            height: 110,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: () {
                    if (hasPhoto) {
                      _openBigImage(photoPath);
                    } else {
                      _showImageSourceSheet();
                    }
                  },
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryBlue.withOpacity(0.20),
                          AppColors.primaryBlue.withOpacity(0.07),
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryBlue.withOpacity(0.25),
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: hasPhoto
                        ? ClipOval(
                            child: SizedBox.expand(
                              child: Image.file(
                                File(photoPath),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) {
                                  return Center(child: initialsText);
                                },
                              ),
                            ),
                          )
                        : initialsText,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: _showImageSourceSheet,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 16,
                        color: AppColors.textWhite,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.darkTextBlue,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  phone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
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
  // SECTION CARD
  // ------------------------------------------------------------

  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> rows,
    required VoidCallback onEdit,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryBlue, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkTextBlue,
                  ),
                ),
              ),
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.edit_outlined,
                    color: AppColors.primaryBlue,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          ...rows,
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // DETAIL ROW
  // ------------------------------------------------------------

  Widget _buildRow({
    required IconData icon,
    required String label,
    required String value,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: AppColors.primaryBlue),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final double? remaining = _remainingAmount();
    final double? remainingDeposit = _remainingDeposit();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _student);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'Resident Details',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.textWhite,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: Column(
              children: [
                _buildProfileHeader(),
                const SizedBox(height: 16),

                // PERSONAL INFORMATION
                _buildSection(
                  icon: Icons.person_outline_rounded,
                  title: 'Personal Information',
                  onEdit: () => _editSection(
                    title: 'Personal Information',
                    fields: const [
                      _EditField('name', 'Full Name', Icons.badge_outlined),
                      _EditField(
                        'phone',
                        'Mobile Number',
                        Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      _EditField('dob', 'Date of Birth', Icons.cake_outlined),
                      _EditField('gender', 'Gender', Icons.wc_outlined),
                    ],
                  ),
                  rows: [
                    _buildRow(
                      icon: Icons.badge_outlined,
                      label: 'Full Name',
                      value: _text(_student['name']),
                    ),
                    _buildRow(
                      icon: Icons.phone_outlined,
                      label: 'Mobile Number',
                      value: _text(_student['phone']),
                    ),
                    _buildRow(
                      icon: Icons.cake_outlined,
                      label: 'Date of Birth',
                      value: _text(_student['dob']),
                    ),
                    _buildRow(
                      icon: Icons.wc_outlined,
                      label: 'Gender',
                      value: _text(_student['gender']),
                      showDivider: false,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // STAY DETAILS
                _buildSection(
                  icon: Icons.meeting_room_outlined,
                  title: 'Stay Details',
                  onEdit: () => _editSection(
                    title: 'Stay Details',
                    fields: const [
                      _EditField('room', 'Room', Icons.meeting_room_outlined),
                      _EditField('bed', 'Bed', Icons.bed_outlined),
                      _EditField(
                        'joiningDate',
                        'Date of Joining (DD/MM/YYYY)',
                        Icons.event_available_outlined,
                      ),
                    ],
                  ),
                  rows: [
                    _buildRow(
                      icon: Icons.meeting_room_outlined,
                      label: 'Room',
                      value: _text(_student['room'], fallback: 'Not assigned'),
                    ),
                    _buildRow(
                      icon: Icons.bed_outlined,
                      label: 'Bed',
                      value: _text(_student['bed'], fallback: 'Not assigned'),
                    ),
                    _buildRow(
                      icon: Icons.event_available_outlined,
                      label: 'Date of Joining',
                      value: _text(_student['joiningDate']),
                      showDivider: false,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // PAYMENT DETAILS
                // Only monthly rent and security deposit are shown.
                // Actual payments are managed by the PaymentScreen.
                _buildSection(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Payment Details',
                  onEdit: () => _editSection(
                    title: 'Payment Details',
                    fields: const [
                      _EditField(
                        'rent',
                        'Monthly Rent',
                        Icons.currency_rupee_rounded,
                        keyboardType: TextInputType.number,
                      ),
                      _EditField(
                        'deposit',
                        'Total Security Deposit',
                        Icons.savings_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                  rows: [
                    _buildRow(
                      icon: Icons.currency_rupee_rounded,
                      label: 'Monthly Rent Set',
                      value: _money(
                        _student['rent'] ??
                            _student['monthlyRent'] ??
                            _student['rentAmount'],
                      ),
                    ),
                    _buildRow(
                      icon: Icons.savings_outlined,
                      label: 'Security Deposit Set',
                      value: _money(
                        _student['deposit'] ?? _student['depositAmount'],
                      ),
                      showDivider: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// EDIT FIELD MODEL
// ------------------------------------------------------------

class _EditField {
  final String key;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;

  const _EditField(
    this.key,
    this.label,
    this.icon, {
    this.keyboardType = TextInputType.text,
  });
}

// ------------------------------------------------------------
// EDIT SHEET (owns and disposes its own controllers)
// ------------------------------------------------------------

class _EditSheet extends StatefulWidget {
  final String title;
  final List<_EditField> fields;
  final Map<String, String> initialValues;

  const _EditSheet({
    required this.title,
    required this.fields,
    required this.initialValues,
  });

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();

    _controllers = {
      for (final f in widget.fields)
        f.key: TextEditingController(text: widget.initialValues[f.key] ?? ''),
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit ${widget.title}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.darkTextBlue,
              ),
            ),
            const SizedBox(height: 16),
            ...widget.fields.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: _controllers[f.key],
                  keyboardType: f.keyboardType,
                  decoration: InputDecoration(
                    labelText: f.label,
                    prefixIcon: Icon(f.icon, color: AppColors.primaryBlue),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.textWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, {
                    for (final f in widget.fields)
                      f.key: _controllers[f.key]!.text.trim(),
                  });
                },
                child: const Text(
                  'Save',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
