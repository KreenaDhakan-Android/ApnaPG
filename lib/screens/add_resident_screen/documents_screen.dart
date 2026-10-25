import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/add_resident_screen/aadhaar_card_scanning/aadhaar_scanning_screen.dart';
import 'package:apna_pg/screens/add_resident_screen/pan_card_scanning/pan_scanning_screen.dart';
import 'package:apna_pg/screens/add_resident_screen/passport_scanning/passport_scanning_screen.dart';
import 'package:apna_pg/screens/add_resident_screen/assign_room_screen.dart';
import 'package:apna_pg/services/room_data_service.dart';

class DocumentsScreen extends StatefulWidget {
  // Resident data received from BasicInfoScreen
  final Map<String, dynamic> residentData;

  const DocumentsScreen({super.key, required this.residentData});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  // ------------------------------------------------------------
  // DOCUMENT VALUES
  // ------------------------------------------------------------

  String? _aadhaarDocument;
  String? _panDocument;
  String? _passportDocument;
  String? _photoDocument;

  // Paths of the uploaded identity documents
  String? _aadhaarPath;
  String? _panPath;
  String? _passportPath;

  // Path of the passport size photo
  String? _photoPath;

  // Scanned details of each document
  Map<String, String?>? _aadhaarDetails;
  Map<String, String?>? _panDetails;
  Map<String, String?>? _passportDetails;

  // Aadhaar is selected by default
  String _selectedDocumentType = 'aadhaar';

  // ------------------------------------------------------------
  // GET UPLOADED IDENTITY DOCUMENT TYPE
  // ------------------------------------------------------------

  String? _getUploadedIdentityDocumentType() {
    if (_aadhaarDocument != null) {
      return 'aadhaar';
    }

    if (_panDocument != null) {
      return 'pan';
    }

    if (_passportDocument != null) {
      return 'passport';
    }

    return null;
  }

  // ------------------------------------------------------------
  // CHECK IF DOCUMENT TYPE IS DISABLED
  // ------------------------------------------------------------

  bool _isDocumentTypeDisabled(String documentType) {
    final String? uploadedType = _getUploadedIdentityDocumentType();

    return uploadedType != null && uploadedType != documentType;
  }

  // ------------------------------------------------------------
  // NEXT BUTTON
  // ------------------------------------------------------------

