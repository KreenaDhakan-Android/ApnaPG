
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:apna_pg/core/constants/api_config.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/services/room_data_service.dart';

class WardenResidentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> resident;

  const WardenResidentDetailsScreen({
    super.key,
    required this.resident,
  });

  @override
  State<WardenResidentDetailsScreen> createState() =>
      _WardenResidentDetailsScreenState();
}

class _WardenResidentDetailsScreenState
    extends State<WardenResidentDetailsScreen> {
  late Map<String, dynamic> _resident;

  final ImagePicker _picker = ImagePicker();

  bool _isSaving = false;

  dynamic _pick(List<String> keys) {
    for (final key in keys) {
      final value = _resident[key];

      if (value != null &&
          '$value'.trim().isNotEmpty &&
          '$value' != 'null') {
        return value;
      }
    }

    return null;
  }

  @override
  void initState() {
    super.initState();

    _resident = Map<String, dynamic>.from(widget.resident);

    _resident['residentId'] ??=
        _resident['resident_id'] ?? _resident['id'];

    _resident['pgId'] ??= _resident['pg_id'];

    _resident['name'] ??= _resident['full_name'];

    _resident['username'] ??= _resident['user_name'];

    _resident['dob'] = _pick([
      'dob',
      'date_of_birth',
      'dateOfBirth',
      'DOB',
      'birth_date',
    ]);

    _resident['email'] ??= _resident['email_address'];

    _resident['joiningDate'] ??= _resident['joining_date'];

    _resident['documentType'] =
        _pick(['documentType', 'document_type']);

    _resident['document_name'] =
        _pick(['document_name', 'documentName']);

    _resident['documentPath'] =
        _pick(['documentPath', 'document_path']);

    _resident['photoPath'] ??= _resident['photo_path'];

    _resident['rent'] ??= _resident['monthly_rent'];

    _resident['deposit'] ??= _resident['security_deposit'];

    if ('${_resident['joiningDate'] ?? ''}'.trim().isEmpty) {
      _resident['joiningDate'] = _currentDate();
    }

    _loadRooms();
  }

  Future<void> _loadRooms() async {
    final int? pgId = _toInt(_resident['pgId']);

    if (pgId == null) return;

    try {
      await RoomDataService.loadRooms(pgId: pgId);

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('ROOM LOAD ERROR: $e');
    }
  }

  // ------------------------------------------------------------
  // HELPERS
  // ------------------------------------------------------------

  void _syncToOriginal() {
    try {
      widget.resident.addAll(_resident);
    } catch (_) {
      // UPDATED DETAILS ARE STILL RETURNED WHEN THIS SCREEN CLOSES.
    }
  }

  String _currentDate() {
    final DateTime now = DateTime.now();

    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';
  }

  String _currentMonthKey() {
    final DateTime now = DateTime.now();

    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  String _value(
      List<String> keys, {
        String fallback = 'Not provided',
      }) {
    for (final key in keys) {
      final value = _resident[key];

      if (value != null &&
          value.toString().trim().isNotEmpty &&
          value.toString() != 'null') {
        return value.toString().trim();
      }
    }

    return fallback;
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Not provided';
    }

    final date = value.toString().trim();

    final match =
    RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(date);

    if (match != null) {
      return '${match.group(3)}/${match.group(2)}/${match.group(1)}';
    }

    return date;
  }

  String _toApiDate(String value) {
    final parts = value.trim().split('/');

    if (parts.length == 3) {
      return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
    }

    return value.trim();
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;

    return int.tryParse('$value');
  }

  double? _toNumber(dynamic value) {
    if (value == null) return null;

    final cleaned =
    '$value'.replaceAll('₹', '').replaceAll(',', '').trim();

    if (cleaned.isEmpty) return null;

    return double.tryParse(cleaned);
  }

  String _money(List<String> keys) {
    final value = _value(keys, fallback: '');

    if (value.isEmpty) return 'Not set';

    return value.startsWith('₹') ? value : '₹$value';
  }

  bool _isNetworkPath(String path) {
    return path.startsWith('http://') ||
        path.startsWith('https://');
  }

  String _getFullFileUrl(String path) {
    final cleaned = path.trim().replaceAll('\\', '/');

    if (cleaned.isEmpty) return '';

    if (_isNetworkPath(cleaned)) return cleaned;

    if (File(cleaned).existsSync()) return cleaned;

    final rel =
    cleaned.startsWith('/') ? cleaned.substring(1) : cleaned;

    return '${ApiConfig.baseUrl}$rel';
  }

  String? _pathForSave(dynamic value) {
    final String path = value?.toString() ?? '';

    if (path.isEmpty || _isNetworkPath(path)) return null;

    return path;
  }

  String _photoUrl() {
    final path = _value(
      ['photoPath', 'photo_path'],
      fallback: '',
    );

    return _getFullFileUrl(path);
  }

  String _documentUrl() {
    final path = _value(
      ['documentPath', 'document_path'],
      fallback: '',
    );

    return _getFullFileUrl(path);
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length >= 2 &&
        parts.first.isNotEmpty &&
        parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }

    return name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : '?';
  }

  // ------------------------------------------------------------
  // CONTACT RESIDENT
  // ------------------------------------------------------------

  Future<void> _callResident() async {
    final phone = _value(['phone'], fallback: '');

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phone number not available'),
        ),
      );
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone);

    try {
      final launched = await launchUrl(uri);

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open phone app'),
          ),
        );
      }
    } catch (e) {
      debugPrint('CALL ERROR: $e');
    }
  }

  // ------------------------------------------------------------
  // ROOM AND BED DATABASE ID HELPERS
  // ------------------------------------------------------------

  String _normalizeBed(String bed) {
    return bed.trim().toLowerCase().replaceFirst(
      RegExp(r'^bed\s*'),
      '',
    );
  }

  int? _getSelectedBedId() {
    final String roomName =
    '${_resident['room'] ?? ''}'.trim();

    final String bedName =
    '${_resident['bed'] ?? ''}'.trim();

    if (roomName.isEmpty || bedName.isEmpty) {
      return null;
    }

    for (final room in RoomDataService.rooms) {
      final String currentRoom =
      '${room['roomNumber'] ?? room['room'] ?? ''}'.trim();

      if (currentRoom != roomName) continue;

      final dynamic beds = room['bedDetails'];

      if (beds is List) {
        for (final bed in beds) {
          if (bed is! Map) continue;

          final String currentBed =
          '${bed['bedNumber'] ?? bed['bed_number'] ?? ''}'.trim();

          if (_normalizeBed(currentBed) == _normalizeBed(bedName)) {
            return _toInt(bed['bedId'] ?? bed['bed_id']);
          }
        }
      }
    }

    return _toInt(_resident['bedId'] ?? _resident['bed_id']);
  }

  // ------------------------------------------------------------
  // BACKEND UPDATE
  // ------------------------------------------------------------

  Future<void> _saveResidentToBackend() async {
    final int? pgId = _toInt(
      _resident['pgId'] ?? _resident['pg_id'],
    );

    final int? residentId = _toInt(
      _resident['residentId'] ??
          _resident['resident_id'] ??
          _resident['id'],
    );

    if (pgId == null || residentId == null) {
      throw Exception('Resident ID or PG ID is missing.');
    }

    final String joiningDate =
    _toApiDate('${_resident['joiningDate'] ?? ''}');

    final String dob =
    _toApiDate('${_resident['dob'] ?? ''}');

    final double monthlyRent = _toNumber(
      _resident['rent'] ??
          _resident['monthlyRent'] ??
          _resident['monthly_rent'] ??
          _resident['rentAmount'],
    ) ??
        0;

    final double securityDeposit = _toNumber(
      _resident['deposit'] ??
          _resident['security_deposit'] ??
          _resident['depositAmount'],
    ) ??
        0;

    await ApiService.updateResident(
      pgId: pgId,
      residentId: residentId,
      fullName:
      '${_resident['name'] ?? _resident['full_name'] ?? ''}',
      phone: '${_resident['phone'] ?? ''}',
      gender: '${_resident['gender'] ?? ''}',
      dob: dob,
      joiningDate: joiningDate,
      monthlyRent: monthlyRent,
      securityDeposit: securityDeposit,
      bedId: _getSelectedBedId(),
      email: _resident['email']?.toString(),
      address: _resident['address']?.toString(),
      photoPath: _pathForSave(
        _resident['photoPath'] ?? _resident['photo_path'],
      ),
      documentPath: _pathForSave(
        _resident['documentPath'] ?? _resident['document_path'],
      ),
    );

    await RoomDataService.loadRooms(pgId: pgId);
  }

  // ------------------------------------------------------------
  // EDIT SECTION SHEET + BACKEND SAVE
  // ------------------------------------------------------------

  Future<void> _editSection({
    required String title,
    required List<_EditField> fields,
  }) async {
    if (_isSaving) return;

    final Map<String, String>? result =
    await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (ctx) {
        return _EditSheet(
          title: title,
          fields: fields,
          rooms: RoomDataService.rooms,
          initialValues: {
            for (final field in fields)
              field.key: (_resident[field.key] ?? '').toString(),
          },
        );
      },
    );

    if (!mounted || result == null) return;

    final Map<String, dynamic> previousResident =
    Map<String, dynamic>.from(_resident);

    setState(() {
      _resident.addAll(result);
    });

    try {
      setState(() {
        _isSaving = true;
      });

      await _saveResidentToBackend();

      if (!mounted) return;

      _syncToOriginal();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resident details updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _resident = previousResident;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update resident: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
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

      if (picked == null || !mounted) return;

      final Map<String, dynamic> previousResident =
      Map<String, dynamic>.from(_resident);

      setState(() {
        _resident['photoPath'] = picked.path;
      });

      try {
        setState(() {
          _isSaving = true;
        });

        await _saveResidentToBackend();

        if (!mounted) return;

        _syncToOriginal();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Resident photo updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        setState(() {
          _resident = previousResident;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not pick image'),
        ),
      );
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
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
              child: _isNetworkPath(photoPath)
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
  // PROFILE HEADER
  // ------------------------------------------------------------

  Widget _buildProfileHeader(BuildContext context) {
    final name = _value(
      ['name', 'full_name'],
      fallback: 'Unnamed Resident',
    );

    final phone = _value(['phone']);
    final photo = _photoUrl();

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
                    if (photo.isNotEmpty) {
                      _openBigImage(photo);
                    } else {
                      _showImageSourceSheet();
                    }
                  },
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                        AppColors.primaryBlue.withOpacity(0.25),
                        width: 1.5,
                      ),
                      color:
                      AppColors.primaryBlue.withOpacity(0.10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: photo.isEmpty
                        ? Text(
                      _initials(name),
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                        : Image.network(
                      photo,
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          _initials(name),
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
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
            textAlign: TextAlign.center,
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
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _callResident,
              icon: const Icon(Icons.call_outlined),
              label: const Text('Contact Resident'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.textWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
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
              Icon(
                icon,
                color: AppColors.primaryBlue,
                size: 22,
              ),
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
                  onTap: _isSaving ? null : onEdit,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.edit_outlined,
                      color: _isSaving
                          ? AppColors.textSecondary
                          : AppColors.primaryBlue,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(
            height: 1,
            color: AppColors.border,
          ),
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
              Icon(
                icon,
                size: 18,
                color: AppColors.primaryBlue,
              ),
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
          const Divider(
            height: 1,
            color: AppColors.border,
          ),
      ],
    );
  }

  // ------------------------------------------------------------
  // DOCUMENT SECTION
  // ------------------------------------------------------------

  bool _isImage(String path) {
    final lower = path.toLowerCase();

    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.heic');
  }

  Future<void> _openDocument(
      BuildContext context,
      String path,
      ) async {
    if (path.isEmpty) return;

    if (_isImage(path)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            body: Center(
              child: InteractiveViewer(
                child: _isNetworkPath(path)
                    ? Image.network(
                  path,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                  const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white,
                    size: 60,
                  ),
                )
                    : Image.file(
                  File(path),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                  const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      return;
    }

    final uri = Uri.tryParse(path);

    if (uri == null) return;

    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('DOCUMENT OPEN ERROR: $e');
    }
  }

  Widget _buildDocumentSection(BuildContext context) {
    final documentPath = _documentUrl();

    final documentName = _value(
      ['document_name', 'documentName'],
      fallback: 'Resident Document',
    );

    final documentType = _value(
      ['documentType', 'document_type'],
      fallback: 'Document',
    );

    return _buildSection(
      icon: Icons.folder_open_outlined,
      title: 'Documents',
      rows: [
        if (documentPath.isEmpty)
          _buildRow(
            icon: Icons.description_outlined,
            label: 'Documents',
            value: 'Not provided',
            showDivider: false,
          )
        else
          InkWell(
            onTap: () => _openDocument(
              context,
              documentPath,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    color: AppColors.primaryBlue,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          documentName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkTextBlue,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          documentType,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.open_in_new_rounded,
                    color: AppColors.primaryBlue,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ------------------------------------------------------------
  // EXTRACTED DOCUMENT DETAILS
  // ------------------------------------------------------------

  Map<String, dynamic> _getDocumentDetails() {
    final data =
        _resident['document_details'] ??
            _resident['documentDetails'];

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);

        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (e) {
        debugPrint('DOCUMENT DETAILS PARSE ERROR: $e');
      }
    }

    return {};
  }

  Widget _buildExtractedDocumentDetailsSection() {
    final details = _getDocumentDetails();

    if (details.isEmpty) {
      return const SizedBox.shrink();
    }

    String getDetail(String key) {
      final value = details[key];

      if (value == null ||
          value.toString().trim().isEmpty ||
          value.toString() == 'null') {
        return 'Not provided';
      }

      return value.toString().trim();
    }

    return _buildSection(
      icon: Icons.fact_check_outlined,
      title: 'Extracted Document Details',
      rows: [
        _buildRow(
          icon: Icons.person_outline,
          label: 'Name',
          value: getDetail('name'),
        ),
        _buildRow(
          icon: Icons.cake_outlined,
          label: 'Date of Birth',
          value: getDetail('dateOfBirth'),
        ),
        _buildRow(
          icon: Icons.wc_outlined,
          label: 'Gender',
          value: getDetail('gender'),
        ),
        _buildRow(
          icon: Icons.badge_outlined,
          label: 'Aadhaar Number',
          value: getDetail('aadhaarNumber'),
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
    final name = _value(
      ['name', 'full_name'],
      fallback: 'Unnamed Resident',
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        _syncToOriginal();
        Navigator.pop(context, _resident);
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
                _buildProfileHeader(context),
                const SizedBox(height: 16),

                // LOGIN CREDENTIALS
                _buildSection(
                  icon: Icons.lock_outline_rounded,
                  title: 'Login Credentials',
                  rows: [
                    _buildRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Username',
                      value: _value([
                        'username',
                        'user_name',
                        'email',
                      ]),
                      showDivider: false,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // PERSONAL INFORMATION
                _buildSection(
                  icon: Icons.person_outline_rounded,
                  title: 'Personal Information',
                  onEdit: () => _editSection(
                    title: 'Personal Information',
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
                        'email',
                        'Email Address',
                        Icons.email_outlined,
                        keyboardType:
                        TextInputType.emailAddress,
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
                      value: name,
                    ),
                    _buildRow(
                      icon: Icons.phone_outlined,
                      label: 'Mobile Number',
                      value: _value(['phone']),
                    ),
                    _buildRow(
                      icon: Icons.email_outlined,
                      label: 'Email Address',
                      value: _value(['email']),
                    ),
                    _buildRow(
                      icon: Icons.cake_outlined,
                      label: 'Date of Birth',
                      value: _formatDate(
                        _value(
                          ['dob', 'date_of_birth'],
                          fallback: '',
                        ),
                      ),
                    ),
                    _buildRow(
                      icon: Icons.wc_outlined,
                      label: 'Gender',
                      value: _value(['gender']),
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
                      _EditField(
                        'room',
                        'Room',
                        Icons.meeting_room_outlined,
                        type: _FieldType.room,
                      ),
                      _EditField(
                        'bed',
                        'Bed',
                        Icons.bed_outlined,
                        type: _FieldType.bed,
                      ),
                      _EditField(
                        'joiningDate',
                        'Date of Joining (DD/MM/YYYY)',
                        Icons.event_available_outlined,
                        type: _FieldType.joiningDate,
                      ),
                    ],
                  ),
                  rows: [
                    _buildRow(
                      icon: Icons.apartment_outlined,
                      label: 'PG',
                      value: _value(['pg']),
                    ),
                    _buildRow(
                      icon: Icons.meeting_room_outlined,
                      label: 'Room',
                      value: _value(
                        ['room'],
                        fallback: 'Not assigned',
                      ),
                    ),
                    _buildRow(
                      icon: Icons.bed_outlined,
                      label: 'Bed',
                      value: _value(
                        ['bed'],
                        fallback: 'Not assigned',
                      ),
                    ),
                    _buildRow(
                      icon: Icons.event_available_outlined,
                      label: 'Date of Joining',
                      value: _formatDate(
                        _value(
                          ['joiningDate', 'joining_date'],
                          fallback: '',
                        ),
                      ),
                      showDivider: false,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // PAYMENT DETAILS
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
                      value: _money([
                        'rent',
                        'monthlyRent',
                        'monthly_rent',
                      ]),
                    ),
                    _buildRow(
                      icon: Icons.savings_outlined,
                      label: 'Security Deposit Set',
                      value: _money([
                        'deposit',
                        'security_deposit',
                      ]),
                      showDivider: false,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // DOCUMENTS
                _buildDocumentSection(context),
                const SizedBox(height: 16),

                // EXTRACTED DOCUMENT DETAILS
                _buildExtractedDocumentDetailsSection(),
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

enum _FieldType {
  text,
  dateOfBirth,
  joiningDate,
  gender,
  room,
  bed,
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
// EDIT SHEET
// ------------------------------------------------------------

class _EditSheet extends StatefulWidget {
  final String title;
  final List<_EditField> fields;
  final Map<String, String> initialValues;
  final List<Map<String, dynamic>> rooms;

  const _EditSheet({
    required this.title,
    required this.fields,
    required this.initialValues,
    this.rooms = const [],
  });

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final Map<String, TextEditingController> _controllers;

  static const List<String> _genders = [
    'Male',
    'Female',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    _controllers = {
      for (final field in widget.fields)
        field.key: TextEditingController(
          text: field.type == _FieldType.dateOfBirth ||
              field.type == _FieldType.joiningDate
              ? _formatInitialDate(
            widget.initialValues[field.key] ?? '',
          )
              : widget.initialValues[field.key] ?? '',
        ),
    };
  }

  String _formatInitialDate(String value) {
    final date = value.trim();

    if (date.isEmpty) return '';

    final match =
    RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(date);

    if (match != null) {
      return '${match.group(3)}/${match.group(2)}/${match.group(1)}';
    }

    return date;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  // ----------------------------------------------------------
  // DATE HELPERS
  // ----------------------------------------------------------

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  DateTime? _parseDate(String text) {
    final parts = text.trim().split('/');

    if (parts.length != 3) return null;

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) {
      return null;
    }

    try {
      final date = DateTime(year, month, day);

      if (date.day != day ||
          date.month != month ||
          date.year != year) {
        return null;
      }

      return date;
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickDate(_EditField field) async {
    final now = DateTime.now();

    final bool isDob =
        field.type == _FieldType.dateOfBirth;

    final firstDate =
    isDob ? DateTime(1940) : DateTime(2000);

    final lastDate =
    isDob ? now : DateTime(now.year + 1, 12, 31);

    DateTime initial =
        _parseDate(_controllers[field.key]!.text) ??
            (isDob
                ? DateTime(now.year - 20, now.month, now.day)
                : now);

    if (initial.isBefore(firstDate)) {
      initial = firstDate;
    }

    if (initial.isAfter(lastDate)) {
      initial = lastDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: isDob
          ? 'Select Date of Birth'
          : 'Select Date of Joining',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _controllers[field.key]!.text = _formatDate(picked);
    });
  }

  // ----------------------------------------------------------
  // ROOM + BED HELPERS
  // ----------------------------------------------------------

  String? get _roomKey {
    for (final field in widget.fields) {
      if (field.type == _FieldType.room) {
        return field.key;
      }
    }

    return null;
  }

  String? get _bedKey {
    for (final field in widget.fields) {
      if (field.type == _FieldType.bed) {
        return field.key;
      }
    }

    return null;
  }

  String _roomName(Map<String, dynamic> room) {
    return '${room['room'] ?? room['roomNumber'] ?? room['number'] ?? room['name'] ?? ''}'
        .trim();
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) return [];

    return value
        .map((element) {
      if (element is Map) {
        return '${element['bed'] ?? element['bedNumber'] ?? element['number'] ?? element['name'] ?? ''}'
            .trim();
      }

      return '$element'.trim();
    })
        .where((element) => element.isNotEmpty)
        .toList();
  }

  String _normalizeBed(String bed) {
    return bed.trim().toLowerCase().replaceFirst(
      RegExp(r'^bed\s*'),
      '',
    );
  }

  List<String> _availableBeds(Map<String, dynamic> room) {
    final String name = _roomName(room);

    final String ownRoom =
    (widget.initialValues[_roomKey ?? ''] ?? '').trim();

    final String ownBed =
    (widget.initialValues[_bedKey ?? ''] ?? '').trim();

    final dynamic bedsValue = room['beds'] ??
        room['bedDetails'] ??
        room['bedNumbers'] ??
        room['totalBeds'] ??
        room['capacity'];

    final dynamic availableValue =
        room['availableBedDetails'] ?? room['availableBeds'];

    final dynamic occupiedValue = room['occupiedBeds'];

    List<String> allBeds = [];

    if (bedsValue is List) {
      allBeds = _stringList(bedsValue);
    } else {
      final total = int.tryParse('$bedsValue'.trim()) ?? 0;

      if (total > 0) {
        allBeds = List<String>.generate(
          total,
              (i) => 'Bed ${i + 1}',
        );
      }
    }

    if (allBeds.isEmpty &&
        availableValue is num &&
        availableValue > 0) {
      allBeds = List<String>.generate(
        availableValue.toInt(),
            (i) => 'Bed ${i + 1}',
      );
    }

    final List<String> occupied =
    _stringList(occupiedValue);

    final int occupiedCount =
        int.tryParse('${room['occupied'] ?? ''}'.trim()) ??
            int.tryParse(
              '${room['occupiedCount'] ?? ''}'.trim(),
            ) ??
            0;

    List<String> freeBeds;

    if (availableValue is List) {
      freeBeds = _stringList(availableValue);
    } else if (allBeds.isNotEmpty) {
      freeBeds = allBeds.where((bed) {
        return !occupied.any(
              (occupiedBed) =>
          _normalizeBed(occupiedBed) ==
              _normalizeBed(bed),
        );
      }).toList();

      if (occupied.isEmpty && occupiedCount > 0) {
        final freeCount =
        (allBeds.length - occupiedCount)
            .clamp(0, allBeds.length);

        freeBeds =
        freeCount == 0 ? [] : allBeds.take(freeCount).toList();
      }
    } else {
      freeBeds = [];
    }

    if (name == ownRoom && ownBed.isNotEmpty) {
      final alreadyIncluded = freeBeds.any(
            (bed) =>
        _normalizeBed(bed) == _normalizeBed(ownBed),
      );

      if (!alreadyIncluded) {
        freeBeds.insert(0, ownBed);
      }
    }

    return freeBeds;
  }

  List<Map<String, dynamic>> _availableRooms() {
    final String ownRoom =
    (widget.initialValues[_roomKey ?? ''] ?? '').trim();

    return widget.rooms.where((room) {
      final String name = _roomName(room);

      if (name.isEmpty) return false;

      if (name == ownRoom) return true;

      return _availableBeds(room).isNotEmpty;
    }).toList();
  }

  Map<String, dynamic>? _roomByName(String name) {
    for (final room in widget.rooms) {
      if (_roomName(room) == name) return room;
    }

    return null;
  }

  // ----------------------------------------------------------
  // FIELD WIDGETS
  // ----------------------------------------------------------

  InputDecoration _decoration(
      _EditField field, {
        Widget? suffixIcon,
      }) {
    return InputDecoration(
      labelText: field.label,
      counterText: '',
      prefixIcon: Icon(
        field.icon,
        color: AppColors.primaryBlue,
      ),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _label(_EditField field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            field.icon,
            size: 20,
            color: AppColors.primaryBlue,
          ),
          const SizedBox(width: 10),
          Text(
            field.label,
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

  Widget _buildTextField(_EditField field) {
    return TextField(
      controller: _controllers[field.key],
      keyboardType: field.keyboardType,
      maxLength: field.maxLength,
      inputFormatters:
      field.keyboardType == TextInputType.phone
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: _decoration(field),
    );
  }

  Widget _buildDateField(_EditField field) {
    return TextField(
      controller: _controllers[field.key],
      readOnly: true,
      onTap: () => _pickDate(field),
      decoration: _decoration(
        field,
        suffixIcon: IconButton(
          icon: const Icon(
            Icons.calendar_month_outlined,
            color: AppColors.primaryBlue,
          ),
          onPressed: () => _pickDate(field),
        ),
      ),
    );
  }

  Widget _buildGenderField(_EditField field) {
    final String current =
    _controllers[field.key]!.text.trim().toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(field),
        Row(
          children: _genders.map((gender) {
            final bool selected =
                current == gender.toLowerCase();

            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  setState(() {
                    _controllers[field.key]!.text = gender;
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

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected
              ? AppColors.textWhite
              : AppColors.darkTextBlue,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primaryBlue,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected
            ? AppColors.primaryBlue
            : AppColors.border,
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _hint(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildRoomField(_EditField field) {
    final rooms = _availableRooms();

    final String selectedRoom =
    _controllers[field.key]!.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(field),
        if (rooms.isEmpty)
          _hint('No rooms available')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: rooms.map((room) {
              final String name = _roomName(room);

              return _chip(
                label:
                '$name  •  ${_availableBeds(room).length} free',
                selected: name == selectedRoom,
                onTap: () {
                  setState(() {
                    _controllers[field.key]!.text = name;

                    final String? bedKey = _bedKey;

                    if (bedKey != null) {
                      final String bed =
                      _controllers[bedKey]!.text.trim();

                      if (!_availableBeds(room).any(
                            (availableBed) =>
                        _normalizeBed(availableBed) ==
                            _normalizeBed(bed),
                      )) {
                        _controllers[bedKey]!.text = '';
                      }
                    }
                  });
                },
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildBedField(_EditField field) {
    final String? roomKey = _roomKey;

    final String selectedRoom = roomKey == null
        ? ''
        : _controllers[roomKey]!.text.trim();

    final Map<String, dynamic>? room =
    selectedRoom.isEmpty
        ? null
        : _roomByName(selectedRoom);

    final String selectedBed =
    _controllers[field.key]!.text.trim();

    Widget content;

    if (widget.rooms.isEmpty) {
      content = _hint('No beds available');
    } else if (room == null) {
      content = _hint('Select a room first');
    } else {
      final beds = _availableBeds(room);

      content = beds.isEmpty
          ? _hint('No beds available in this room')
          : Wrap(
        spacing: 8,
        runSpacing: 8,
        children: beds.map((bed) {
          final bool selected =
              _normalizeBed(bed) ==
                  _normalizeBed(selectedBed);

          return _chip(
            label: bed,
            selected: selected,
            onTap: () {
              setState(() {
                _controllers[field.key]!.text = bed;
              });
            },
          );
        }).toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(field),
        content,
      ],
    );
  }

  Widget _buildField(_EditField field) {
    switch (field.type) {
      case _FieldType.dateOfBirth:
      case _FieldType.joiningDate:
        return _buildDateField(field);

      case _FieldType.gender:
        return _buildGenderField(field);

      case _FieldType.room:
        return _buildRoomField(field);

      case _FieldType.bed:
        return _buildBedField(field);

      case _FieldType.text:
        return _buildTextField(field);
    }
  }

  // ----------------------------------------------------------
  // BUILD EDIT SHEET
  // ----------------------------------------------------------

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
                  (field) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildField(field),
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
                    for (final field in widget.fields)
                      field.key:
                      _controllers[field.key]!.text.trim(),
                  });
                },
                child: const Text(
                  'Save',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
