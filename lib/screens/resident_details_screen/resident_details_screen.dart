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

class ResidentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> student;
  final List<Map<String, dynamic>> rooms;

  const ResidentDetailsScreen({
    super.key,
    required this.student,
    this.rooms = const [],
  });

  @override
  State<ResidentDetailsScreen> createState() => _ResidentDetailsScreenState();
}

class _ResidentDetailsScreenState extends State<ResidentDetailsScreen> {
  late Map<String, dynamic> _student;

  final ImagePicker _picker = ImagePicker();

  bool _isSaving = false;

  static const String _filesBaseUrl =
      'http://10.143.75.72/APIs/apna_pg_api/';

  dynamic _pick(List<String> keys) {
    for (final k in keys) {
      final v = _student[k];

      if (v != null && '$v'.trim().isNotEmpty && '$v' != 'null') {
        return v;
      }
    }

    return null;
  }

  @override
  void initState() {
    super.initState();

    _student = Map<String, dynamic>.from(widget.student);

    _student['residentId'] ??= _student['resident_id'] ?? _student['id'];
    _student['pgId'] ??= _student['pg_id'];
    _student['name'] ??= _student['full_name'];

    // LOGIN CREDENTIALS
    _student['username'] ??= _student['user_name'];

    _student['dob'] = _pick([
      'dob',
      'date_of_birth',
      'dateOfBirth',
      'DOB',
      'birth_date',
    ]);

    _student['email'] ??= _student['email_address'];
    _student['joiningDate'] ??= _student['joining_date'];

    _student['documentType'] = _pick([
      'documentType',
      'document_type',
    ]);

    _student['document_name'] = _pick([
      'document_name',
      'documentName',
    ]);

    _student['documentPath'] = _pick([
      'documentPath',
      'document_path',
    ]);

    _student['photoPath'] ??= _student['photo_path'];
    _student['rent'] ??= _student['monthly_rent'];
    _student['deposit'] ??= _student['security_deposit'];

    debugPrint('========== RESIDENT DETAILS DATA ==========');
    debugPrint('STUDENT DATA: $_student');
    debugPrint('DOB: ${_student['dob']}');
    debugPrint('EMAIL: ${_student['email']}');
    debugPrint('DOCUMENT NAME: ${_student['document_name']}');
    debugPrint('DOCUMENT PATH: ${_student['documentPath']}');
    debugPrint('DOCUMENT TYPE: ${_student['documentType']}');
    debugPrint('PHOTO PATH: ${_student['photoPath']}');
    debugPrint('ALL KEYS: ${_student.keys.toList()}');
    debugPrint('============================================');

    if ('${_student['joiningDate'] ?? ''}'.trim().isEmpty) {
      _student['joiningDate'] = _currentDate();
    }

    _loadRooms();
  }

  Future<void> _loadRooms() async {
    final int? pgId = _toInt(_student['pgId']);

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
      widget.student.addAll(_student);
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

  String _text(dynamic value, {String fallback = 'Not provided'}) {
    if (value == null || '$value'.trim().isEmpty || '$value' == 'null') {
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

  int? _toInt(dynamic value) {
    if (value == null) return null;

    return int.tryParse('$value');
  }

  String _toApiDate(String value) {
    final parts = value.trim().split('/');

    if (parts.length == 3) {
      return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
    }

    return value.trim();
  }

  String _toDisplayDate(String value) {
    final String date = value.trim();

    if (date.isEmpty) return '';

    final RegExpMatch? match = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})',
    ).firstMatch(date);

    if (match != null) {
      return '${match.group(3)}/${match.group(2)}/${match.group(1)}';
    }

    return date;
  }