  Future<void> _goToNextStep() async {
    // Only the details that were actually extracted are saved.
    final Map<String, String> savedDetails = {};

    final Map<String, String?>? selectedDetails = _getSelectedDetails();

    if (selectedDetails != null) {
      selectedDetails.forEach((key, value) {
        if ((value ?? '').trim().isNotEmpty) {
          savedDetails[key] = value!.trim();
        }
      });
    }

    // Add the passport size photo path and the identity document
    // information to the resident data.
    final Map<String, dynamic> residentDataWithPhoto = {
      ...widget.residentData,
      'photoPath': _photoPath,
      'documentType': _selectedDocumentType,
      'documentName': _getSelectedDocument(),
      'documentPath': _getSelectedDocumentPath(),
      'documentDetails': savedDetails,
    };

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AssignRoomScreen(
          residentData: residentDataWithPhoto,
          rooms: RoomDataService.rooms,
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
  // GET SELECTED DOCUMENT
  // ------------------------------------------------------------

  String? _getSelectedDocument() {
    switch (_selectedDocumentType) {
      case 'aadhaar':
        return _aadhaarDocument;
      case 'pan':
        return _panDocument;
      case 'passport':
        return _passportDocument;
      default:
        return null;
    }
  }

  // ------------------------------------------------------------
  // GET SELECTED DOCUMENT PATH
  // ------------------------------------------------------------

  String? _getSelectedDocumentPath() {
    switch (_selectedDocumentType) {
      case 'aadhaar':
        return _aadhaarPath;
      case 'pan':
        return _panPath;
      case 'passport':
        return _passportPath;
      default:
        return null;
    }
  }

  // ------------------------------------------------------------
  // GET SELECTED DOCUMENT DETAILS
  // ------------------------------------------------------------

  Map<String, String?>? _getSelectedDetails() {
    switch (_selectedDocumentType) {
      case 'aadhaar':
        return _aadhaarDetails;
      case 'pan':
        return _panDetails;
      case 'passport':
        return _passportDetails;
      default:
        return null;
    }
  }

  // ------------------------------------------------------------
  // DOCUMENT TYPE TITLE
  // ------------------------------------------------------------

  String _getSelectedDocumentTitle() {
    switch (_selectedDocumentType) {
      case 'aadhaar':
        return 'Aadhaar Card';
      case 'pan':
        return 'PAN Card';
      case 'passport':
        return 'Passport';
      default:
        return 'Aadhaar Card';
    }
  }

  // ------------------------------------------------------------
  // DOCUMENT TYPE SUBTITLE
  // ------------------------------------------------------------

  String _getSelectedDocumentSubtitle() {
    switch (_selectedDocumentType) {
      case 'aadhaar':
        return 'Upload resident Aadhaar card';
      case 'pan':
        return 'Upload resident PAN card';
      case 'passport':
        return 'Upload resident passport';
      default:
        return 'Upload resident Aadhaar card';
    }
  }

  // ------------------------------------------------------------
  // DOCUMENT TYPE ICON
  // ------------------------------------------------------------

  IconData _getSelectedDocumentIcon() {
    switch (_selectedDocumentType) {
      case 'aadhaar':
        return Icons.badge_outlined;
      case 'pan':
        return Icons.credit_card_outlined;
      case 'passport':
        return Icons.public_rounded;
      default:
        return Icons.badge_outlined;
    }
  }

  // ------------------------------------------------------------
  // SELECT DOCUMENT TYPE
  // ------------------------------------------------------------

  void _selectDocumentType(String documentType) {
    if (_isDocumentTypeDisabled(documentType)) {
      return;
    }

    setState(() {
      _selectedDocumentType = documentType;
    });
  }

  // ------------------------------------------------------------
  // SHOW DOCUMENT OPTIONS
  // ------------------------------------------------------------

  void _showDocumentOptions({required String documentType}) {
    final bool isPhoto = documentType == 'photo';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // HANDLE
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

                // TITLE
                Text(
                  isPhoto ? 'Upload Photo' : 'Upload Document',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  isPhoto
                      ? 'Choose how you want to add the photo.'
                      : 'Choose how you want to submit the document.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 20),

                // CAMERA
                _uploadOption(
                  icon: Icons.camera_alt_outlined,
                  title: 'Take Photo',
                  subtitle: isPhoto
                      ? 'Use camera to upload the photo'
                      : 'Use camera to upload the document',
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromCamera(documentType: documentType);
                  },
                ),

                const SizedBox(height: 10),

                // GALLERY
                _uploadOption(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from Gallery',
                  subtitle: 'Select an image from your gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromGallery(documentType: documentType);
                  },
                ),

                // DOCUMENT
                if (!isPhoto) ...[
                  const SizedBox(height: 10),
                  _uploadOption(
                    icon: Icons.insert_drive_file_outlined,
                    title: 'Choose Document',
                    subtitle: 'Select a PDF or document from your device',
                    onTap: () {
                      Navigator.pop(context);
                      _pickDocument(documentType: documentType);
                    },
                  ),
                ],

                const SizedBox(height: 14),

                // CANCEL
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(
                        color: AppColors.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
  // UPLOAD OPTION
  // ------------------------------------------------------------

  Widget _uploadOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // ICON
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FA),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: AppColors.primaryBlue,
                size: 22,
              ),
            ),

            const SizedBox(width: 12),

            // TEXT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // CAMERA
  // ------------------------------------------------------------

