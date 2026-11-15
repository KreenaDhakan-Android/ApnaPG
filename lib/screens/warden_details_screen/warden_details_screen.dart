
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:apna_pg/core/constants/app_colors.dart';

class WardenDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> warden;
  final List<String> floorOptions;

  const WardenDetailsScreen({
    super.key,
    required this.warden,
    this.floorOptions = const [],
  });

  @override
  State<WardenDetailsScreen> createState() => _WardenDetailsScreenState();
}

class _WardenDetailsScreenState extends State<WardenDetailsScreen> {
  late Map<String, dynamic> _warden;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _warden = Map<String, dynamic>.from(widget.warden);

    // Map backend fields to the keys used by this screen.
    _warden['name'] ??= _warden['full_name'];
    _warden['dob'] ??= _warden['date_of_birth'];
    _warden['joiningDate'] ??= _warden['joining_date'];
    _warden['salary'] ??= _warden['monthly_salary'];
    _warden['documentPath'] ??= _warden['document_path'];
    _warden['documentType'] ??= _warden['document_type'];
    _warden['documentName'] ??= _warden['document_name'];
    _warden['documentDetails'] ??= _warden['document_details'];
    _warden['photoPath'] ??= _warden['photo_path'];
    _warden['shiftStart'] ??= _warden['shift_start'];
    _warden['shiftEnd'] ??= _warden['shift_end'];
    _warden['salaryDay'] ??= _warden['salary_day'];

    // The API returns username as the warden's email.
    _warden['username'] ??=
        _warden['login_username'] ?? _warden['email'];

    // Normalize floors returned by the API.
    _warden['floors'] = _parseFloors(_warden['floors']);

    // Keep a display value for the existing floor UI.
    _warden['floor'] = _floorDisplayValue();

