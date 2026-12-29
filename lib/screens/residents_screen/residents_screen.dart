import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/constants/api_config.dart';
import 'package:apna_pg/screens/add_resident_screen/basic_info_screen.dart';
import 'package:apna_pg/screens/resident_details_screen/resident_details_screen.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/services/resident_data_service.dart';
import 'package:apna_pg/services/room_data_service.dart';

class ResidentsScreen extends StatefulWidget {
  final VoidCallback onMenuPressed;

  const ResidentsScreen({super.key, required this.onMenuPressed});

  @override
  State<ResidentsScreen> createState() => _ResidentsScreenState();
}

class _ResidentsScreenState extends State<ResidentsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String searchQuery = '';
  bool _isSavingResident = false;
  bool _isLoadingPgs = false;
  bool _isLoadingResidents = false;

  List<Map<String, dynamic>> get students => ResidentDataService.residents;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      setState(() {
        searchQuery = _searchController.text.trim().toLowerCase();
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

    final String relativePath = path.replaceFirst(RegExp(r'^/+'), '');

    return Uri.parse(ApiConfig.baseUrl).resolve(relativePath).toString();
  }

  // ------------------------------------------------------------
  // CALL RESIDENT
  // ------------------------------------------------------------

  Future<void> _callResident(String phone) async {
    if (phone.trim().isEmpty || phone == 'Not provided') {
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
  // FETCH RESIDENTS FROM DATABASE
  // ------------------------------------------------------------

  Future<void> _loadResidents({bool showError = true}) async {
    if (_isLoadingResidents) return;

    // Preserve credentials already available in memory before refreshing.
    final Map<String, Map<String, dynamic>> existingCredentials = {};

    for (final resident in ResidentDataService.residents) {
      final String id =
          '${resident['residentId'] ?? resident['resident_id'] ?? resident['id'] ?? ''}';

      if (id.isNotEmpty) {
        existingCredentials[id] = {
          'username': resident['username'],
          'temporary_password': resident['temporary_password'],
        };
      }
    }

    setState(() {
      _isLoadingResidents = true;
    });

    try {
      final pgResponse = await ApiService.getAllPGs();

      final data = pgResponse['data'];
      final rawPgs = data is Map ? data['pgs'] : null;

      if (rawPgs is! List) {
        throw Exception('Invalid PG response received');
      }

      final List<Map<String, dynamic>> pgs = List<Map<String, dynamic>>.from(
        rawPgs,
      );

      final List<Map<String, dynamic>> fetchedResidents = [];

      for (final pg in pgs) {
        final int? pgId = int.tryParse('${pg['id'] ?? pg['pg_id'] ?? ''}');

        if (pgId == null || pgId <= 0) continue;

        final String pgName = (pg['pg_name'] ?? pg['name'] ?? '').toString();

        final residentResponse = await ApiService.getAllResidents(pgId: pgId);

        final residentData = residentResponse['data'];
        final rawResidents = residentData is Map
            ? residentData['residents']
            : null;

        if (rawResidents is! List) continue;

        for (final item in rawResidents) {
          if (item is! Map) continue;

          final resident = Map<String, dynamic>.from(item);

          final String residentPhotoUrl = _buildResidentPhotoUrl(
            resident['photo_path'],
          );

          final String residentId =
              '${resident['resident_id'] ?? resident['id'] ?? ''}';

          final savedCredentials = existingCredentials[residentId] ?? {};

          fetchedResidents.add({
            ...resident,
            'residentId': resident['resident_id'] ?? resident['id'],
            'name': resident['full_name'] ?? '',
            'phone': resident['phone'] ?? '',
            'pg': pgName,
            'pgId': pgId,
            'roomId': resident['room_id'],
            'room': resident['room_number']?.toString() ?? '',
            'bedId': resident['bed_id'],
            'bed': resident['bed_number']?.toString() ?? '',
            'photoPath': residentPhotoUrl,

            // Preserve generated credentials during database refresh.
            'username':
            resident['username'] ?? savedCredentials['username'],
            'temporary_password':
            resident['temporary_password'] ??
                savedCredentials['temporary_password'],
          });

          debugPrint('Resident photo URL: $residentPhotoUrl');
        }
      }

      if (!mounted) return;

      setState(() {
        ResidentDataService.residents
          ..clear()
          ..addAll(fetchedResidents);
      });

      debugPrint('========== RESIDENT FETCH DEBUG ==========');
      debugPrint('Total PGs: ${pgs.length}');
      debugPrint('Total residents fetched: ${fetchedResidents.length}');
      debugPrint('Residents: $fetchedResidents');
      debugPrint('==========================================');
    } catch (e) {
      debugPrint('FETCH RESIDENT ERROR: $e');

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

  List<Map<String, dynamic>> get filteredStudents {
    return students.where((student) {
      final name = (student['name'] ?? '').toString().toLowerCase();
      final phone = (student['phone'] ?? '').toString().toLowerCase();
      final room = (student['room'] ?? '').toString().toLowerCase();

      return name.contains(searchQuery) ||
          phone.contains(searchQuery) ||
          room.contains(searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: widget.onMenuPressed,
          icon: const Icon(
            Icons.menu_rounded,
            color: AppColors.textWhite,
            size: 25,
          ),
          tooltip: 'Open menu',
        ),
        title: const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text(
            'Residents',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoadingResidents ? null : () => _loadResidents(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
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
              const SizedBox(height: 12),
              if (_isLoadingResidents && students.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryBlue,
                    ),
                  ),
                )
              else if (filteredStudents.isEmpty)
                _buildEmptyState()
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  child: Column(
                    children: filteredStudents.map((student) {
                      return _buildDismissibleCard(student);
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: (_isSavingResident || _isLoadingPgs)
            ? null
            : _openAddStudent,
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
    );
  }

  // ------------------------------------------------------------
  // HEADER
  // ------------------------------------------------------------

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryItem(
              icon: Icons.people_alt_rounded,
              value: students.length.toString(),
              label: 'Total Residents',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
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
            child: Icon(
              icon,
              color: AppColors.textWhite,
              size: 20,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textWhite.withOpacity(0.85),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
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
            hintText: 'Search resident by name, phone or room...',
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.primaryBlue,
              size: 22,
            ),
            suffixIcon: searchQuery.isNotEmpty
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
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SWIPE TO DELETE
  // ------------------------------------------------------------

  Widget _buildDismissibleCard(Map<String, dynamic> student) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Dismissible(
        key: ObjectKey(student),
        direction: DismissDirection.horizontal,
        confirmDismiss: (_) => _confirmDelete(student),
        onDismissed: (_) => _deleteStudent(student),
        background: _buildSwipeBackground(Alignment.centerLeft),
        secondaryBackground: _buildSwipeBackground(Alignment.centerRight),
        child: _buildStudentCard(student: student),
      ),
    );
  }

  Widget _buildSwipeBackground(Alignment alignment) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.delete_outline_rounded,
            color: Colors.white,
            size: 28,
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
    );
  }

  Future<bool> _confirmDelete(Map<String, dynamic> student) async {
    final String name = (student['name'] ?? '').toString();

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Resident?',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.darkTextBlue,
            ),
          ),
          content: Text(
            name.isEmpty
                ? 'This resident will be removed from the list.'
                : '$name will be removed from the list.',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return false;
    }

    try {
      final int? pgId = int.tryParse('${student['pgId'] ?? ''}');
      final int? residentId = int.tryParse('${student['residentId'] ?? ''}');

      if (pgId == null || pgId <= 0) {
        throw Exception('Valid PG ID is required');
      }

      if (residentId == null || residentId <= 0) {
        throw Exception('Valid resident ID is required');
      }

      await ApiService.deleteResident(
        pgId: pgId,
        residentId: residentId,
      );

      return true;
    } catch (e) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('Unable to delete resident: $e'),
            backgroundColor: Colors.red,
          ),
        );

      return false;
    }
  }

  void _deleteStudent(Map<String, dynamic> student) {
    final String name = (student['name'] ?? '').toString();

    setState(() {
      ResidentDataService.residents.remove(student);
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(name.isEmpty ? 'Resident deleted' : '$name deleted'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  // ------------------------------------------------------------
  // RESIDENT CARD
  // ------------------------------------------------------------

  Widget _buildStudentCard({required Map<String, dynamic> student}) {
    final String name = (student['name'] ?? '').toString();
    final String phone = (student['phone'] ?? '').toString();
    final String pg = (student['pg'] ?? '').toString();
    final String room = (student['room'] ?? '').toString();
    final String bed = (student['bed'] ?? '').toString();
    final String photoPath = (student['photoPath'] ?? '').toString();

    return GestureDetector(
      onTap: () {
        _openStudentDetails(student);
      },
      child: Container(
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
                _buildStudentAvatar(name, photoPath: photoPath),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Unnamed Resident' : name,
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
                              phone.isEmpty ? 'No phone number' : phone,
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
                  onPressed: phone.isEmpty ? null : () => _callResident(phone),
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
                      value: room.isEmpty ? 'Not assigned' : room,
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
                      value: bed.isEmpty ? 'Not assigned' : bed,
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
  // RESIDENT AVATAR
  // ------------------------------------------------------------

  Widget _buildStudentAvatar(String name, {String? photoPath}) {
    final initials = _getInitials(name);

    final bool isNetworkPhoto =
        photoPath != null &&
            (photoPath.startsWith('http://') ||
                photoPath.startsWith('https://'));

    final bool hasLocalPhoto =
        photoPath != null &&
            photoPath.isNotEmpty &&
            !isNetworkPhoto &&
            File(photoPath).existsSync();

    final Widget initialsText = Text(
      initials,
      style: const TextStyle(
        color: AppColors.primaryBlue,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );

    return Container(
      width: 54,
      height: 54,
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

  Widget _buildEmptyState() {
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
              child: const Icon(
                Icons.person_search_rounded,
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
            const Text(
              'Try searching with a different name, phone number or room.',
              textAlign: TextAlign.center,
              style: TextStyle(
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
  // ADD RESIDENT
  // ------------------------------------------------------------

  Future<void> _openAddStudent() async {
    if (_isSavingResident || _isLoadingPgs) return;

    List<Map<String, dynamic>> pgs = [];

    setState(() {
      _isLoadingPgs = true;
    });

    try {
      final pgResponse = await ApiService.getAllPGs();

      final data = pgResponse['data'];
      final rawPgs = data is Map ? data['pgs'] : null;

      if (rawPgs is! List) {
        throw Exception('Invalid PG response received');
      }

      pgs = List<Map<String, dynamic>>.from(rawPgs);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPgs = false;
        });
      }
    }

    if (!mounted) return;

    if (pgs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a PG before registering a resident'),
        ),
      );
      return;
    }

    final Map<String, dynamic>? result =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => BasicInfoScreen(pgs: pgs),
      ),
    );

    if (!mounted || result == null) return;

    final int? pgId = int.tryParse('${result['pgId']}');
    final int? roomId = int.tryParse('${result['roomId']}');
    final int? bedNumber = int.tryParse('${result['bedNumber'] ?? ''}');

    debugPrint('========== RESIDENT ROOM DEBUG ==========');
    debugPrint('Complete Result: $result');
    debugPrint('PG ID: ${result['pgId']} -> $pgId');
    debugPrint('Room ID: ${result['roomId']} -> $roomId');
    debugPrint('Bed Number: ${result['bedNumber']} -> $bedNumber');
    debugPrint('=========================================');

    final String photoPath = (result['photoPath'] ?? '').toString();
    final String documentPath = (result['documentPath'] ?? '').toString();

    if (pgId == null || roomId == null || bedNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid PG, room or bed selection'),
        ),
      );
      return;
    }

    if (photoPath.isEmpty ||
        documentPath.isEmpty ||
        !File(photoPath).existsSync() ||
        !File(documentPath).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a valid photo and document'),
        ),
      );
      return;
    }

    setState(() {
      _isSavingResident = true;
    });

    try {
      debugPrint('DOCUMENT TYPE: ${result['documentType']}');
      debugPrint('DOCUMENT NAME: ${result['documentName']}');
      debugPrint('DOCUMENT DETAILS: ${result['documentDetails']}');

      final response = await ApiService.addResident(
        pgId: pgId,
        roomId: roomId,
        bedNumber: bedNumber,
        fullName: (result['name'] ?? '').toString(),
        email: (result['email'] ?? '').toString(),
        phone: (result['phone'] ?? '').toString(),
        gender: (result['gender'] ?? '').toString(),
        dob: (result['dob'] ?? '').toString(),
        joiningDate: (result['joining_date'] ?? '').toString(),
        monthlyRent: (result['rent'] ?? '0').toString(),
        securityDeposit: (result['deposit'] ?? '0').toString(),
        depositPaid: (result['depositPaid'] ?? 0).toString(),
        documentType: (result['documentType'] ?? '').toString(),
        documentName: (result['documentName'] ?? '').toString(),
        photoPath: photoPath,
        documentPath: documentPath,
        documentDetails: Map<String, dynamic>.from(
          result['documentDetails'] ?? {},
        ),
      );

      if (!mounted) return;

      // Capture credentials immediately from the API response.
      final String username = (response['username'] ?? '').toString();
      final String temporaryPassword =
      (response['temporary_password'] ?? '').toString();

      final Map<String, dynamic> resident = Map<String, dynamic>.from(result);

      resident['residentId'] = response['resident_id'];
      resident['name'] = result['name'];
      resident['photoPath'] = photoPath;

      // Store credentials in the same resident map.
      resident['username'] = username;
      resident['temporary_password'] = temporaryPassword;

      setState(() {
        ResidentDataService.residents.add(resident);

        RoomDataService.occupyBed(
          roomNumber: '${result['room']}',
          bedName: '${result['bed']}',
        );
      });

      await _loadResidents(showError: false);

      if (!mounted) return;

      // ------------------------------------------------------------
      // ATTRACTIVE RESIDENT CREDENTIALS DIALOG
      // ------------------------------------------------------------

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
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 19,
                                ),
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
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingResident = false;
        });
      }
    }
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
        border: Border.all(
          color: const Color(0xFFDCEBFA),
        ),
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
  // RESIDENT DETAILS
  // ------------------------------------------------------------

  Future<void> _openStudentDetails(Map<String, dynamic> student) async {
    final Map<String, dynamic>? updated =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => ResidentDetailsScreen(student: student),
      ),
    );

    if (!mounted) return;

    setState(() {
      if (updated != null) {
        student.addAll(updated);
      }
    });
  }

  // ------------------------------------------------------------
  // HELPERS
  // ------------------------------------------------------------

  String _getInitials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }

    return name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : '?';
  }
}