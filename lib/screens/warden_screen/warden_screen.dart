import 'dart:io';

import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/add_warden_screen/basic_warden_info.dart';
import 'package:apna_pg/screens/warden_details_screen/warden_details_screen.dart';

class WardenScreen extends StatefulWidget {
  const WardenScreen({super.key});

  @override
  State<WardenScreen> createState() => _WardenScreenState();
}

class _WardenScreenState extends State<WardenScreen> {
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _wardens = [];

  // PG options will be loaded from the actual PG data source.
  final List<String> _pgOptions = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // WARDEN COUNTS
  // ------------------------------------------------------------

  int get _totalStudents => _wardens.fold<int>(
    0,
        (sum, warden) => sum + (warden['students'] as int? ?? 0),
  );

  // ------------------------------------------------------------
  // SEARCH
  // --------------------------------------------------
  //
  // ----------

  List<Map<String, dynamic>> get _filteredWardens {
    return _wardens.where((warden) {
      final String name = (warden['name'] ?? '').toString().toLowerCase();
      final String phone = (warden['phone'] ?? '').toString().toLowerCase();
      final String floor = (warden['floor'] ?? '').toString().toLowerCase();

      final String query = _searchQuery.toLowerCase().trim();

      return name.contains(query) ||
          phone.contains(query) ||
          floor.contains(query);
    }).toList();
  }

  // ------------------------------------------------------------
  // ADD WARDEN
  // ------------------------------------------------------------

  Future<void> _openAddWarden() async {
    final Map<String, dynamic>? result =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const BasicWardenInfo()),
    );

    if (result == null || !mounted) return;

    setState(() {
      // Defaults come first so the saved floor and shift are not overwritten.
      _wardens.insert(0, {
        'floor': 'Not assigned',
        'students': 0,
        ...result,
      });

      _searchQuery = '';
      _searchController.clear();
    });

    _showSuccessDialog(result['name'] as String);
  }

  // ------------------------------------------------------------
  // WARDEN DETAILS
  // ------------------------------------------------------------

  Future<void> _openWardenDetails(Map<String, dynamic> warden) async {
    final Map<String, dynamic>? updated =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => WardenDetailsScreen(warden: warden),
      ),
    );

    if (!mounted) return;

    setState(() {
      // Save the edited details in the warden record.
      if (updated != null) {
        warden.addAll(updated);
      }
    });
  }

  void _showSuccessDialog(String name) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF2FA),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    size: 48,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Warden Added Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$name has been added to your warden list.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.textWhite,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Go to Warden List'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'W';

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  // ------------------------------------------------------------
  // HEADER (SUMMARY)
  // ------------------------------------------------------------

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          _summaryCard(
            title: 'Total Wardens',
            value: '${_wardens.length}',
            icon: Icons.groups_rounded,
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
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
              title,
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
  // SEARCH FIELD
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
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search warden, phone or floor...',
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
                setState(() {
                  _searchQuery = '';
                });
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
  // WARDEN CARD
  // ------------------------------------------------------------

  Widget _buildWardenAvatar(String name, {String? photoPath}) {
    final bool hasPhoto =
        photoPath != null &&
            photoPath.isNotEmpty &&
            File(photoPath).existsSync();

    final Widget initialsText = Text(
      _initials(name),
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

  Widget _buildWardenCard(Map<String, dynamic> warden) {
    final String name = (warden['name'] ?? '').toString();
    final String phone = (warden['phone'] ?? '').toString();
    final String photoPath = (warden['photoPath'] ?? '').toString();
    final String floor = (warden['floor'] ?? '').toString();
    final String shiftStart = (warden['shiftStart'] ?? '').toString();
    final String shiftEnd = (warden['shiftEnd'] ?? '').toString();

    final String shift = shiftStart.isEmpty || shiftEnd.isEmpty
        ? 'Not set'
        : '$shiftStart - $shiftEnd';

    return GestureDetector(
      onTap: () {
        _openWardenDetails(warden);
      },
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
                _buildWardenAvatar(name, photoPath: photoPath),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Unnamed Warden' : name,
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
                                fontSize: 12,
                                color: AppColors.textSecondary,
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
                    child: _infoItem(
                      icon: Icons.layers_outlined,
                      title: 'Assigned Floor',
                      value: floor.isEmpty ? 'Not assigned' : floor,
                    ),
                  ),
                  Container(width: 1, height: 28, color: AppColors.divider),
                  Expanded(
                    child: _infoItem(
                      icon: Icons.access_time_rounded,
                      title: 'Shift Timing',
                      value: shift,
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

  Widget _infoItem({
    required IconData icon,
    required String title,
    required String value,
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
                title,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9.5,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.darkTextBlue,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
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
                Icons.groups_outlined,
                size: 40,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No Wardens Found'
                  : 'No Wardens Available',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.darkTextBlue,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Try another search or add a new warden.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // MAIN SCREEN
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> wardens = _filteredWardens;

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
            'Warden Management',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'All Wardens',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkTextBlue,
                            ),
                          ),
                        ),
                        Text(
                          '${wardens.length} found',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (wardens.isEmpty)
                      _buildEmptyState()
                    else
                      ...wardens.map(_buildWardenCard),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddWarden,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Add Warden',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}