  bool _isNetworkPath(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  String _getFullFileUrl(String path) {
    final String cleaned = path.trim().replaceAll('\\', '/');

    if (cleaned.isEmpty) return '';

    if (_isNetworkPath(cleaned)) return cleaned;

    if (File(cleaned).existsSync()) return cleaned;

    final String rel =
    cleaned.startsWith('/') ? cleaned.substring(1) : cleaned;

    return '$_filesBaseUrl$rel';
  }

  String? _pathForSave(dynamic v) {
    final String s = v?.toString() ?? '';

    if (s.isEmpty || _isNetworkPath(s)) return null;

    return s;
  }

  bool _hasPhoto(String path) {
    if (path.isEmpty) return false;

    if (_isNetworkPath(path)) return true;

    if (File(path).existsSync()) return true;

    return true;
  }

  // ------------------------------------------------------------
  // CONTACT RESIDENT
  // ------------------------------------------------------------

  Future<void> _callResident() async {
    final phone = _text(
      _student['phone'],
      fallback: '',
    );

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
    final String roomName = '${_student['room'] ?? ''}'.trim();
    final String bedName = '${_student['bed'] ?? ''}'.trim();

    if (roomName.isEmpty || bedName.isEmpty) {
      return null;
    }

    final List<Map<String, dynamic>> rooms =
    widget.rooms.isNotEmpty ? widget.rooms : RoomDataService.rooms;

    for (final room in rooms) {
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

    return _toInt(_student['bedId'] ?? _student['bed_id']);
  }

  // ------------------------------------------------------------
  // BACKEND UPDATE
  // ------------------------------------------------------------

  Future<void> _saveResidentToBackend() async {
    final int? pgId = _toInt(_student['pgId'] ?? _student['pg_id']);

    final int? residentId = _toInt(
      _student['residentId'] ?? _student['resident_id'] ?? _student['id'],
    );

    if (pgId == null || residentId == null) {
      throw Exception('Resident ID or PG ID is missing.');
    }

    final String joiningDate =
    _toApiDate('${_student['joiningDate'] ?? ''}');

    final String dob = _toApiDate('${_student['dob'] ?? ''}');

    final double monthlyRent = _toNumber(
      _student['rent'] ??
          _student['monthlyRent'] ??
          _student['monthly_rent'] ??
          _student['rentAmount'],
    ) ??
        0;

    final double securityDeposit = _toNumber(
      _student['deposit'] ??
          _student['security_deposit'] ??
          _student['depositAmount'],
    ) ??
        0;

    await ApiService.updateResident(
      pgId: pgId,
      residentId: residentId,
      fullName: '${_student['name'] ?? _student['full_name'] ?? ''}',
      phone: '${_student['phone'] ?? ''}',
      gender: '${_student['gender'] ?? ''}',
      dob: dob,
      joiningDate: joiningDate,
      monthlyRent: monthlyRent,
      securityDeposit: securityDeposit,
      bedId: _getSelectedBedId(),
      email: _student['email']?.toString(),
      address: _student['address']?.toString(),
      photoPath: _pathForSave(
        _student['photoPath'] ?? _student['photo_path'],
      ),
      documentPath: _pathForSave(
        _student['documentPath'] ?? _student['document_path'],
      ),
    );

    await RoomDataService.loadRooms(pgId: pgId);
  }

  // ------------------------------------------------------------
  // DOCUMENTS
  // ------------------------------------------------------------

  String _pathFrom(dynamic value) {
    if (value is String) return value.trim();

    if (value is Map) {
      return '${value['path'] ?? value['filePath'] ?? value['file'] ?? value['url'] ?? ''}'
          .trim();
    }

    return '';
  }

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

    final String cleaned = key.replaceAll(
      RegExp(r'(Path|Image|File)$'),
      '',
    );

    if (cleaned.isEmpty) return 'Document';

    return '${cleaned[0].toUpperCase()}${cleaned.substring(1)}';
  }

  List<MapEntry<String, String>> _documents() {
    final List<MapEntry<String, String>> list = [];

    void add(String label, dynamic value) {
      final String path = _pathFrom(value);

      if (path.isNotEmpty) {
        list.add(MapEntry(label, _getFullFileUrl(path)));
      }
    }

    add(
      _documentLabel(
        '${_student['documentType'] ?? _student['document_type'] ?? ''}',
      ),
      _student['documentPath'] ?? _student['document_path'],
    );

    if (list.isEmpty) {
      final dynamic docs =
          _student['documents'] ?? _student['residentDocuments'];

      if (docs is Map) {
        docs.forEach((key, value) {
          add(_documentLabel('$key'), value);
        });
      } else if (docs is List) {
        for (int i = 0; i < docs.length; i++) {
          final dynamic item = docs[i];

          if (item is Map) {
            final String label =
                '${item['type'] ?? item['name'] ?? item['label'] ?? 'Document ${i + 1}'}';

            add(label, item);
          } else {
            add('Document ${i + 1}', item);
          }
        }
      }
    }

    if (list.isEmpty) {
      add(
        'Aadhaar Card',
        _student['aadhaarPath'] ?? _student['aadhaarImage'],
      );

      add(
        'PAN Card',
        _student['panPath'] ?? _student['panImage'],
      );

      add(
        'Passport',
        _student['passportPath'] ?? _student['passportImage'],
      );
    }

    return list;
  }

  List<MapEntry<String, String>> _documentDetails() {
    final List<MapEntry<String, String>> list = [];

    dynamic details = _pick([
      'documentDetails',
      'document_details',
      'documentData',
      'document_data',
      'extractedData',
      'extracted_data',
      'ocrData',
      'ocr_data',
    ]);

    for (int i = 0; i < 2; i++) {
      if (details is String && details.trim().isNotEmpty) {
        try {
          details = jsonDecode(details);
        } catch (_) {
          break;
        }
      }
    }

    void addEntry(String key, dynamic value) {
      if (value == null) return;

      if (value is Map) {
        value.forEach((k, v) => addEntry('$k', v));
        return;
      }

      if (value is List) {
        for (final item in value) {
          if (item is Map &&
              item.containsKey('value') &&
              (item.containsKey('key') || item.containsKey('label'))) {
            addEntry('${item['key'] ?? item['label']}', item['value']);
          } else if (item is Map) {
            item.forEach((k, v) => addEntry('$k', v));
          } else {
            addEntry(key, item);
          }
        }

        return;
      }

      final String text = '$value'.trim();

      if (text.isEmpty || text == 'null') return;

      list.add(MapEntry(_formatLabel(key), text));
    }

    if (details is Map || details is List) {
      addEntry('Details', details);
    } else if (details is String && details.trim().isNotEmpty) {
      list.add(MapEntry('Details', details.trim()));
    }

    if (list.isEmpty) {
      const List<String> numberKeys = [
        'documentNumber',
        'document_number',
        'aadhaar_number',
        'aadhaarNumber',
        'pan_number',
        'panNumber',
        'passport_number',
        'passportNumber',
      ];

      for (final k in numberKeys) {
        final dynamic v = _student[k];

        if (v != null && '$v'.trim().isNotEmpty && '$v' != 'null') {
          list.add(MapEntry(_formatLabel(k), '$v'.trim()));
        }
      }
    }

    final String documentName =
    '${_student['document_name'] ?? _student['documentName'] ?? ''}'
        .trim();

    if (documentName.isNotEmpty &&
        documentName != 'null' &&
        !list.any((item) => item.value == documentName)) {
      list.add(MapEntry('Document Name', documentName));
    }

    debugPrint('DOCUMENT DETAILS PARSED: $list');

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
  // PAYMENT CALCULATIONS
  // ------------------------------------------------------------

  double _rentPaid() {
    final dynamic monthlyPayments = _student['monthlyRentPayments'];

    if (monthlyPayments is Map && monthlyPayments.isNotEmpty) {
      final dynamic currentMonthPayment =
      monthlyPayments[_currentMonthKey()];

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

  double? _remainingAmount() {
    final double? rent = _toNumber(
      _student['rent'] ?? _student['monthlyRent'] ?? _student['rentAmount'],
    );

    if (rent == null) return null;

    final double remaining = rent - _rentPaid();

    return remaining > 0 ? remaining : 0;
  }

  double _depositPaid() {
    return _toNumber(
      _student['depositPaid'] ?? _student['paidDeposit'],
    ) ??
        0;
  }

  double? _remainingDeposit() {
    final double? deposit = _toNumber(
      _student['deposit'] ?? _student['depositAmount'],
    );

    if (deposit == null) return null;

    final double remaining = deposit - _depositPaid();

    return remaining > 0 ? remaining : 0;
  }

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

    if (parts.length >= 2 &&
        parts.first.isNotEmpty &&
        parts.last.isNotEmpty) {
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

      _syncToOriginal();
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
          rooms: widget.rooms.isNotEmpty
              ? widget.rooms
              : RoomDataService.rooms,
          initialValues: {
            for (final f in fields)
              f.key: (_student[f.key] ?? '').toString(),
          },
        );
      },
    );

    if (!mounted || result == null) return;

    final Map<String, dynamic> previousStudent =
    Map<String, dynamic>.from(_student);

    setState(() {
      _student.addAll(result);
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
        _student = previousStudent;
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
  // PROFILE HEADER
  // ------------------------------------------------------------

  Widget _buildProfileHeader() {
    final String name = _text(
      _student['name'] ?? _student['full_name'],
      fallback: 'Unnamed Resident',
    );

    final String phone = _text(
      _student['phone'],
      fallback: 'No phone number',
    );

    final String photoPath = _getFullFileUrl(
      '${_student['photoPath'] ?? _student['photo_path'] ?? ''}',
    );

    final bool hasPhoto = _hasPhoto(photoPath);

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
                        child: _isNetworkPath(photoPath)
                            ? Image.network(
                          photoPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return Center(child: initialsText);
                          },
                        )
                            : Image.file(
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
  // LOGIN CREDENTIALS SECTION
  // ------------------------------------------------------------

  Widget _buildLoginCredentialsSection() {
    final String username = _text(
      _student['email'] ?? _student['email_address'],
    );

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
    final bool network = _isNetworkPath(path);
    final bool fileExists = network || File(path).existsSync();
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
                      ? network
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
                  )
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
                        fileExists ? 'Document uploaded' : 'File not found',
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
                  '${_documentLabel('${_student['documentType'] ?? ''}')} Details',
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
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<String, String>> documents = _documents();

    final List<MapEntry<String, String>> documentDetails =
    _documentDetails();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        _syncToOriginal();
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
                _buildLoginCredentialsSection(),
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
                        keyboardType: TextInputType.emailAddress,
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
                      value: _text(_student['name']),
                    ),
                    _buildRow(
                      icon: Icons.phone_outlined,
                      label: 'Mobile Number',
                      value: _text(_student['phone']),
                    ),
                    _buildRow(
                      icon: Icons.email_outlined,
                      label: 'Email Address',
                      value: _text(_student['email']),
                    ),
                    _buildRow(
                      icon: Icons.cake_outlined,
                      label: 'Date of Birth',
                      value: _text(
                        _toDisplayDate('${_student['dob'] ?? ''}'),
                      ),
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
                      icon: Icons.meeting_room_outlined,
                      label: 'Room',
                      value: _text(
                        _student['room'],
                        fallback: 'Not assigned',
                      ),
                    ),
                    _buildRow(
                      icon: Icons.bed_outlined,
                      label: 'Bed',
                      value: _text(
                        _student['bed'],
                        fallback: 'Not assigned',
                      ),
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
                            _student['monthly_rent'] ??
                            _student['rentAmount'],
                      ),
                    ),
                    _buildRow(
                      icon: Icons.savings_outlined,
                      label: 'Security Deposit Set',
                      value: _money(
                        _student['deposit'] ??
                            _student['security_deposit'] ??
                            _student['depositAmount'],
                      ),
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
      for (final f in widget.fields)
        f.key: TextEditingController(
          text: f.type == _FieldType.dateOfBirth ||
              f.type == _FieldType.joiningDate
              ? _formatInitialDate(widget.initialValues[f.key] ?? '')
              : widget.initialValues[f.key] ?? '',
        ),
    };
  }

  String _formatInitialDate(String value) {
    final String date = value.trim();

    if (date.isEmpty) return '';

    final RegExpMatch? match = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})',
    ).firstMatch(date);

