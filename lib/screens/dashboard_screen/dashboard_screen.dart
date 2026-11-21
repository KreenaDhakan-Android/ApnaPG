import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/widgets/app_bottom_navigation.dart';
import 'package:apna_pg/services/resident_data_service.dart';
import 'package:apna_pg/services/pg_data_service.dart';
import 'package:apna_pg/screens/visitor_details/visitor_details.dart';
import 'package:apna_pg/screens/reset_password_screen/reset_password_screen.dart';


import 'package:apna_pg/screens/room_screen/room_screen.dart';
import 'package:apna_pg/screens/residents_screen/residents_screen.dart';
import 'package:apna_pg/screens/payment_screen/payment_screen.dart';
import 'package:apna_pg/screens/warden_screen/warden_screen.dart';
import 'package:apna_pg/screens/pg_setup_screen/pg_setup_screen.dart';
import 'package:apna_pg/screens/complaints_screen/complaints_screen.dart';
import 'package:apna_pg/screens/notices_screen/notices_screen.dart';
import 'package:apna_pg/screens/expense_screen/expense_screen.dart';
import 'package:apna_pg/screens/pg_configuration_screen/pg_configuration_screen.dart';
import 'package:apna_pg/screens/notifications_screen/notifications_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic>? pgData;

  const DashboardScreen({super.key, this.pgData});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ImagePicker _imagePicker = ImagePicker();

  int _currentIndex = 0;

  // ------------------------------------------------------------
  // NOTIFICATION STATUS
  // ------------------------------------------------------------

  bool _hasUnreadNotifications = false;

  List<Map<String, dynamic>> get _pgList => PgDataService.pgs;

  int get _selectedPgIndex => PgDataService.selectedIndex;
  set _selectedPgIndex(int value) => PgDataService.selectedIndex = value;

  int get _selectedPgId {
    return _selectedPgIndex >= 0 && _selectedPgIndex < _pgList.length
        ? int.tryParse(
      _pgList[_selectedPgIndex]['pgId']?.toString() ?? '',
    ) ??
        0
        : 0;
  }

  String _selectedPg = '';
  String _selectedAddress = '';
  String _selectedContact = '';
  String _selectedRooms = '0';
  String _selectedStudents = '0';
  String _selectedWardens = '0';
  String _selectedBeds = '0';
  String _selectedCoverImage = '';

  @override
  void initState() {
    super.initState();
    _loadPGs();
  }

  // ------------------------------------------------------------
  // CHECK UNREAD NOTIFICATIONS
  // ------------------------------------------------------------

  Future<void> _checkUnreadNotifications() async {
    final pgId = _selectedPgId;

    if (pgId <= 0) {
      if (mounted) {
        setState(() {
          _hasUnreadNotifications = false;
        });
      }
      return;
    }

    try {
      final response = await ApiService.getAllNotifications(
        pgId: pgId,
      );

      final data = response['data'];

      if (data is! Map<String, dynamic>) return;

      final notifications = data['notifications'];

      if (notifications is! List) return;

      final hasUnread = notifications.any((notification) {
        if (notification is! Map) return false;

        return notification['is_read'].toString() == '0';
      });

      if (!mounted) return;

      // Ignore an old response if the user has switched PG.
      if (_selectedPgId != pgId) return;

      setState(() {
        _hasUnreadNotifications = hasUnread;
      });
    } catch (e) {
      debugPrint('Unable to check unread notifications: $e');
    }
  }

  // ------------------------------------------------------------
  // LOAD WARDEN COUNT
  // ------------------------------------------------------------

  Future<void> _loadWardenCount() async {
    final pgId = _selectedPgId;

    if (pgId <= 0) return;

    try {
      final response = await ApiService.getAllWardens(
        pgId: pgId,
      );

      debugPrint('WARDEN API RESPONSE: $response');

      if (response['success'] != true) {
        debugPrint('Warden API error: ${response['message']}');
        return;
      }

      final data = response['data'];

      int totalWardens = 0;

      if (data is List) {
        totalWardens = data.length;
      } else if (data is Map) {
        final summary = data['summary'];

        if (summary is Map && summary['total_wardens'] != null) {
          totalWardens =
              int.tryParse(summary['total_wardens'].toString()) ?? 0;
        } else if (data['total_wardens'] != null) {
          totalWardens =
              int.tryParse(data['total_wardens'].toString()) ?? 0;
        } else if (data['wardens'] is List) {
          totalWardens = (data['wardens'] as List).length;
        }
      }

      if (!mounted || _selectedPgId != pgId) return;

      setState(() {
        _selectedWardens = totalWardens.toString();

        final index = _pgList.indexWhere(
              (pg) => pg['pgId']?.toString() == pgId.toString(),
        );

        if (index != -1) {
          _pgList[index]['wardens'] = _selectedWardens;
        }
      });
    } catch (e) {
      debugPrint('Unable to load warden count: $e');
    }
  }

  Future<void> _loadResidentCount() async {
    final pgId = _selectedPgId;

    if (pgId <= 0) return;

    try {
      final response = await ApiService.getAllResidents(
        pgId: pgId,
      );

      debugPrint('RESIDENT API RESPONSE: $response');

      if (response['success'] != true) {
        debugPrint('Resident API error: ${response['message']}');
        return;
      }

      final data = response['data'];

      int totalResidents = 0;

      if (data is List) {
        totalResidents = data.length;
      } else if (data is Map) {
        if (data['total_residents'] != null) {
          totalResidents =
              int.tryParse(data['total_residents'].toString()) ?? 0;
        } else if (data['residents'] is List) {
          totalResidents = (data['residents'] as List).length;
        }
      }

      if (!mounted || _selectedPgId != pgId) return;

      setState(() {
        _selectedStudents = totalResidents.toString();

        final index = _pgList.indexWhere(
              (pg) => pg['pgId']?.toString() == pgId.toString(),
        );

        if (index != -1) {
          _pgList[index]['residents'] = _selectedStudents;
        }
      });
    } catch (e) {
      debugPrint('Unable to load resident count: $e');
    }
  }

  Map<String, dynamic> _convertPGData(Map<String, dynamic> pg) {
    Map<String, dynamic> facilities = {};

    final rawFacilities = pg['facilities'];

    if (rawFacilities is Map) {
      facilities = Map<String, dynamic>.from(rawFacilities);
    } else if (rawFacilities is String && rawFacilities.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawFacilities);

        if (decoded is Map) {
          facilities = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    List<dynamic> customFacilities = [];

    final rawCustomFacilities = pg['custom_facilities'];

    if (rawCustomFacilities is List) {
      customFacilities = rawCustomFacilities;
    } else if (rawCustomFacilities is String &&
        rawCustomFacilities.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawCustomFacilities);

        if (decoded is List) {
          customFacilities = decoded;
        }
      } catch (_) {}
    }

    bool toBool(dynamic value) {
      return value == true ||
          value.toString() == '1' ||
          value.toString().toLowerCase() == 'true';
    }

    final pgId = int.tryParse(pg['pg_id']?.toString() ?? '') ?? 0;

    return {
      'id': pgId,
      'pgId': pgId,
      'pg_id': pgId,

      'pgName': pg['pg_name']?.toString() ?? '',
      'address': pg['address']?.toString() ?? '',
      'state': pg['state']?.toString() ?? '',
      'city': pg['city']?.toString() ?? '',
      'pinCode': pg['pincode']?.toString() ?? '',
      'contactNumber': pg['contact_number']?.toString() ?? '',
      'coverPhoto': pg['cover_photo']?.toString() ?? '',
      'totalRooms': pg['total_rooms']?.toString() ?? '0',
      'totalBeds': pg['total_beds']?.toString() ?? '0',
      'pgType': pg['pg_type']?.toString() ?? 'Boys PG',
      'foodType': pg['food_type']?.toString() ?? 'No Food',

      'singleRoom': toBool(pg['single_room']),
      'doubleRoom': toBool(pg['double_room']),
      'tripleRoom': toBool(pg['triple_room']),
      'fourPlusRoom': toBool(pg['four_plus_room']),

      'wifi': toBool(facilities['wifi']),
      'food': toBool(facilities['food']),
      'laundry': toBool(facilities['laundry']),
      'parking': toBool(facilities['parking']),
      'ac': toBool(facilities['ac']),
      'cctv': toBool(facilities['cctv']),
      'housekeeping': toBool(facilities['housekeeping']),
      'powerBackup': toBool(facilities['powerBackup']),
      'hotWater': toBool(facilities['hotWater']),
      'lift': toBool(facilities['lift']),
      'refrigerator': toBool(facilities['refrigerator']),
      'washingMachine': toBool(facilities['washingMachine']),
      'water24x7': toBool(facilities['water24x7']),
      'security': toBool(facilities['security']),

      'facilities': facilities,
      'customFacilities': customFacilities,
      'residents': '0',
      'wardens': '0',
    };
  }

  Future<void> _loadPGs() async {
    try {
      final previousSelectedId =
      (_selectedPgIndex >= 0 && _selectedPgIndex < _pgList.length)
          ? _pgList[_selectedPgIndex]['pgId']?.toString()
          : null;

      final response = await ApiService.getAllPGs();

      debugPrint('GET ALL PG RESPONSE: $response');

      print('========== PG API DEBUG ==========');
      print('FULL RESPONSE: $response');
      print('SUCCESS: ${response['success']}');
      print('MESSAGE: ${response['message']}');
      print('DATA: ${response['data']}');
      print('==================================');

      final data = response['data'];

      if (data is! Map || data['pgs'] is! List) {
        throw Exception('Invalid PG data received from server');
      }

      final List<dynamic> pgResponse = data['pgs'];

      final List<Map<String, dynamic>> loadedPGs = pgResponse
          .map((pg) => _convertPGData(Map<String, dynamic>.from(pg)))
          .toList();

      if (!mounted) return;

      setState(() {
        _pgList
          ..clear()
          ..addAll(loadedPGs);

        if (_pgList.isNotEmpty) {
          final requestedPgId =
          (widget.pgData?['pgId'] ?? widget.pgData?['pg_id'])
              ?.toString();

          final pgIdToKeep = requestedPgId ?? previousSelectedId;

          final selectedIndex = pgIdToKeep == null
              ? -1
              : _pgList.indexWhere(
                (pg) => pg['pgId']?.toString() == pgIdToKeep,
          );

          if (selectedIndex != -1) {
            _selectedPgIndex = selectedIndex;
          } else if (_selectedPgIndex < 0 ||
              _selectedPgIndex >= _pgList.length) {
            _selectedPgIndex = 0;
          }

          _updateSelectedPgDetails(_pgList[_selectedPgIndex]);
        } else {
          _selectedPgIndex = -1;
          _selectedPg = '';
          _selectedAddress = '';
          _selectedContact = '';
          _selectedRooms = '0';
          _selectedBeds = '0';
          _selectedStudents = '0';
          _selectedWardens = '0';
          _selectedCoverImage = '';

          _hasUnreadNotifications = false;
        }
      });

      // Fetch unread notification status for the selected PG.
      if (_selectedPgId > 0) {
        _checkUnreadNotifications();
        _loadWardenCount();
        _loadResidentCount();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load PGs: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _updateSelectedPgDetails(Map<String, dynamic> pgData) {
    _selectedPg = pgData['pgName']?.toString() ?? '';

    _selectedAddress = [
      pgData['address']?.toString() ?? '',
      pgData['city']?.toString() ?? '',
      pgData['state']?.toString() ?? '',
      pgData['pinCode']?.toString() ?? '',
    ].where((value) => value.isNotEmpty).join(', ');

    _selectedContact = pgData['contactNumber']?.toString() ?? '';
    _selectedRooms = pgData['totalRooms']?.toString() ?? '0';
    _selectedBeds = pgData['totalBeds']?.toString() ?? '0';
    _selectedStudents = pgData['residents']?.toString() ?? '0';
    _selectedWardens = pgData['wardens']?.toString() ?? '0';

    final images = pgData['pgImages'];
    final coverPhoto = pgData['coverPhoto']?.toString() ?? '';

    _selectedCoverImage = coverPhoto.isNotEmpty
        ? coverPhoto
        : (images is List && images.isNotEmpty)
        ? images.first.toString()
        : '';
  }

  Future<void> _setCoverImage() async {
    if (_selectedPgIndex < 0 || _selectedPgIndex >= _pgList.length) {
      _showNoPgMessage();
      return;
    }

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      setState(() {
        final pg = _pgList[_selectedPgIndex];

        pg['coverPhoto'] = image.path;
        _selectedCoverImage = image.path;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('PG cover image updated successfully.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to select the cover image.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  // ------------------------------------------------------------
  // SELECT PG
  // ------------------------------------------------------------

  void _selectPg(int index) {
    setState(() {
      _selectedPgIndex = index;
      _hasUnreadNotifications = false;
      _updateSelectedPgDetails(_pgList[index]);
    });

    _checkUnreadNotifications();
    _loadWardenCount();
    _loadResidentCount();
  }

  void _showPgSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Select PG',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Choose the property you want to manage.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_pgList.isEmpty)
                    _buildEmptyPgState()
                  else
                    ...List.generate(_pgList.length, (index) {
                      final pg = _pgList[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildPgOption(
                          index: index,
                          name: pg['pgName']?.toString() ?? '',
                          location: [
                            pg['city']?.toString() ?? '',
                            pg['state']?.toString() ?? '',
                          ].where((value) => value.isNotEmpty).join(', '),
                        ),
                      );
                    }),
                  const SizedBox(height: 8),
                  _buildAddPgButton(
                    onTap: () async {
                      Navigator.pop(sheetContext);

                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PGSetupScreen(),
                        ),
                      );

                      if (result != null && mounted) {
                        final pgData = Map<String, dynamic>.from(result);

                        setState(() {
                          final pgId = pgData['pgId']?.toString();

                          final existingIndex = pgId == null
                              ? -1
                              : _pgList.indexWhere(
                                (pg) => pg['pgId'].toString() == pgId,
                          );

                          if (existingIndex != -1) {
                            _pgList[existingIndex] = {
                              ..._pgList[existingIndex],
                              ...pgData,
                            };
                            _selectedPgIndex = existingIndex;
                          } else {
                            _pgList.add(pgData);
                            _selectedPgIndex = _pgList.length - 1;
                          }

                          _hasUnreadNotifications = false;

                          _updateSelectedPgDetails(
                            _pgList[_selectedPgIndex],
                          );
                        });

                        _checkUnreadNotifications();
                        _loadWardenCount();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyPgState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.apartment_rounded,
            size: 48,
            color: AppColors.primaryBlue,
          ),
          SizedBox(height: 12),
          Text(
            'No PG added yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Add your first PG to get started.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPgOption({
    required int index,
    required String name,
    required String location,
  }) {
    final isSelected = _selectedPgIndex == index;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        _selectPg(index);
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withOpacity(0.07)
              : AppColors.background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            _iconBox(
              icon: Icons.apartment_rounded,
              color: AppColors.primaryBlue,
              background: AppColors.primaryBlue.withOpacity(0.10),
              size: 48,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    location.isEmpty ? 'Location not added' : location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primaryBlue,
                size: 25,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddPgButton({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.primaryBlue.withOpacity(0.07),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: AppColors.primaryBlue.withOpacity(0.20),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primaryBlue,
              size: 27,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Add New PG',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconBox({
    required IconData icon,
    required Color color,
    required Color background,
    double size = 46,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        icon,
        color: color,
        size: size * 0.52,
      ),
    );
  }

  Widget _sectionHeading({
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.07),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: iconColor.withOpacity(0.14),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withOpacity(0.30),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 21),
                ),
                Icon(
                  Icons.trending_up_rounded,
                  size: 18,
                  color: iconColor.withOpacity(0.55),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 30,
                height: 1,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _managementCard({
    required String title,
    required String description,
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openModule(title),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          child: Row(
            children: [
              _iconBox(
                icon: icon,
                color: iconColor,
                background: iconBackground,
                size: 48,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openModule(String title) {
    if (title == 'Rooms') {
      setState(() => _currentIndex = 1);
      return;
    }

    if (title == 'Residents') {
      setState(() => _currentIndex = 2);
      return;
    }

    if (title == 'Payments') {
      setState(() => _currentIndex = 3);
      return;
    }

    if (title == 'Wardens') {
      setState(() => _currentIndex = 4);
      return;
    }

    if (title == 'Complaints') {
      if (_selectedPgId <= 0) {
        _showNoPgMessage();
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ComplaintsScreen(
            pgId: _selectedPgId,
          ),
        ),
      );
      return;
    }

    if (title == 'Visitors') {
      if (_selectedPgId <= 0) {
        _showNoPgMessage();
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VisitorDetailsScreen(
            pgId: _selectedPgId,
          ),
        ),
      );
      return;
    }

    if (title == 'Notices') {
      if (_selectedPgId <= 0) {
        _showNoPgMessage();
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NoticesScreen(
            pgId: _selectedPgId,
          ),
        ),
      );
      return;
    }

    if (title == 'Expenses') {
      if (_selectedPgId <= 0) {
        _showNoPgMessage();
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExpenseScreen(
            pgId: _selectedPgId,
          ),
        ),
      );
      return;
    }

    if (title == 'PG Setup') {
      _editPgSetup();
      return;
    }

    if (title == 'Configuration') {
      _editPgConfiguration();
      return;
    }

    if (title == 'Reset Password') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ResetPasswordScreen(),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title screen selected'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> _editPgSetup() async {
    if (_selectedPgIndex < 0 || _selectedPgIndex >= _pgList.length) {
      _showNoPgMessage();
      return;
    }

    final index = _selectedPgIndex;
    final selectedPgData = Map<String, dynamic>.from(_pgList[index]);

    final pgId = int.tryParse(
      (selectedPgData['pgId'] ??
          selectedPgData['pg_id'] ??
          selectedPgData['id'])
          .toString(),
    );

    if (pgId == null || pgId <= 0) {
      _showNoPgMessage();
      return;
    }

    final existingImages = (selectedPgData['pgImages'] as List?)
        ?.map((image) => image.toString())
        .toList() ??
        [];

    final coverPhoto = selectedPgData['coverPhoto']?.toString() ?? '';

    if (existingImages.isEmpty && coverPhoto.isNotEmpty) {
      existingImages.add(coverPhoto);
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PGSetupScreen(
          pgId: pgId,
          pgName: selectedPgData['pgName']?.toString() ?? '',
          address: selectedPgData['address']?.toString() ?? '',
          state: selectedPgData['state']?.toString() ?? '',
          city: selectedPgData['city']?.toString() ?? '',
          pinCode: selectedPgData['pinCode']?.toString() ?? '',
          contactNumber:
          selectedPgData['contactNumber']?.toString() ?? '',
          pgImages: existingImages,
          isEditMode: true,
        ),
      ),
    );

    if (result != null && mounted) {
      final updatedPgData = Map<String, dynamic>.from(result);

      setState(() {
        _pgList[index] = {
          ..._pgList[index],
          ...updatedPgData,
        };

        if (_selectedPgIndex == index) {
          _updateSelectedPgDetails(_pgList[index]);
        }
      });
    }
  }

  Future<void> _editPgConfiguration() async {
    if (_selectedPgIndex < 0 || _selectedPgIndex >= _pgList.length) {
      _showNoPgMessage();
      return;
    }

    final index = _selectedPgIndex;
    final pg = Map<String, dynamic>.from(_pgList[index]);

    final pgId = int.tryParse(
      (pg['pgId'] ?? pg['pg_id'] ?? pg['id']).toString(),
    );

    if (pgId == null || pgId <= 0) {
      _showNoPgMessage();
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PGConfigurationScreen(
          pgId: pgId,
          pgName: pg['pgName']?.toString() ?? '',
          address: pg['address']?.toString() ?? '',
          state: pg['state']?.toString() ?? '',
          city: pg['city']?.toString() ?? '',
          pinCode: pg['pinCode']?.toString() ?? '',
          contactNumber: pg['contactNumber']?.toString() ?? '',
          isEditMode: true,
          totalRooms: pg['totalRooms']?.toString() ?? '',
          totalBeds: pg['totalBeds']?.toString() ?? '',
          pgType: pg['pgType']?.toString() ?? 'Boys PG',
          foodType: pg['foodType']?.toString() ?? 'No Food',
          singleRoom: pg['singleRoom'] == true,
          doubleRoom: pg['doubleRoom'] == true,
          tripleRoom: pg['tripleRoom'] == true,
          fourPlusRoom: pg['fourPlusRoom'] == true,
          wifi: pg['wifi'] == true,
          food: pg['food'] == true,
          laundry: pg['laundry'] == true,
          parking: pg['parking'] == true,
          ac: pg['ac'] == true,
          cctv: pg['cctv'] == true,
          housekeeping: pg['housekeeping'] == true,
          powerBackup: pg['powerBackup'] == true,
          hotWater: pg['hotWater'] == true,
          lift: pg['lift'] == true,
          refrigerator: pg['refrigerator'] == true,
          washingMachine: pg['washingMachine'] == true,
          water24x7: pg['water24x7'] == true,
          security: pg['security'] == true,
          customFacilities: (pg['customFacilities'] as List?)
              ?.map((item) => item.toString())
              .toList() ??
              [],
          students: _selectedStudents,
          wardens: pg['wardens']?.toString() ?? '0',
        ),
      ),
    );

    if (result != null && mounted) {
      final updatedPgData = Map<String, dynamic>.from(result);

      setState(() {
        _pgList[index] = {
          ..._pgList[index],
          ...updatedPgData,
        };

        if (_selectedPgIndex == index) {
          _updateSelectedPgDetails(_pgList[index]);
        }
      });
    }
  }

  void _showNoPgMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Please add or select a PG first.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // OPEN NOTIFICATIONS
  // ------------------------------------------------------------

  Future<void> _openNotifications() async {
    if (_selectedPgId <= 0) {
      _showNoPgMessage();
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsScreen(
          pgId: _selectedPgId,
        ),
      ),
    );

    // Refresh unread status after returning from NotificationsScreen.
    if (!mounted) return;

    _checkUnreadNotifications();
  }

  Widget _drawerCoverImage(String path) {
    final placeholder = Container(
      color: Colors.white.withOpacity(0.12),
      child: Icon(
        Icons.apartment_rounded,
        color: Colors.white.withOpacity(0.6),
        size: 34,
      ),
    );

    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }

  Widget _drawerStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      width: 320,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryBlue,
                    AppColors.darkBlue,
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withOpacity(0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Stack(
                  children: [
                    Positioned(
                      right: -50,
                      top: -55,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -45,
                      bottom: -65,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.04),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 43,
                                height: 43,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.12),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.apartment_rounded,
                                  color: AppColors.primaryBlue,
                                  size: 25,
                                ),
                              ),
                              const SizedBox(width: 11),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ApnaPG',
                                      style: TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Property Management',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Material(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => Navigator.pop(context),
                                  child: const SizedBox(
                                    width: 34,
                                    height: 34,
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 17),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(17),
                            child: SizedBox(
                              width: double.infinity,
                              height: 132,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  _selectedCoverImage.isNotEmpty
                                      ? _drawerCoverImage(_selectedCoverImage)
                                      : Container(
                                    color:
                                    Colors.white.withOpacity(0.12),
                                    child: const Center(
                                      child: Icon(
                                        Icons.apartment_rounded,
                                        color: Colors.white,
                                        size: 58,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    height: 62,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.48),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 11,
                                    bottom: 11,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.94),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.home_work_rounded,
                                            size: 13,
                                            color: AppColors.primaryBlue,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            'MY PROPERTY',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.7,
                                              color: AppColors.primaryBlue,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 10,
                                    top: 10,
                                    child: Material(
                                      color: Colors.white.withOpacity(0.95),
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: _setCoverImage,
                                        child: const SizedBox(
                                          width: 38,
                                          height: 38,
                                          child: Icon(
                                            Icons.camera_alt_rounded,
                                            color: AppColors.primaryBlue,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedPg.isEmpty
                                          ? 'No PG Selected'
                                          : _selectedPg,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 13,
                                          color: Colors.white.withOpacity(0.75),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            _selectedAddress.isEmpty
                                                ? 'Add a property to get started'
                                                : _selectedAddress,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color:
                                              Colors.white.withOpacity(0.8),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      bottom: 12,
                      top: 6,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 3,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'PROPERTY MANAGEMENT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _modernDrawerTile(
                    icon: Icons.home_work_outlined,
                    title: 'PG Setup',
                    subtitle: 'Edit property information',
                    iconColor: AppColors.primaryBlue,
                    onTap: () {
                      Navigator.pop(context);
                      _openModule('PG Setup');
                    },
                  ),
                  _modernDrawerTile(
                    icon: Icons.tune_rounded,
                    title: 'Configuration',
                    subtitle: 'Rooms, beds and facilities',
                    iconColor: AppColors.primaryBlue,
                    onTap: () {
                      Navigator.pop(context);
                      _openModule('Configuration');
                    },
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      bottom: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 3,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'DAILY OPERATIONS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _modernDrawerTile(
                    icon: Icons.report_problem_outlined,
                    title: 'Complaints',
                    subtitle: 'View and manage complaints',
                    iconColor: Colors.red,
                    onTap: () {
                      Navigator.pop(context);
                      _openModule('Complaints');
                    },
                  ),

                  _modernDrawerTile(
                    icon: Icons.groups_outlined,
                    title: 'Visitors',
                    subtitle: 'View visitor details and history',
                    iconColor: AppColors.primaryBlue,
                    onTap: () {
                      Navigator.pop(context);
                      _openModule('Visitors');
                    },
                  ),

                  _modernDrawerTile(
                    icon: Icons.campaign_outlined,
                    title: 'Notices',
                    subtitle: 'Manage student notices',
                    iconColor: Colors.orange,
                    onTap: () {
                      Navigator.pop(context);
                      _openModule('Notices');
                    },
                  ),
                  _modernDrawerTile(
                    icon: Icons.bar_chart_rounded,
                    title: 'Expenses',
                    subtitle: 'Track property expenses',
                    iconColor: Colors.purple,
                    onTap: () {
                      Navigator.pop(context);
                      _openModule('Expenses');
                    },
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      bottom: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 3,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'OTHER',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _modernDrawerTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    subtitle: 'View recent notifications',
                    iconColor: AppColors.primaryBlue,
                    onTap: () {
                      Navigator.pop(context);
                      _openNotifications();
                    },
                  ),
                  _modernDrawerTile(
                    icon: Icons.swap_horiz_rounded,
                    title: 'Switch PG',
                    subtitle: 'Select another property',
                    iconColor: AppColors.primaryBlue,
                    onTap: () {
                      Navigator.pop(context);
                      _showPgSelector();
                    },
                  ),

                  const SizedBox(height: 18),

                  Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      bottom: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 3,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'ACCOUNT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _modernDrawerTile(
                    icon: Icons.lock_reset_rounded,
                    title: 'Reset Password',
                    subtitle: 'Change your owner account password',
                    iconColor: AppColors.primaryBlue,
                    onTap: () {
                      Navigator.pop(context);
                      _openModule('Reset Password');
                    },
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withOpacity(0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryBlue,
                          AppColors.darkBlue,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ApnaPG',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Manage • Connect • Grow',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 3.5,
                          backgroundColor: Colors.green,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Active',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.green,
                          ),
                        ),
                      ],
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

  Widget _modernDrawerTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: iconColor.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: iconColor.withOpacity(0.14),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          iconColor,
                          iconColor.withOpacity(0.72),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: iconColor.withOpacity(0.30),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: iconColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBarButton({
    required Widget child,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 46,
          child: child,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
      child: Column(
        children: [
          Row(
            children: [
              _topBarButton(
                onTap: () => _scaffoldKey.currentState?.openDrawer(),
                child: const Icon(
                  Icons.menu_rounded,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back 👋',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Manage your PG',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              _topBarButton(
                onTap: _openNotifications,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textPrimary,
                      size: 25,
                    ),

                    // Show red indicator only when unread notifications exist.
                    if (_hasUnreadNotifications)
                      Positioned(
                        top: 11,
                        right: 12,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildPgInformationCard(),
        ],
      ),
    );
  }

  Widget _buildPgInformationCard() {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: _showPgSelector,
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryBlue,
                AppColors.darkBlue,
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withOpacity(0.28),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.07),
                    ),
                  ),
                ),
                Positioned(
                  right: 40,
                  bottom: -45,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.05),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.apartment_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SELECTED PROPERTY',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.3,
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _selectedPg.isEmpty
                                      ? 'No PG Selected'
                                      : _selectedPg,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.16),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: Colors.white.withOpacity(0.85),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _selectedAddress.isEmpty
                                  ? 'Add a PG to get started'
                                  : _selectedAddress,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.35,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 15,
                            color: Colors.white.withOpacity(0.85),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _selectedContact.isEmpty
                                  ? 'No contact number'
                                  : _selectedContact,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 26, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeading(
                      title: 'Overview',
                      subtitle: 'Your PG at a glance',
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        _summaryCard(
                          title: 'Total Rooms',
                          value: _selectedRooms,
                          icon: Icons.meeting_room_rounded,
                          iconBackground:
                          AppColors.primaryBlue.withOpacity(0.10),
                          iconColor: AppColors.primaryBlue,
                        ),
                        const SizedBox(width: 12),
                        _summaryCard(
                          title: 'Total Beds',
                          value: _selectedBeds,
                          icon: Icons.bed_rounded,
                          iconBackground: Colors.green.withOpacity(0.10),
                          iconColor: Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _summaryCard(
                          title: 'Residents',
                          value: _selectedStudents,
                          icon: Icons.people_alt_rounded,
                          iconBackground: Colors.purple.withOpacity(0.10),
                          iconColor: Colors.purple,
                        ),
                        const SizedBox(width: 12),
                        _summaryCard(
                          title: 'Wardens',
                          value: _selectedWardens,
                          icon: Icons.badge_rounded,
                          iconBackground:
                          AppColors.primaryOrange.withOpacity(0.12),
                          iconColor: AppColors.primaryOrange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    _sectionHeading(
                      title: 'Quick Access',
                      subtitle: 'Your frequently used tools',
                      trailing: TextButton(
                        onPressed: () {
                          _scaffoldKey.currentState?.openDrawer();
                        },
                        child: const Text(
                          'More',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryBlue.withOpacity(0.04),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _managementCard(
                            title: 'Rooms',
                            description: 'Manage rooms and beds',
                            icon: Icons.meeting_room_rounded,
                            iconBackground:
                            AppColors.primaryBlue.withOpacity(0.10),
                            iconColor: AppColors.primaryBlue,
                          ),
                          const Divider(
                            height: 1,
                            indent: 74,
                            endIndent: 12,
                          ),
                          _managementCard(
                            title: 'Residents',
                            description: 'Manage PG residents',
                            icon: Icons.people_alt_rounded,
                            iconBackground: Colors.blue.withOpacity(0.10),
                            iconColor: Colors.blue,
                          ),
                          const Divider(
                            height: 1,
                            indent: 74,
                            endIndent: 12,
                          ),
                          _managementCard(
                            title: 'Wardens',
                            description: 'Manage PG wardens',
                            icon: Icons.badge_rounded,
                            iconBackground: Colors.purple.withOpacity(0.10),
                            iconColor: Colors.purple,
                          ),
                          const Divider(
                            height: 1,
                            indent: 74,
                            endIndent: 12,
                          ),
                          _managementCard(
                            title: 'Payments',
                            description: 'Track fees and payments',
                            icon: Icons.currency_rupee_rounded,
                            iconBackground: Colors.green.withOpacity(0.10),
                            iconColor: Colors.green,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () {
                          _scaffoldKey.currentState?.openDrawer();
                        },
                        child: Ink(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.darkBlue,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: [
                              _iconBox(
                                icon: Icons.grid_view_rounded,
                                color: AppColors.darkBlue,
                                background: Colors.white,
                                size: 46,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'More management tools',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Complaints, notices, expenses and settings',
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.4,
                                        color: Colors.white.withOpacity(0.75),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.darkBlue,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int selectedPgId = _selectedPgId;

    Widget body;

    if (_currentIndex == 0) {
      body = _buildDashboard();
    } else if (_currentIndex == 1) {
      body = RoomScreen(
        pgId: selectedPgId,
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      );
    } else if (_currentIndex == 2) {
      body = ResidentsScreen(
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      );
    } else if (_currentIndex == 3) {
      body = PaymentScreen(
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      );
    } else {
      body = WardenScreen(
        pgId: selectedPgId,
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      );
    }

    final isDashboard = _currentIndex == 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor:
        isDashboard ? AppColors.background : AppColors.primaryBlue,
        statusBarIconBrightness:
        isDashboard ? Brightness.dark : Brightness.light,
        statusBarBrightness:
        isDashboard ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _buildDrawer(),
        body: body,
        bottomNavigationBar: AppBottomNavigation(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });

            // Refresh the warden count when returning to the dashboard.
            if (index == 0) {
              _loadWardenCount();
              _loadResidentCount();
            }
          },
        ),
      ),
    );
  }
}