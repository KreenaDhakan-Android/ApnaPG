import 'dart:io';

import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/add_resident_screen/basic_info_screen.dart';
import 'package:apna_pg/screens/resident_details_screen/resident_details_screen.dart';
import 'package:apna_pg/services/resident_data_service.dart';
import 'package:apna_pg/services/room_data_service.dart';

class ResidentsScreen extends StatefulWidget {
  const ResidentsScreen({super.key});

  @override
  State<ResidentsScreen> createState() => _ResidentsScreenState();
}


class _ResidentsScreenState extends State<ResidentsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String searchQuery = '';

  // Resident data comes from the shared service.
  List<Map<String, dynamic>> get students => ResidentDataService.residents;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      setState(() {
        searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        title: const Padding(
          padding: EdgeInsets.only(left: 16),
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
            onPressed: () {
              // TODO: Add filter functionality.
            },
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header and search share one gradient block.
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
                child: Column(children: [_buildHeader(), _buildSearchBar()]),
              ),
              const SizedBox(height: 12),
              filteredStudents.isEmpty
                  ? _buildEmptyState()
                  : Padding(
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
        onPressed: _openAddStudent,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
        border: Border.all(color: AppColors.textWhite.withOpacity(0.22)),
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
            child: Icon(icon, color: AppColors.textWhite, size: 20),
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

  // Wraps a resident card so it can be swiped left or right to delete.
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

  // Red background shown behind the card while swiping.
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
          Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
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

  // Asks the user to confirm before the resident is removed.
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

    return confirmed ?? false;
  }

  // Removes the resident from the shared list and offers an undo.
  void _deleteStudent(Map<String, dynamic> student) {
    final int index = ResidentDataService.residents.indexOf(student);

    if (index < 0) return;

    final String name = (student['name'] ?? '').toString();

    setState(() {
      ResidentDataService.residents.remove(student);
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            name.isEmpty ? 'Resident deleted' : '$name deleted',
          ),
          behavior: SnackBarBehavior.floating,
          // A snackbar with an action stays on screen until it is dismissed,
          // so persist must be false for the duration to apply.
          persist: false,
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: 'UNDO',
            textColor: const Color(0xFF93C5FD),
            onPressed: () {
              final list = ResidentDataService.residents;

              // Already restored (for example by a double tap).
              if (list.contains(student)) return;

              // Put the resident back at the same position. This works even
              // if the user has left this screen in the meantime.
              list.insert(index > list.length ? list.length : index, student);

              if (mounted) {
                setState(() {});
              }
            },
          ),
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
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textLight,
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
                  Container(width: 1, height: 28, color: AppColors.divider),
                  Expanded(
                    child: _buildRoomInfo(
                      icon: Icons.bed_outlined,
                      label: 'Bed',
                      value: bed.isEmpty ? 'Not assigned' : bed,
                    ),
                  ),
                  Container(width: 1, height: 28, color: AppColors.divider),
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

    final bool hasPhoto =
        photoPath != null &&
            photoPath.isNotEmpty &&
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
        Icon(icon, size: 16, color: AppColors.primaryBlue),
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
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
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
    final Map<String, dynamic>? result =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const BasicInfoScreen()),
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      // Save the completed resident in the shared list.
      ResidentDataService.residents.add(Map<String, dynamic>.from(result));

      // Mark the assigned bed as occupied in the shared rooms list.
      RoomDataService.occupyBed(
        roomNumber: '${result['room']}',
        bedName: '${result['bed']}',
      );
    });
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
      // Save the edited details in the shared resident record.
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