    if (match != null) {
      return '${match.group(3)}/${match.group(2)}/${match.group(1)}';
    }

    return date;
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
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  DateTime? _parseDate(String text) {
    final List<String> parts = text.trim().split('/');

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

    final DateTime firstDate = isDob ? DateTime(1940) : DateTime(2000);

    final DateTime lastDate =
    isDob ? now : DateTime(now.year + 1, 12, 31);

    DateTime initial = _parseDate(_controllers[field.key]!.text) ??
        (isDob
            ? DateTime(now.year - 20, now.month, now.day)
            : now);

    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: isDob ? 'Select Date of Birth' : 'Select Date of Joining',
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
    for (final f in widget.fields) {
      if (f.type == _FieldType.room) return f.key;
    }

    return null;
  }

  String? get _bedKey {
    for (final f in widget.fields) {
      if (f.type == _FieldType.bed) return f.key;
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
        .map((e) {
      if (e is Map) {
        return '${e['bed'] ?? e['bedNumber'] ?? e['number'] ?? e['name'] ?? ''}'
            .trim();
      }

      return '$e'.trim();
    })
        .where((e) => e.isNotEmpty)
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
      final int total = int.tryParse('$bedsValue'.trim()) ?? 0;

      if (total > 0) {
        allBeds = List<String>.generate(
          total,
              (i) => 'Bed ${i + 1}',
        );
      }
    }

    if (allBeds.isEmpty && availableValue is num && availableValue > 0) {
      allBeds = List<String>.generate(
        availableValue.toInt(),
            (i) => 'Bed ${i + 1}',
      );
    }

    final List<String> occupied = _stringList(occupiedValue);

    final int occupiedCount =
        int.tryParse('${room['occupied'] ?? ''}'.trim()) ??
            int.tryParse('${room['occupiedCount'] ?? ''}'.trim()) ??
            0;

    List<String> freeBeds;

    if (availableValue is List) {
      freeBeds = _stringList(availableValue);
    } else if (allBeds.isNotEmpty) {
      freeBeds = allBeds.where((bed) {
        return !occupied.any(
              (occupiedBed) =>
          _normalizeBed(occupiedBed) == _normalizeBed(bed),
        );
      }).toList();

      if (occupied.isEmpty && occupiedCount > 0) {
        final int freeCount =
        (allBeds.length - occupiedCount).clamp(0, allBeds.length);

        freeBeds = freeCount == 0 ? [] : allBeds.take(freeCount).toList();
      }
    } else {
      freeBeds = [];
    }

    if (name == ownRoom && ownBed.isNotEmpty) {
      final bool alreadyIncluded = freeBeds.any(
            (bed) => _normalizeBed(bed) == _normalizeBed(ownBed),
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
      inputFormatters: f.keyboardType == TextInputType.phone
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

  Widget _buildGenderField(_EditField f) {
    final String current = _controllers[f.key]!.text.trim().toLowerCase();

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
          color: selected ? AppColors.textWhite : AppColors.darkTextBlue,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primaryBlue,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected ? AppColors.primaryBlue : AppColors.border,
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

  Widget _buildRoomField(_EditField f) {
    final List<Map<String, dynamic>> rooms = _availableRooms();
    final String selectedRoom = _controllers[f.key]!.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(f),
        if (rooms.isEmpty)
          _hint('No rooms available')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: rooms.map((room) {
              final String name = _roomName(room);

              return _chip(
                label: '$name  •  ${_availableBeds(room).length} free',
                selected: name == selectedRoom,
                onTap: () {
                  setState(() {
                    _controllers[f.key]!.text = name;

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

  Widget _buildBedField(_EditField f) {
    final String? roomKey = _roomKey;

    final String selectedRoom =
    roomKey == null ? '' : _controllers[roomKey]!.text.trim();

    final Map<String, dynamic>? room =
    selectedRoom.isEmpty ? null : _roomByName(selectedRoom);

    final String selectedBed = _controllers[f.key]!.text.trim();

    Widget content;

    if (widget.rooms.isEmpty) {
      content = _hint('No beds available');
    } else if (room == null) {
      content = _hint('Select a room first');
    } else {
      final List<String> beds = _availableBeds(room);

      content = beds.isEmpty
          ? _hint('No beds available in this room')
          : Wrap(
        spacing: 8,
        runSpacing: 8,
        children: beds.map((bed) {
          final bool selected =
              _normalizeBed(bed) == _normalizeBed(selectedBed);

          return _chip(
            label: bed,
            selected: selected,
            onTap: () {
              setState(() {
                _controllers[f.key]!.text = bed;
              });
            },
          );
        }).toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(f),
        content,
      ],
    );
  }

  Widget _buildField(_EditField f) {
    switch (f.type) {
      case _FieldType.dateOfBirth:
      case _FieldType.joiningDate:
        return _buildDateField(f);

      case _FieldType.gender:
        return _buildGenderField(f);

      case _FieldType.room:
        return _buildRoomField(f);

      case _FieldType.bed:
        return _buildBedField(f);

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