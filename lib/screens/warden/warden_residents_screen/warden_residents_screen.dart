import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/constants/api_config.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/services/resident_data_service.dart';

import 'package:apna_pg/screens/add_resident_screen/basic_info_screen.dart';

import 'package:apna_pg/screens/warden/warden_resident_details_screen/warden_resident_details_screen.dart';

class WardenResidentsScreen extends StatefulWidget {
  const WardenResidentsScreen({super.key});

  @override
  State<WardenResidentsScreen> createState() =>
      _WardenResidentsScreenState();
}

class _WardenResidentsScreenState extends State<WardenResidentsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  bool _isLoadingResidents = false;
  bool _isAddingResident = false;

  int? _assignedPgId;
  String _assignedPgName = '';

  List<Map<String, dynamic>> get residents =>
      ResidentDataService.residents;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });

    _loadResidents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // CONVERT DATABASE PHOTO PATH INTO COMPLETE IMAGE URL
  // ------------------------------------------------------------

  String _buildResidentPhotoUrl(dynamic photoPath) {
    final String path = (photoPath ?? '').toString().trim();

    if (path.isEmpty) return '';

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    final String relativePath =
    path.replaceFirst(RegExp(r'^/+'), '');

    return Uri.parse(ApiConfig.baseUrl)
        .resolve(relativePath)
        .toString();
  }

  // ------------------------------------------------------------
  // FETCH RESIDENTS FROM WARDEN'S ASSIGNED PG
  // ------------------------------------------------------------

  Future<void> _loadResidents({bool showError = true}) async {
    if (_isLoadingResidents) return;

    setState(() {
      _isLoadingResidents = true;
    });

    try {
      final dashboardResponse =
      await ApiService.getWardenDashboard();

      final dashboardData = dashboardResponse['data'];

      if (dashboardData is! Map) {
        throw Exception('Invalid warden dashboard response');
      }

      final pgData = dashboardData['pg'];

      if (pgData is! Map) {
        throw Exception('Warden PG details not found');
      }

      final int? pgId = int.tryParse(
        '${pgData['pg_id'] ?? pgData['id'] ?? ''}',
      );

      if (pgId == null || pgId <= 0) {
        throw Exception('Valid assigned PG ID not found');
      }

      final String pgName =
      (pgData['pg_name'] ?? pgData['name'] ?? '').toString();

      _assignedPgId = pgId;
      _assignedPgName = pgName;

      final residentResponse =
      await ApiService.getAllResidents(pgId: pgId);

      final residentData = residentResponse['data'];

      final rawResidents =
      residentData is Map ? residentData['residents'] : null;

      if (rawResidents is! List) {
        throw Exception('Invalid resident response received');
      }

      final List<Map<String, dynamic>> fetchedResidents = [];

      for (final item in rawResidents) {
        if (item is! Map) continue;

        final resident = Map<String, dynamic>.from(item);

        final String residentPhotoUrl =
        _buildResidentPhotoUrl(resident['photo_path']);

        fetchedResidents.add({
          ...resident,

          'residentId':
          resident['resident_id'] ?? resident['id'],

          'name': resident['full_name'] ?? '',
          'phone': resident['phone'] ?? '',
          'email': resident['email'] ?? '',

          'pg': pgName,
          'pgId': pgId,

          'roomId': resident['room_id'],
          'room': resident['room_number']?.toString() ?? '',
          'bedId': resident['bed_id'],
          'bed': resident['bed_number']?.toString() ?? '',

          'photoPath': residentPhotoUrl,

          'joiningDate':
          resident['joining_date'] ?? '',
          'course': resident['course'] ?? '',
          'year': resident['year'] ?? '',
          'college': resident['college'] ?? '',

          'documentName': resident['document_name'] ?? '',
          'documentType': resident['document_type'] ?? '',
          'documentPath': resident['document_path'] ?? '',
        });

        debugPrint('Resident photo URL: $residentPhotoUrl');
      }

      if (!mounted) return;

      setState(() {
        ResidentDataService.residents
          ..clear()
          ..addAll(fetchedResidents);
      });

      debugPrint('========== WARDEN RESIDENT FETCH DEBUG ==========');
      debugPrint('Assigned PG ID: $pgId');
      debugPrint('Assigned PG Name: $pgName');
      debugPrint('Total residents fetched: ${fetchedResidents.length}');
      debugPrint('Residents: $fetchedResidents');
      debugPrint('=================================================');
    } catch (e) {
      debugPrint('WARDEN RESIDENT FETCH ERROR: $e');

      if (!mounted) return;

      if (showError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to fetch residents: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingResidents = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // ADD RESIDENT
  // ------------------------------------------------------------

  Future<void> _openAddResident() async {
    if (_isAddingResident) return;

    setState(() {
      _isAddingResident = true;
    });

    try {
      final dashboardResponse =
      await ApiService.getWardenDashboard();

      final dashboardData = dashboardResponse['data'];

      if (dashboardData is! Map) {
        throw Exception('Invalid warden dashboard response');
      }

      final pgData = dashboardData['pg'];

      if (pgData is! Map) {
        throw Exception('Assigned PG details not found');
      }

      final int? pgId = int.tryParse(
        '${pgData['pg_id'] ?? pgData['id'] ?? ''}',
      );

      if (pgId == null || pgId <= 0) {
        throw Exception('Valid assigned PG ID not found');
      }

      final String pgName =
      (pgData['pg_name'] ?? pgData['name'] ?? '').toString();

      final Map<String, dynamic> assignedPg = {
        ...Map<String, dynamic>.from(pgData),
        'id': pgId,
        'pg_id': pgId,
        'name': pgName,
        'pg_name': pgName,
      };

      if (!mounted) return;

      final result = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
          builder: (context) => BasicInfoScreen(
            pgs: [assignedPg],
            userRole: 'warden',
          ),
        ),
      );

      if (!mounted) return;

      debugPrint('ADD RESIDENT RESULT: $result');

      if (result != null) {
        final addedResident = await ApiService.addResident(
          pgId: int.parse('${result['pgId']}'),
          roomId: int.parse('${result['roomId']}'),
          bedNumber: int.parse('${result['bedNumber']}'),
          fullName: '${result['name'] ?? result['fullName'] ?? ''}',
          email: '${result['email'] ?? ''}',
          phone: '${result['phone'] ?? ''}',
          gender: '${result['gender'] ?? ''}',
          dob: _toApiDate(result['dob']),
          joiningDate:
          _toApiDate(result['joining_date'] ?? result['joiningDate']),
          monthlyRent: '${result['rent'] ?? ''}',
          securityDeposit: '${result['deposit'] ?? ''}',
          depositPaid: '${result['depositPaid'] ?? 0}',
          documentType: '${result['documentType'] ?? ''}',
          documentName: '${result['documentName'] ?? ''}',
          photoPath: '${result['photoPath'] ?? ''}',
          documentPath: '${result['documentPath'] ?? ''}',
          documentDetails: result['documentDetails'] is Map
              ? Map<String, dynamic>.from(result['documentDetails'])
              : null,
        );

        if (!mounted) return;

        debugPrint('ADD RESIDENT RESPONSE DATA: $addedResident');

        // Capture credentials immediately from the API response.
        final String username =
        (addedResident['username'] ?? '').toString();
        final String temporaryPassword =
        (addedResident['temporary_password'] ?? '').toString();

        await _loadResidents(showError: false);

        if (!mounted) return;

        await _showCredentialsDialog(
          username: username,
          temporaryPassword: temporaryPassword,
        );
      }

      await _loadResidents(showError: false);
    } catch (e) {
      debugPrint('WARDEN ADD RESIDENT ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open Add Resident: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAddingResident = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // ATTRACTIVE RESIDENT CREDENTIALS DIALOG
  // ------------------------------------------------------------

  Future<void> _showCredentialsDialog({
    required String username,
    required String temporaryPassword,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withOpacity(0.18),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Blue header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryBlue,
                        Color(0xFF0875C9),
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Resident Added!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Login credentials have been generated successfully.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.88),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                // Dialog content
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.primaryBlue,
                            size: 19,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Resident Login Details',
                            style: TextStyle(
                              color: AppColors.darkTextBlue,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Username card
                      _buildCredentialCard(
                        icon: Icons.person_outline_rounded,
                        label: 'USERNAME',
                        value: username,
                      ),

                      const SizedBox(height: 12),

                      // Password card
                      _buildCredentialCard(
                        icon: Icons.key_rounded,
                        label: 'TEMPORARY PASSWORD',
                        value: temporaryPassword,
                      ),

                      const SizedBox(height: 16),

                      // Information note
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E7),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: const Color(0xFFFFE3A3),
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFFB7791F),
                              size: 18,
                            ),
                            SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'Please share these credentials securely with the resident. The password is shown only during registration.',
                                style: TextStyle(
                                  color: Color(0xFF805B19),
                                  fontSize: 11.5,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Done button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                          },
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
                              Icon(Icons.check_circle_outline_rounded,
                                  size: 19),
                              SizedBox(width: 8),
                              Text(
                                'Done',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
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
      },
    );
  }

  // ------------------------------------------------------------
  // CREDENTIAL CARD
  // ------------------------------------------------------------

  Widget _buildCredentialCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FF),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFDCEBFA)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 5),
                SelectableText(
                  value.isEmpty ? 'Not available' : value,
                  style: const TextStyle(
                    color: AppColors.darkTextBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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
  // CONFIRM AND SOFT DELETE RESIDENT
  // ------------------------------------------------------------

  Future<bool> _confirmDeleteResident(
      Map<String, dynamic> resident,
      ) async {
    final String name =
    (resident['name'] ?? 'This resident').toString();

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Delete Resident?',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.darkTextBlue,
            ),
          ),
          content: Text(
            '$name will be removed from the list.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return false;

    try {
      final int? pgId = int.tryParse(
        '${resident['pgId'] ?? _assignedPgId ?? ''}',
      );

      final int? residentId = int.tryParse(
        '${resident['residentId'] ?? resident['resident_id'] ?? resident['id'] ?? ''}',
      );

      if (pgId == null || residentId == null) {
        throw Exception('Resident ID or PG ID not found');
      }

      await ApiService.deleteResident(
        pgId: pgId,
        residentId: residentId,
      );

      return true;
    } catch (e) {
      debugPrint('WARDEN DELETE RESIDENT ERROR: $e');

      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete resident: $e'),
          backgroundColor: Colors.red,
        ),
      );

      return false;
    }
  }

  // ------------------------------------------------------------
  // REMOVE RESIDENT FROM LOCAL LIST AFTER SUCCESSFUL DELETION
  // ------------------------------------------------------------

  void _onResidentDismissed(
      Map<String, dynamic> resident,
      ) {
    setState(() {
      ResidentDataService.residents.removeWhere((item) {
        return item['residentId'] == resident['residentId'];
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Resident removed successfully'),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
  }

  // ------------------------------------------------------------
  // FILTER RESIDENTS
  // ------------------------------------------------------------

  List<Map<String, dynamic>> get _filteredResidents {
    return residents.where((resident) {
      final name =
      '${resident['name'] ?? ''}'.toLowerCase();

      final phone =
      '${resident['phone'] ?? ''}'.toLowerCase();

      final room =
      '${resident['room'] ?? ''}'.toLowerCase();

      return name.contains(_searchQuery) ||
          phone.contains(_searchQuery) ||
          room.contains(_searchQuery);
    }).toList();
  }

  // ------------------------------------------------------------
  // HELPERS
  // ------------------------------------------------------------

  String _value(
      dynamic value, {
        String fallback = 'Not provided',
      }) {
    if (value == null || '$value'.trim().isEmpty) {
      return fallback;
    }

    return '$value'.trim();
  }

  // Converts "18 / 11 / 2026" or "18/11/2026" into "2026-11-18".
  // If it is already YYYY-MM-DD, it is returned unchanged.
  String _toApiDate(dynamic value) {
    final String text = '${value ?? ''}'.replaceAll(' ', '').trim();

    if (text.isEmpty) return '';

    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) {
      return text;
    }

    final parts = text.split('/');

    if (parts.length == 3) {
      final day = parts[0].padLeft(2, '0');
      final month = parts[1].padLeft(2, '0');
      final year = parts[2];
      return '$year-$month-$day';
    }

    return text;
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
  // CALL RESIDENT
  // ------------------------------------------------------------

  Future<void> _callResident(String phone) async {
    if (phone.trim().isEmpty ||
        phone == 'Not provided') {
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
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to make a call'),
        ),
      );
    }
  }

  // ------------------------------------------------------------
  // RESIDENT DETAILS
  // ------------------------------------------------------------

  void _showResidentDetails(
      Map<String, dynamic> resident,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WardenResidentDetailsScreen(
          resident: resident,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // RESIDENT AVATAR
  // ------------------------------------------------------------

  Widget _buildAvatar(
      String name,
      String photoPath, {
        double size = 54,
      }) {
    final initials = _getInitials(name);

    final bool isNetworkPhoto =
        photoPath.startsWith('http://') ||
            photoPath.startsWith('https://');

    final bool hasLocalPhoto =
        photoPath.isNotEmpty &&
            !isNetworkPhoto &&
            File(photoPath).existsSync();

    final Widget initialsText = Text(
      initials,
      style: TextStyle(
        color: AppColors.primaryBlue,
        fontSize: size * 0.30,
        fontWeight: FontWeight.w800,
      ),
    );

    return Container(
      width: size,
      height: size,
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
      child: isNetworkPhoto
          ? ClipOval(
        child: SizedBox.expand(
          child: Image.network(
            photoPath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return Center(child: initialsText);
            },
          ),
        ),
      )
          : hasLocalPhoto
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
    );
  }

  // ------------------------------------------------------------
  // HEADER
  // ------------------------------------------------------------

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.textWhite.withOpacity(0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.textWhite.withOpacity(0.22),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.textWhite.withOpacity(0.20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.people_alt_rounded,
                color: AppColors.textWhite,
                size: 20,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              residents.length.toString(),
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Total Residents',
              style: TextStyle(
                color: AppColors.textWhite.withOpacity(0.85),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SEARCH
  // ------------------------------------------------------------

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText:
            'Search resident by name, phone or room...',
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.primaryBlue,
              size: 22,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
              onPressed: () {
                _searchController.clear();
              },
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
            )
                : null,
            border: InputBorder.none,
            contentPadding:
            const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // RESIDENT CARD
  // ------------------------------------------------------------

  Widget _buildResidentCard(
      Map<String, dynamic> resident,
      ) {
    final String name =
    (resident['name'] ?? '').toString();

    final String phone =
    (resident['phone'] ?? '').toString();

    final String pg =
    (resident['pg'] ?? '').toString();

    final String room =
    (resident['room'] ?? '').toString();

    final String bed =
    (resident['bed'] ?? '').toString();

    final String photoPath =
    (resident['photoPath'] ?? '').toString();

    return GestureDetector(
      onTap: () => _showResidentDetails(resident),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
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
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAvatar(
                  name,
                  photoPath,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty
                            ? 'Unnamed Resident'
                            : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkTextBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_outlined,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              phone.isEmpty
                                  ? 'No phone number'
                                  : phone,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (pg.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(
                              Icons.apartment_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                pg,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Call resident',
                  onPressed: phone.isEmpty
                      ? null
                      : () => _callResident(phone),
                  icon: const Icon(
                    Icons.call_outlined,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildRoomInfo(
                      icon: Icons.meeting_room_outlined,
                      label: 'Room',
                      value: room.isEmpty
                          ? 'Not assigned'
                          : room,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: AppColors.divider,
                  ),
                  Expanded(
                    child: _buildRoomInfo(
                      icon: Icons.bed_outlined,
                      label: 'Bed',
                      value: bed.isEmpty
                          ? 'Not assigned'
                          : bed,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: AppColors.divider,
                  ),
                  Expanded(
                    child: _buildRoomInfo(
                      icon: Icons.arrow_forward_ios_rounded,
                      label: 'View',
                      value: 'Details',
                      showArrow: true,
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

  // ------------------------------------------------------------
  // ROOM AND BED INFORMATION
  // ------------------------------------------------------------

  Widget _buildRoomInfo({
    required IconData icon,
    required String label,
    required String value,
    bool showArrow = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.primaryBlue,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9.5,
                ),
              ),
              const SizedBox(height: 1),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.darkTextBlue,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (showArrow) ...[
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 8,
                      color: AppColors.primaryBlue,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // EMPTY STATE
  // ------------------------------------------------------------

  Widget _buildEmptyState({
    required bool isSearching,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryBlue.withOpacity(0.16),
                    AppColors.primaryBlue.withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearching
                    ? Icons.search_off_rounded
                    : Icons.person_search_rounded,
                size: 40,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Residents Found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextBlue,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              isSearching
                  ? 'Try searching with a different name, phone number or room.'
                  : 'Resident records will appear here once available.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final filteredResidents = _filteredResidents;


    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        centerTitle: false,
        title: const Text(
          'Residents',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoadingResidents
                ? null
                : () => _loadResidents(),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh residents',
          ),
          const SizedBox(width: 4),
        ],
      ),

      // FLOATING ADD RESIDENT BUTTON
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isAddingResident ? null : _openAddResident,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Resident',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(26),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryBlue,
                    AppColors.primaryBlue.withOpacity(0.80),
                  ],
                ),
              ),
              child: Column(
                children: [
                  _buildHeader(),
                  _buildSearchBar(),
                ],
              ),
            ),
            Expanded(
              child: _isLoadingResidents && residents.isEmpty
                  ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryBlue,
                ),
              )
                  : filteredResidents.isEmpty
                  ? _buildEmptyState(
                isSearching: _searchQuery.isNotEmpty,
              )
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  20,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: filteredResidents.length,
                itemBuilder: (context, index) {
                  final resident = filteredResidents[index];

                  final residentId =
                      resident['residentId'] ??
                          resident['resident_id'] ??
                          resident['id'];

                  return Dismissible(
                    key: ValueKey(
                      residentId ?? 'resident_$index',
                    ),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) {
                      return _confirmDeleteResident(resident);
                    },
                    onDismissed: (_) {
                      _onResidentDismissed(resident);
                    },
                    background: Container(
                      margin: const EdgeInsets.only(
                        bottom: 14,
                      ),
                      padding: const EdgeInsets.only(
                        right: 22,
                      ),
                      alignment: Alignment.centerRight,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Delete',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: _buildResidentCard(resident),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

  }
}