    // Working days are returned as a JSON array.
    _warden['working_days'] = _parseList(_warden['working_days']);
  }

  // ------------------------------------------------------------
  // HELPERS
  // ------------------------------------------------------------

  List<String> _parseList(dynamic value) {
    if (value is List) {
      return value
          .map((e) => '$e'.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return [];
  }

  List<String> _parseFloors(dynamic value) {
    if (value is List) {
      return value
          .map((e) => '$e'.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    if (value is String && value.trim().isNotEmpty) {
      return value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return [];
  }

  void _syncToOriginal() {
    try {
      widget.warden.addAll(_warden);
    } catch (_) {
      // Updated details remain available in this screen.
    }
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

    final String text = '$value'.trim();

    return text.startsWith('₹') ? text : '₹$text';
  }

  String _formatDisplayDate(dynamic value) {
    if (value == null || '$value'.trim().isEmpty) {
      return 'Not provided';
    }

    final String text = '$value'.trim();

    // MySQL date format: yyyy-MM-dd
    final DateTime? date = DateTime.tryParse(text);

    if (date == null) return text;

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatDisplayTime(dynamic value) {
    if (value == null || '$value'.trim().isEmpty) {
      return 'Not set';
    }

    final String text = '$value'.trim();

    // Already formatted in 12-hour format.
    if (RegExp(r'(AM|PM)', caseSensitive: false).hasMatch(text)) {
      return text;
    }

    // MySQL time format: HH:mm:ss
    final RegExpMatch? match =
    RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(text);

    if (match == null) return text;

    int hour = int.parse(match.group(1)!);
    final String minute = match.group(2)!;

    final String period = hour >= 12 ? 'PM' : 'AM';

    hour = hour % 12;
    if (hour == 0) hour = 12;

    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  String _shiftTime() {
    final String start = _formatDisplayTime(_warden['shiftStart']);
    final String end = _formatDisplayTime(_warden['shiftEnd']);

    if (start == 'Not set' || end == 'Not set') {
      return 'Not set';
    }

    return '$start - $end';
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length >= 2 &&
        parts.first.isNotEmpty &&
        parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }

    return name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : '?';
  }

  bool _isNetworkPath(String path) {
    final Uri? uri = Uri.tryParse(path);

    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  String _floorDisplayValue() {
    final List<String> floors = _parseFloors(_warden['floors']);

    if (floors.isEmpty) return 'Not assigned';

    if (floors.length == widget.floorOptions.length &&
        widget.floorOptions.isNotEmpty &&
        widget.floorOptions.every(floors.contains)) {
      return 'All Floors';
    }

    return floors.join(', ');
  }

  // ------------------------------------------------------------
  // DOCUMENTS
  // ------------------------------------------------------------

  String _documentLabel(String key) {
    final String lower = key.toLowerCase();

    if (lower.contains('aadhaar') || lower.contains('aadhar')) {
      return 'Aadhaar Card';
    }

    if (lower == 'pan' || lower.startsWith('pan')) {
      return 'PAN Card';
    }

    if (lower.contains('passport')) {
      return 'Passport';
    }

    if (key.trim().isEmpty) {
      return 'Document';
    }

    return '${key[0].toUpperCase()}${key.substring(1)}';
  }

  List<MapEntry<String, String>> _documents() {
    final List<MapEntry<String, String>> list = [];

    final String path =
    '${_warden['documentPath'] ?? ''}'.trim();

    if (path.isNotEmpty) {
      final String documentName =
      '${_warden['documentName'] ?? ''}'.trim();

      final String documentType =
      '${_warden['documentType'] ?? ''}'.trim();

      list.add(
        MapEntry(
          documentName.isNotEmpty
              ? documentName
              : _documentLabel(documentType),
          path,
        ),
      );
    }

    return list;
  }

  List<MapEntry<String, String>> _documentDetails() {
    final dynamic details = _warden['documentDetails'];

    final List<MapEntry<String, String>> list = [];

    if (details is Map) {
      details.forEach((key, value) {
        final String text = '${value ?? ''}'.trim();

        if (text.isNotEmpty) {
          list.add(MapEntry('$key', text));
        }
      });
    }

    return list;
  }

  String _formatLabel(String key) {
    final String spaced = key
        .replaceAll('_', ' ')
        .replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
          (match) => '${match[1]} ${match[2]}',
    );

    return spaced
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  bool _isImagePath(String path) {
    final String lower = path.toLowerCase();

    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.heic');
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
        _warden['photoPath'] = picked.path;
      });

      _syncToOriginal();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not pick image')),
      );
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
    final bool isNetwork = _isNetworkPath(photoPath);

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
              child: isNetwork
                  ? Image.network(
                photoPath,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 64,
                ),
              )
                  : Image.file(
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
    final Map<String, dynamic>? result =
    await showModalBottomSheet<Map<String, dynamic>>(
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
          floorOptions: widget.floorOptions,
          initialFloors: _currentFloors(),
          initialValues: {
            for (final f in fields)
              f.key: f.key == 'floor'
                  ? _floorDisplayValue()
                  : (_warden[f.key] ?? '').toString(),
          },
        );
      },
    );

    if (!mounted || result == null) return;

    final Map<String, dynamic> updates =
    Map<String, dynamic>.from(result);

    if (updates.containsKey('salary')) {
      final double? salary =
      double.tryParse('${updates['salary']}'.trim());

      if (salary != null) {
        updates['salary'] = salary;
        updates['monthly_salary'] = salary;
      }
    }

    if (updates.containsKey('dob')) {
      updates['date_of_birth'] = updates['dob'];
    }

    if (updates.containsKey('joiningDate')) {
      updates['joining_date'] = updates['joiningDate'];
    }

    if (updates.containsKey('shiftStart')) {
      updates['shift_start'] = updates['shiftStart'];
    }

    if (updates.containsKey('shiftEnd')) {
      updates['shift_end'] = updates['shiftEnd'];
    }

    setState(() {
      _warden.addAll(updates);

      if (updates.containsKey('floors')) {
        _warden['floor'] = _floorDisplayValue();
      }
    });

    _syncToOriginal();
  }

  List<String> _currentFloors() {
    return _parseFloors(_warden['floors']);
  }

  // ------------------------------------------------------------
  // PROFILE HEADER
  // ------------------------------------------------------------

  Widget _buildProfileHeader() {
    final String name = _text(
      _warden['name'],
      fallback: 'Unnamed Warden',
    );

    final String phone = _text(
      _warden['phone'],
      fallback: 'No phone number',
    );

    final String photoPath =
    (_warden['photoPath'] ?? '').toString().trim();

    final bool isNetworkPhoto = _isNetworkPath(photoPath);

    final bool isLocalPhoto = photoPath.isNotEmpty &&
        !isNetworkPhoto &&
        File(photoPath).existsSync();

    final bool hasPhoto = isNetworkPhoto || isLocalPhoto;

    final Widget initialsText = Text(
      _getInitials(_warden['name']?.toString() ?? ''),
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
                        child: isNetworkPhoto
                            ? Image.network(
                          photoPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return Center(
                              child: initialsText,
                            );
                          },
                        )
                            : Image.file(
                          File(photoPath),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return Center(
                              child: initialsText,
                            );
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
                        border: Border.all(
                          color: AppColors.surface,
                          width: 2,
                        ),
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
    VoidCallback? onEdit,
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
              if (onEdit != null)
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
        if (showDivider)
          const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  // ------------------------------------------------------------
  // DOCUMENT ROW
  // ------------------------------------------------------------

  Widget _buildDocumentRow({
    required String label,
    required String path,
    bool showDivider = true,
  }) {
    final bool isImage = _isImagePath(path);
    final bool isNetwork = _isNetworkPath(path);
    final bool fileExists = isNetwork || File(path).existsSync();
    final bool canOpen = isImage && fileExists;

    final Widget fallbackIcon = Icon(
      isImage
          ? Icons.broken_image_outlined
          : Icons.description_outlined,
      color: AppColors.primaryBlue,
      size: 24,
    );

    return Column(
      children: [
        InkWell(
          onTap: canOpen ? () => _openBigImage(path) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: canOpen
                      ? (isNetwork
                      ? Image.network(
                    path,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => fallbackIcon,
                  )
                      : Image.file(
                    File(path),
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => fallbackIcon,
                  ))
                      : fallbackIcon,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkTextBlue,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        canOpen
                            ? 'Tap to view'
                            : (fileExists
                            ? 'Document uploaded'
                            : 'File not found'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canOpen)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                    size: 22,
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  // ------------------------------------------------------------
  // DOCUMENT SECTION ROWS
  // ------------------------------------------------------------

  List<Widget> _buildDocumentSectionRows({
    required List<MapEntry<String, String>> documents,
    required List<MapEntry<String, String>> details,
  }) {
    if (documents.isEmpty && details.isEmpty) {
      return [
        _buildRow(
          icon: Icons.description_outlined,
          label: 'Documents',
          value: 'Not provided',
          showDivider: false,
        ),
      ];
    }

    final List<Widget> rows = [];

    for (int i = 0; i < documents.length; i++) {
      rows.add(
        _buildDocumentRow(
          label: documents[i].key,
          path: documents[i].value,
          showDivider: i != documents.length - 1 || details.isNotEmpty,
        ),
      );
    }

    if (details.isNotEmpty) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 2),
          child: Row(
            children: [
              const Icon(
                Icons.document_scanner_outlined,
                size: 18,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${_documentLabel('${_warden['documentType'] ?? ''}')} Details',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkTextBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      for (int i = 0; i < details.length; i++) {
        rows.add(
          _buildRow(
            icon: Icons.short_text_rounded,
            label: _formatLabel(details[i].key),
            value: details[i].value,
            showDivider: i != details.length - 1,
          ),
        );
      }
    }

    return rows;
  }

  // ------------------------------------------------------------
  // LOGIN CREDENTIALS
  // ------------------------------------------------------------

  Widget _buildLoginCredentials() {
    final String username = _text(_warden['username']);

    return _buildSection(
      icon: Icons.lock_outline_rounded,
      title: 'Login Credentials',
      rows: [
        _buildRow(
          icon: Icons.person_outline_rounded,
          label: 'Username',
          value: username,
          showDivider: false,
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<String, String>> documents = _documents();
    final List<MapEntry<String, String>> documentDetails =
    _documentDetails();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Warden Details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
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

              // LOGIN CREDENTIALS
              _buildLoginCredentials(),
              const SizedBox(height: 16),

              // PERSONAL DETAILS
              _buildSection(
                icon: Icons.person_outline_rounded,
                title: 'Personal Details',
                onEdit: () => _editSection(
                  title: 'Personal Details',
                  fields: const [
                    _EditField(
                      'name',
                      'Full Name',
                      Icons.badge_outlined,
                    ),
                    _EditField(
                      'phone',
                      'Mobile Number',
                      Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                    ),
                    _EditField(
                      'dob',
                      'Date of Birth',
                      Icons.cake_outlined,
                      type: _FieldType.dateOfBirth,
                    ),
                    _EditField(
                      'gender',
                      'Gender',
                      Icons.wc_outlined,
                      type: _FieldType.gender,
                    ),
                  ],
                ),
                rows: [
                  _buildRow(
                    icon: Icons.badge_outlined,
                    label: 'Full Name',
                    value: _text(_warden['name']),
                  ),
                  _buildRow(
                    icon: Icons.phone_outlined,
                    label: 'Mobile Number',
                    value: _text(_warden['phone']),
                  ),
                  _buildRow(
                    icon: Icons.cake_outlined,
                    label: 'Date of Birth',
                    value: _formatDisplayDate(_warden['dob']),
                  ),
                  _buildRow(
                    icon: Icons.wc_outlined,
                    label: 'Gender',
                    value: _text(_warden['gender']),
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // WORK DETAILS
              _buildSection(
                icon: Icons.work_outline_rounded,
                title: 'Work Details',
                onEdit: () => _editSection(
                  title: 'Work Details',
                  fields: const [
                    _EditField(
                      'floor',
                      'Assigned Floor',
                      Icons.layers_outlined,
                      type: _FieldType.floors,
                    ),
                    _EditField(
                      'joiningDate',
                      'Joining Date',
                      Icons.event_available_outlined,
                      type: _FieldType.joiningDate,
                    ),
                    _EditField(
                      'shiftStart',
                      'Shift Start Time',
                      Icons.access_time_rounded,
                      type: _FieldType.time,
                    ),
                    _EditField(
                      'shiftEnd',
                      'Shift End Time',
                      Icons.access_time_filled_rounded,
                      type: _FieldType.time,
                    ),
                    _EditField(
                      'salary',
                      'Monthly Salary',
                      Icons.currency_rupee_rounded,
                      keyboardType: TextInputType.number,
                      maxLength: 7,
                    ),
                  ],
                ),
                rows: [
                  _buildRow(
                    icon: Icons.layers_outlined,
                    label: 'Assigned Floor',
                    value: _floorDisplayValue(),
                  ),
                  _buildRow(
                    icon: Icons.event_available_outlined,
                    label: 'Joining Date',
                    value: _formatDisplayDate(_warden['joiningDate']),
                  ),
                  _buildRow(
                    icon: Icons.access_time_rounded,
                    label: 'Shift Time',
                    value: _shiftTime(),
                  ),
                  _buildRow(
                    icon: Icons.currency_rupee_rounded,
                    label: 'Salary',
                    value: _money(_warden['salary']),
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // DOCUMENTS
              _buildSection(
                icon: Icons.folder_open_outlined,
                title: 'Documents',
                rows: _buildDocumentSectionRows(
                  documents: documents,
                  details: documentDetails,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// EDIT FIELD MODEL
// ------------------------------------------------------------

enum _FieldType {
  text,
  dateOfBirth,
  joiningDate,
  gender,
  floors,
  time,
}

class _EditField {
  final String key;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final int? maxLength;
  final _FieldType type;

  const _EditField(
      this.key,
      this.label,
      this.icon, {
        this.keyboardType = TextInputType.text,
        this.maxLength,
        this.type = _FieldType.text,
      });
}

// ------------------------------------------------------------
// ADD FLOOR DIALOG
// ------------------------------------------------------------

class _AddFloorDialog extends StatefulWidget {
  const _AddFloorDialog();

  @override
  State<_AddFloorDialog> createState() => _AddFloorDialogState();
}

class _AddFloorDialogState extends State<_AddFloorDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();

    if (name.isEmpty) return;

    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Text(
        'Add Floor',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: AppColors.darkTextBlue,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          hintText: 'Enter floor (e.g. Ground Floor)',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: AppColors.textWhite,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Add',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------
// EDIT SHEET
// ------------------------------------------------------------

class _EditSheet extends StatefulWidget {
  final String title;
  final List<_EditField> fields;
  final Map<String, String> initialValues;
  final List<String> floorOptions;
  final List<String> initialFloors;

  const _EditSheet({
    required this.title,
    required this.fields,
    required this.initialValues,
    this.floorOptions = const [],
    this.initialFloors = const [],
  });

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final Map<String, TextEditingController> _controllers;
  late final Set<String> _selectedFloors;
  late final List<String> _allFloors;

  bool _floorsOpen = false;

  static const List<String> _genders = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();

    _controllers = {
      for (final f in widget.fields)
        f.key: TextEditingController(
          text: widget.initialValues[f.key] ?? '',
        ),
    };

    _selectedFloors = widget.initialFloors.toSet();

    _allFloors = [
      ...widget.floorOptions,
      ...widget.initialFloors.where(
            (floor) => !widget.floorOptions.contains(floor),
      ),
    ];
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }

    super.dispose();
  }

  // ----------------------------------------------------------
  // DATE HELPERS
  // ----------------------------------------------------------

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')} / '
        '${date.month.toString().padLeft(2, '0')} / '
        '${date.year}';
  }

  DateTime? _parseDate(String text) {
    final String cleaned = text.replaceAll(' ', '');

    // Supports both dd/MM/yyyy and yyyy-MM-dd.
    if (cleaned.contains('-')) {
      final DateTime? parsed = DateTime.tryParse(cleaned);
      return parsed;
    }

    final List<String> parts = cleaned.split('/');

    if (parts.length != 3) return null;

    final int? day = int.tryParse(parts[0]);
    final int? month = int.tryParse(parts[1]);
    final int? year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) return null;

    try {
      final DateTime date = DateTime(year, month, day);

      if (date.day != day || date.month != month || date.year != year) {
        return null;
      }

      return date;
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickDate(_EditField field) async {
    final DateTime now = DateTime.now();
    final bool isDob = field.type == _FieldType.dateOfBirth;

    final DateTime firstDate =
    isDob ? DateTime(1940) : DateTime(2000);

    final DateTime lastDate =
    isDob ? now : DateTime(now.year + 1, 12, 31);

    DateTime initial =
        _parseDate(_controllers[field.key]!.text) ??
            (isDob
                ? DateTime(now.year - 30, now.month, now.day)
                : now);

    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: isDob ? 'Select Date of Birth' : 'Select Joining Date',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _controllers[field.key]!.text = _formatDate(picked);
    });
  }

  // ----------------------------------------------------------
  // TIME HELPERS
  // ----------------------------------------------------------

  String _formatTime(TimeOfDay time) {
    final int hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final String minute = time.minute.toString().padLeft(2, '0');
    final String period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  TimeOfDay? _parseTime(String text) {
    final String cleaned = text.trim();

    final RegExpMatch? twelveHourMatch = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(cleaned);

    if (twelveHourMatch != null) {
      int hour = int.parse(twelveHourMatch.group(1)!);
      final int minute = int.parse(twelveHourMatch.group(2)!);
      final bool isPm =
          twelveHourMatch.group(3)!.toUpperCase() == 'PM';

      if (hour == 12) hour = 0;
      if (isPm) hour += 12;

      return TimeOfDay(hour: hour % 24, minute: minute);
    }

    // Supports MySQL HH:mm:ss format.
    final RegExpMatch? twentyFourHourMatch =
    RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(cleaned);

    if (twentyFourHourMatch != null) {
      final int hour = int.parse(twentyFourHourMatch.group(1)!);
      final int minute = int.parse(twentyFourHourMatch.group(2)!);

      if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
        return TimeOfDay(hour: hour, minute: minute);
      }
    }

    return null;
  }

  Future<void> _pickTime(_EditField field) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _parseTime(_controllers[field.key]!.text) ??
          const TimeOfDay(hour: 9, minute: 0),
    );

    if (picked == null || !mounted) return;

    setState(() {
      _controllers[field.key]!.text = _formatTime(picked);
    });
  }

  // ----------------------------------------------------------
  // FLOOR HELPERS
  // ----------------------------------------------------------

  List<String> get _orderedSelectedFloors =>
      _allFloors.where((floor) => _selectedFloors.contains(floor)).toList();

  bool get _allFloorsSelected =>
      _allFloors.isNotEmpty &&
          _selectedFloors.length == _allFloors.length;

  String get _floorLabel {
    if (_selectedFloors.isEmpty) return 'Not assigned';
    if (_allFloorsSelected) return 'All Floors';
    return _orderedSelectedFloors.join(', ');
  }

  Future<void> _showAddFloorDialog() async {
    final String? name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddFloorDialog(),
    );

    if (name == null || !mounted) return;

    _addFloor(name);
  }

  void _addFloor(String floorName) {
    final String name = floorName.trim();

    if (name.isEmpty) return;

    setState(() {
      final String existing = _allFloors.firstWhere(
            (floor) => floor.toLowerCase() == name.toLowerCase(),
        orElse: () => '',
      );

      if (existing.isEmpty) {
        _allFloors.add(name);
        _selectedFloors.add(name);
      } else {
        _selectedFloors.add(existing);
      }
    });
  }

  void _removeFloor(String floor) {
    setState(() {
      _allFloors.remove(floor);
      _selectedFloors.remove(floor);
    });
  }

  // ----------------------------------------------------------
  // FIELD WIDGETS
  // ----------------------------------------------------------

  InputDecoration _decoration(_EditField f, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: f.label,
      counterText: '',
      prefixIcon: Icon(f.icon, color: AppColors.primaryBlue),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _label(_EditField f) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(f.icon, size: 20, color: AppColors.primaryBlue),
          const SizedBox(width: 10),
          Text(
            f.label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(_EditField f) {
    return TextField(
      controller: _controllers[f.key],
      keyboardType: f.keyboardType,
      maxLength: f.maxLength,
      inputFormatters: f.keyboardType == TextInputType.phone ||
          f.keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: _decoration(f),
    );
  }

  Widget _buildDateField(_EditField f) {
    return TextField(
      controller: _controllers[f.key],
      readOnly: true,
      onTap: () => _pickDate(f),
      decoration: _decoration(
        f,
        suffixIcon: IconButton(
          icon: const Icon(
            Icons.calendar_month_outlined,
            color: AppColors.primaryBlue,
          ),
          onPressed: () => _pickDate(f),
        ),
      ),
    );
  }

  Widget _buildTimeField(_EditField f) {
    return TextField(
      controller: _controllers[f.key],
      readOnly: true,
      onTap: () => _pickTime(f),
      decoration: _decoration(
        f,
        suffixIcon: IconButton(
          icon: const Icon(
            Icons.schedule_rounded,
            color: AppColors.primaryBlue,
          ),
          onPressed: () => _pickTime(f),
        ),
      ),
    );
  }

  Widget _buildGenderField(_EditField f) {
    final String current =
    _controllers[f.key]!.text.trim().toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(f),
        Row(
          children: _genders.map((gender) {
            final bool selected = current == gender.toLowerCase();

            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  setState(() {
                    _controllers[f.key]!.text = gender;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 22,
                        color: selected
                            ? AppColors.primaryBlue
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          gender,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: AppColors.darkTextBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ASSIGNED FLOORS (MULTI-SELECT DROPDOWN).
  Widget _buildFloorsField(_EditField f) {
    final bool hasSelection = _selectedFloors.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(f),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              _floorsOpen = !_floorsOpen;
            });
          },
          child: InputDecorator(
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              suffixIcon: Icon(
                _floorsOpen
                    ? Icons.arrow_drop_up_rounded
                    : Icons.arrow_drop_down_rounded,
                size: 28,
                color: AppColors.primaryBlue,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              hasSelection ? _floorLabel : 'Select floors',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight:
                hasSelection ? FontWeight.w700 : FontWeight.w500,
                color: hasSelection
                    ? AppColors.darkTextBlue
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
        if (_floorsOpen)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_allFloors.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    child: Text(
                      'No floors found',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        CheckboxListTile(
                          dense: true,
                          controlAffinity:
                          ListTileControlAffinity.leading,
                          activeColor: AppColors.primaryBlue,
                          value: _allFloorsSelected,
                          title: const Text(
                            'All Floors',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkTextBlue,
                            ),
                          ),
                          onChanged: (_) {
                            setState(() {
                              if (_allFloorsSelected) {
                                _selectedFloors.clear();
                              } else {
                                _selectedFloors
                                  ..clear()
                                  ..addAll(_allFloors);
                              }
                            });
                          },
                        ),
                        ..._allFloors.map((floor) {
                          return CheckboxListTile(
                            dense: true,
                            controlAffinity:
                            ListTileControlAffinity.leading,
                            activeColor: AppColors.primaryBlue,
                            value: _selectedFloors.contains(floor),
                            title: Text(
                              floor,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkTextBlue,
                              ),
                            ),
                            secondary: IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              onPressed: () => _removeFloor(floor),
                            ),
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  _selectedFloors.add(floor);
                                } else {
                                  _selectedFloors.remove(floor);
                                }
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                const Divider(height: 1, color: AppColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: TextButton.icon(
                    onPressed: _showAddFloorDialog,
                    icon: const Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: AppColors.primaryBlue,
                    ),
                    label: const Text(
                      'Add Floor',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildField(_EditField f) {
    switch (f.type) {
      case _FieldType.dateOfBirth:
      case _FieldType.joiningDate:
        return _buildDateField(f);
      case _FieldType.time:
        return _buildTimeField(f);
      case _FieldType.gender:
        return _buildGenderField(f);
      case _FieldType.floors:
        return _buildFloorsField(f);
      case _FieldType.text:
        return _buildTextField(f);
    }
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
                child: _buildField(f),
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
                  final Map<String, dynamic> result = {};

                  for (final f in widget.fields) {
                    if (f.type == _FieldType.floors) {
                      result[f.key] = _floorLabel;
                      result['floors'] = _orderedSelectedFloors;
                    } else {
                      String value = _controllers[f.key]!.text.trim();

                      // Store dates in MySQL yyyy-MM-dd format.
                      if (f.type == _FieldType.dateOfBirth ||
                          f.type == _FieldType.joiningDate) {
                        final DateTime? date = _parseDate(value);

                        if (date != null) {
                          value =
                          '${date.year}-'
                              '${date.month.toString().padLeft(2, '0')}-'
                              '${date.day.toString().padLeft(2, '0')}';
                        }
                      }

                      // Store times in MySQL HH:mm:ss format.
                      if (f.type == _FieldType.time) {
                        final TimeOfDay? time = _parseTime(value);

                        if (time != null) {
                          value =
                          '${time.hour.toString().padLeft(2, '0')}:'
                              '${time.minute.toString().padLeft(2, '0')}:00';
                        }
                      }

                      result[f.key] = value;
                    }
                  }

                  Navigator.pop(context, result);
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