  Future<void> _pickFromCamera({
    required String documentType,
  }) async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 100,
      maxWidth: 3000,
      maxHeight: 3000,
    );

    if (image == null) {
      return;
    }

    await _setSelectedDocument(
      documentType: documentType,
      fileName: image.name,
      documentPath: image.path,
    );
  }

  // ------------------------------------------------------------
  // GALLERY
  // ------------------------------------------------------------

  Future<void> _pickFromGallery({
    required String documentType,
  }) async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null) {
      return;
    }

    await _setSelectedDocument(
      documentType: documentType,
      fileName: image.name,
      documentPath: image.path,
    );
  }

  // ------------------------------------------------------------
  // DOCUMENT PICKER
  // ------------------------------------------------------------

  Future<void> _pickDocument({
    required String documentType,
  }) async {
    final FilePickerResult? result =
    await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    final String fileName = result.files.first.name;
    final String? documentPath = result.files.first.path;

    if (documentPath == null) {
      return;
    }

    await _setSelectedDocument(
      documentType: documentType,
      fileName: fileName,
      documentPath: documentPath,
    );
  }

  // ------------------------------------------------------------
  // SET SELECTED DOCUMENT
  // ------------------------------------------------------------

  Future<void> _setSelectedDocument({
    required String documentType,
    required String fileName,
    required String documentPath,
  }) async {
    // AADHAAR
    if (documentType == 'aadhaar') {
      final Map<String, String?>? details =
      await Navigator.push<Map<String, String?>>(
        context,
        MaterialPageRoute(
          builder: (context) => AadhaarScanningScreen(
            documentPath: documentPath,
          ),
        ),
      );

      if (!mounted) {
        return;
      }

      if (details != null) {
        setState(() {
          _aadhaarDocument = fileName;
          _aadhaarPath = documentPath;
          _aadhaarDetails = details;
        });

        _showMessage('Aadhaar details extracted successfully');
      }

      return;
    }

    // PAN CARD
    if (documentType == 'pan') {
      final Map<String, String?>? details =
      await Navigator.push<Map<String, String?>>(
        context,
        MaterialPageRoute(
          builder: (context) => PanScanningScreen(
            documentPath: documentPath,
          ),
        ),
      );

      if (!mounted) {
        return;
      }

      if (details != null) {
        setState(() {
          _panDocument = fileName;
          _panPath = documentPath;
          _panDetails = details;
        });

        _showMessage('PAN details extracted successfully');
      }

      return;
    }

    // PASSPORT
    if (documentType == 'passport') {
      final Map<String, String?>? details =
      await Navigator.push<Map<String, String?>>(
        context,
        MaterialPageRoute(
          builder: (context) => PassportScanningScreen(
            documentPath: documentPath,
          ),
        ),
      );

      if (!mounted) {
        return;
      }

      if (details != null) {
        setState(() {
          _passportDocument = fileName;
          _passportPath = documentPath;
          _passportDetails = details;
        });

        _showMessage('Passport details extracted successfully');
      }

      return;
    }

    // PASSPORT SIZE PHOTO
    if (documentType == 'photo') {
      if (!mounted) {
        return;
      }

      setState(() {
        _photoDocument = fileName;
        _photoPath = documentPath;
      });

      _showMessage('Photo selected successfully');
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
      ),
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
              _stepCircle(
                number: '1',
                isActive: true,
                isCompleted: true,
              ),
              Expanded(
                child: Container(
                  height: 1.5,
                  color: AppColors.primaryBlue,
                ),
              ),
              _stepCircle(
                number: '2',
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
                  style: TextStyle(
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
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              Expanded(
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
            : const Color(0xFFE8EEF2),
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
              : const Color(0xFF59636A),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DOCUMENT TYPE SELECTOR
  // ------------------------------------------------------------

  Widget _buildDocumentTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Document Type',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Select the identity document you want to upload.',
          style: TextStyle(
            fontSize: 11.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _documentTypeOption(
                title: 'Aadhaar Card',
                icon: Icons.badge_outlined,
                documentType: 'aadhaar',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _documentTypeOption(
                title: 'PAN Card',
                icon: Icons.credit_card_outlined,
                documentType: 'pan',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _documentTypeOption(
                title: 'Passport',
                icon: Icons.public_rounded,
                documentType: 'passport',
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // DOCUMENT TYPE OPTION
  // ------------------------------------------------------------

  Widget _documentTypeOption({
    required String title,
    required IconData icon,
    required String documentType,
  }) {
    final bool isSelected =
        _selectedDocumentType == documentType;

    final bool isDisabled =
    _isDocumentTypeDisabled(documentType);

    return InkWell(
      // Disable the other document options after an upload.
      onTap: isDisabled
          ? null
          : () {
        _selectDocumentType(documentType);
      },
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 92,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDisabled
              ? const Color(0xFFF1F3F5)
              : isSelected
              ? const Color(0xFFEAF2FA)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryBlue
                : AppColors.border,
            width: isSelected ? 1.3 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryBlue
                          : const Color(0xFFB8C1C7),
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                      : null,
                ),
                const SizedBox(width: 5),
                Icon(
                  icon,
                  size: 19,
                  color: isDisabled
                      ? AppColors.textLight
                      : isSelected
                      ? AppColors.primaryBlue
                      : AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected
                    ? FontWeight.w700
                    : FontWeight.w600,
                color: isDisabled
                    ? AppColors.textLight
                    : isSelected
                    ? AppColors.primaryBlue
                    : AppColors.textPrimary,
              ),
            ),
            if (documentType == 'aadhaar') ...[
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Default',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // FORMAT DETAIL LABEL
  // ------------------------------------------------------------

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
        .map(
          (word) =>
      word[0].toUpperCase() + word.substring(1),
    )
        .join(' ');
  }

  // ------------------------------------------------------------
  // SCANNED DETAILS CARD
  // ------------------------------------------------------------

  Widget _buildScannedDetails() {
    final Map<String, String?>? details =
    _getSelectedDetails();

    if (_getSelectedDocument() == null || details == null) {
      return const SizedBox.shrink();
    }

    final List<MapEntry<String, String?>> entries =
    details.entries
        .where(
          (entry) =>
      (entry.value ?? '').trim().isNotEmpty,
    )
        .toList();

    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              children: [
                const Icon(
                  Icons.document_scanner_outlined,
                  size: 18,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_getSelectedDocumentTitle()} Details',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Details extracted from the uploaded document.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),

            // DETAIL ROWS
            ...List.generate(entries.length, (index) {
              final MapEntry<String, String?> entry =
              entries[index];

              return Column(
                children: [
                  if (index != 0)
                    const Divider(
                      height: 1,
                      color: AppColors.border,
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                    ),
                    child: Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Text(
                            _formatLabel(entry.key),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 6,
                          child: Text(
                            entry.value!.trim(),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // PHOTO UPLOAD BOX
  // ------------------------------------------------------------

  Widget _buildPhotoUploadBox({
    required String subtitle,
  }) {
    return InkWell(
      onTap: () {
        _showDocumentOptions(documentType: 'photo');
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          vertical: 22,
          horizontal: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.primaryBlue,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF2FA),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.add_a_photo_outlined,
                size: 24,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap to upload  •  JPG or PNG',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DOCUMENT CARD
  // ------------------------------------------------------------

  Widget _documentCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required String? selectedFile,
    required String documentType,
    bool required = true,
    String? imagePath,
  }) {
    final bool hasDocument = selectedFile != null;
    final bool isPhoto = documentType == 'photo';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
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
        ),

        // PHOTO: IMAGE FILLS THE CONTAINER AFTER UPLOAD
        if (isPhoto && hasDocument && imagePath != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 260,
                  color: AppColors.surface,
                  child: Image.file(
                    File(imagePath),
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 40,
                          color: AppColors.textSecondary,
                        ),
                      );
                    },
                  ),
                ),

                // CHANGE PHOTO BUTTON
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    color: AppColors.primaryBlue,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: () {
                        _showDocumentOptions(
                          documentType: 'photo',
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              color: AppColors.textWhite,
                              size: 16,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Change Photo',
                              style: TextStyle(
                                color: AppColors.textWhite,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // DELETE PHOTO BUTTON
                Positioned(
                  top: 10,
                  left: 10,
                  child: Material(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _photoDocument = null;
                          _photoPath = null;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: hasDocument
                    ? AppColors.primaryBlue
                    : AppColors.border,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                // PHOTO UPLOAD BOX BEFORE UPLOAD
                if (isPhoto && !hasDocument)
                  _buildPhotoUploadBox(subtitle: subtitle)
                else
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: hasDocument
                              ? const Color(0xFFEAF2FA)
                              : const Color(0xFFF3F5F6),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          icon,
                          size: 21,
                          color: hasDocument
                              ? AppColors.primaryBlue
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasDocument
                                  ? selectedFile
                                  : subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: hasDocument
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: hasDocument
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                            if (!hasDocument) ...[
                              const SizedBox(height: 4),
                              const Text(
                                'PDF, JPG or PNG',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: hasDocument
                            ? null
                            : () {
                          _showDocumentOptions(
                            documentType: documentType,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: hasDocument
                                ? AppColors.success
                                : AppColors.primaryBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                hasDocument
                                    ? Icons.check_circle_rounded
                                    : Icons.upload_file_rounded,
                                size: 16,
                                color: AppColors.textWhite,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                hasDocument
                                    ? 'Uploaded'
                                    : 'Upload Document',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textWhite,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                // DOCUMENT UPLOAD STATUS
                if (hasDocument && !isPhoto) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5ED),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 7),
                        const Expanded(
                          child: Text(
                            'Document uploaded successfully',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              if (documentType == 'aadhaar') {
                                _aadhaarDocument = null;
                                _aadhaarPath = null;
                                _aadhaarDetails = null;
                              } else if (documentType == 'pan') {
                                _panDocument = null;
                                _panPath = null;
                                _panDetails = null;
                              } else if (documentType == 'passport') {
                                _passportDocument = null;
                                _passportPath = null;
                                _passportDetails = null;
                              }
                            });
                          },
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // The selected identity document and passport photo
    // are required before continuing.
    final bool canContinue =
        _getSelectedDocument() != null && _photoDocument != null;

    return Scaffold(
      backgroundColor: AppColors.background,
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
          'Add Resident',
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // EXISTING STEP INDICATOR
            _buildStepIndicator(),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  20,
                  18,
                  20,
                  25,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Resident Documents',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Upload the required documents of the resident.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // DOCUMENT TYPE SELECTOR
                    _buildDocumentTypeSelector(),

                    const SizedBox(height: 18),

                    // SELECTED DOCUMENT
                    _documentCard(
                      title: _getSelectedDocumentTitle(),
                      subtitle: _getSelectedDocumentSubtitle(),
                      icon: _getSelectedDocumentIcon(),
                      selectedFile: _getSelectedDocument(),
                      documentType: _selectedDocumentType,
                    ),

                    // SCANNED DETAILS
                    _buildScannedDetails(),

                    const SizedBox(height: 16),

                    // PASSPORT PHOTO
                    _documentCard(
                      title: 'Passport Size Photo',
                      subtitle: 'Upload resident passport size photo',
                      icon: Icons.person_outline_rounded,
                      selectedFile: _photoDocument,
                      documentType: 'photo',
                      imagePath: _photoPath,
                    ),

                    const SizedBox(height: 22),

                    // NEXT BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed:
                        canContinue ? _goToNextStep : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          disabledBackgroundColor: AppColors.border,
                          foregroundColor: AppColors.textWhite,
                          disabledForegroundColor:
                          AppColors.textSecondary,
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