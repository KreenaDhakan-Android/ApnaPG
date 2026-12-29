import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/screens/add_warden_screen/basic_warden_info.dart';
import 'package:apna_pg/screens/warden_details_screen/warden_details_screen.dart';

class WardenScreen extends StatefulWidget {
  final int pgId;
  final VoidCallback onMenuPressed;

  const WardenScreen({
    super.key,
    required this.pgId,
    required this.onMenuPressed,
  });

  @override
  State<WardenScreen> createState() => _WardenScreenState();
}

class _WardenScreenState extends State<WardenScreen> {
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _wardens = [];

  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadWardens();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // LOAD WARDENS FROM DATABASE
  // ------------------------------------------------------------

  Future<void> _loadWardens() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final response = await ApiService.getAllWardens(
        pgId: widget.pgId,
      );

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Invalid warden data received');
      }

      final List<dynamic> fetchedWardens = data['wardens'] ?? [];

      final List<Map<String, dynamic>> loadedWardens =
      fetchedWardens.map((item) {
        final warden = Map<String, dynamic>.from(item);

        debugPrint('WARDEN PHOTO PATH: ${warden['photo_path']}');

        List<dynamic> floors = [];

        final floorsData = warden['floors'];

        if (floorsData is List) {
          floors = floorsData;
        } else if (floorsData != null &&
            floorsData.toString().isNotEmpty) {
          try {
            final decodedFloors = jsonDecode(
              floorsData.toString(),
            );

            if (decodedFloors is List) {
              floors = decodedFloors;
            }
          } catch (_) {
            floors = [];
          }
        }

        String shiftStart = (warden['shift_start'] ?? '').toString();
        String shiftEnd = (warden['shift_end'] ?? '').toString();

        if (shiftStart.length >= 5) {
          shiftStart = shiftStart.substring(0, 5);
        }

        if (shiftEnd.length >= 5) {
          shiftEnd = shiftEnd.substring(0, 5);
        }

        return {
          ...warden,
          'wardenId': warden['warden_id'] ?? warden['id'],
          'name': warden['full_name'] ?? '',
          'phone': warden['phone'] ?? '',
          'floor': floors.isEmpty
              ? 'Not assigned'
              : floors.join(', '),
          'shiftStart': shiftStart,
          'shiftEnd': shiftEnd,
          'photoPath': (warden['photo_path'] ?? '').toString().isEmpty
              ? ''
              : 'http://10.143.75.72/APIs/apna_pg_api/${warden['photo_path']}',
          'students': 0,
          'pgId': widget.pgId,
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        _wardens
          ..clear()
          ..addAll(loadedWardens);

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
    }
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
  // ------------------------------------------------------------

  List<Map<String, dynamic>> get _filteredWardens {
    return _wardens.where((warden) {
      final String name =
      (warden['name'] ?? '').toString().toLowerCase();
      final String phone =
      (warden['phone'] ?? '').toString().toLowerCase();
      final String floor =
      (warden['floor'] ?? '').toString().toLowerCase();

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
    if (widget.pgId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a PG before adding a warden.'),
        ),
      );
      return;
    }

    final Map<String, dynamic>? result =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => BasicWardenInfo(
          pgId: widget.pgId,
        ),
      ),
    );

    if (result == null || !mounted) return;

    try {
      final savedWarden = await ApiService.addWarden(
        pgId: widget.pgId,
        wardenData: result,
      );

      if (!mounted) return;

      // Keep temporary password out of the warden list.
      final wardenForList = Map<String, dynamic>.from(savedWarden);
      wardenForList.remove('temporary_password');

      setState(() {
        _wardens.insert(0, {
          'floor': 'Not assigned',
          'students': 0,
          ...result,
          ...wardenForList,
          'pgId': widget.pgId,
        });

        _searchQuery = '';
        _searchController.clear();
      });

      // Show generated login credentials.
      _showSuccessDialog(
        result['name']?.toString() ?? 'Warden',
        username: savedWarden['username']?.toString() ?? '',
        temporaryPassword:
        savedWarden['temporary_password']?.toString() ?? '',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red,
        ),
      );
    }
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
      if (updated != null) {
        warden.addAll(updated);
      }
    });
  }

  // ------------------------------------------------------------
  // DELETE WARDEN
  // ------------------------------------------------------------

  Future<bool> _confirmAndDeleteWarden(
      Map<String, dynamic> warden,
      ) async {
    final String name = (warden['name'] ?? 'this warden').toString();

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Warden?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkTextBlue,
            ),
          ),
          content: Text(
            'Are you sure you want to delete $name? '
                'This warden will be removed from your active warden list.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return false;
    }

    final int? wardenId = int.tryParse(
      (warden['wardenId'] ?? '').toString(),
    );

    if (wardenId == null || wardenId <= 0) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid warden ID. Unable to delete warden.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );

      return false;
    }

    try {
      await ApiService.deleteWarden(
        pgId: widget.pgId,
        wardenId: wardenId,
      );

      if (!mounted) return true;

      setState(() {
        _wardens.removeWhere((item) {
          return item['wardenId'].toString() == wardenId.toString();
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Warden deleted successfully.'),
          backgroundColor: AppColors.primaryBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );

      return true;
    } catch (e) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete warden: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );

      return false;
    }
  }

  // ------------------------------------------------------------
  // SUCCESS DIALOG
  // ------------------------------------------------------------

  void _showSuccessDialog(
      String name, {
        required String username,
        required String temporaryPassword,
      }) {
    showDialog<void>(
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
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withOpacity(0.15),
                  blurRadius: 25,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // BLUE GRADIENT HEADER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryBlue,
                          Color(0xFF0875C9),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.30),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Warden Added!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Login credentials have been generated successfully.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // DIALOG CONTENT
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.primaryBlue,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Warden Login Details',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkTextBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (username.isNotEmpty)
                          _credentialItem(
                            title: 'USERNAME / EMAIL',
                            value: username,
                            icon: Icons.person_outline_rounded,
                          ),
                        if (temporaryPassword.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _credentialItem(
                            title: 'TEMPORARY PASSWORD',
                            value: temporaryPassword,
                            icon: Icons.key_rounded,
                          ),
                        ],
                        if (username.isEmpty ||
                            temporaryPassword.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'Login credentials were not received. '
                                  'Please check the API response.',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),

                        // SECURITY NOTE
                        Container(
                          width: double.infinity,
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
                                  'Please share these credentials securely '
                                      'with the warden. The password is shown '
                                      'only during registration.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.45,
                                    color: Color(0xFF805B19),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // DONE BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 19,
                            ),
                            label: const Text(
                              'Done',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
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
      },
    );
  }

  // ------------------------------------------------------------
  // CREDENTIAL ITEM
  // ------------------------------------------------------------

  Widget _credentialItem({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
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
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 5),
                SelectableText(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextBlue,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy $title',
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: value),
              );

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$title copied'),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(
              Icons.copy_rounded,
              color: AppColors.primaryBlue,
              size: 19,
            ),
          ),
        ],
      ),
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
        photoPath != null && photoPath.trim().isNotEmpty;

    final Widget initialsText = Text(
      _initials(name),
      style: const TextStyle(
        color: AppColors.primaryBlue,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );

    Widget avatarImage;

    if (hasPhoto) {
      final Uri? uri = Uri.tryParse(photoPath!.trim());

      if (uri != null &&
          (uri.scheme == 'http' || uri.scheme == 'https')) {
        avatarImage = Image.network(
          photoPath.trim(),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Center(child: initialsText);
          },
        );
      } else if (File(photoPath.trim()).existsSync()) {
        avatarImage = Image.file(
          File(photoPath.trim()),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Center(child: initialsText);
          },
        );
      } else {
        avatarImage = Center(child: initialsText);
      }
    } else {
      avatarImage = Center(child: initialsText);
    }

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
      child: ClipOval(
        child: SizedBox.expand(
          child: avatarImage,
        ),
      ),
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

    return Dismissible(
      key: ValueKey(
        'warden_${warden['wardenId'] ?? warden['id'] ?? name}',
      ),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmAndDeleteWarden(warden),
      background: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: const Color(0xFFDC2626),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      child: GestureDetector(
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
                    Container(
                      width: 1,
                      height: 28,
                      color: AppColors.divider,
                    ),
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
        leading: IconButton(
          onPressed: widget.onMenuPressed,
          icon: const Icon(
            Icons.menu_rounded,
            color: AppColors.textWhite,
            size: 25,
          ),
          tooltip: 'Open menu',
        ),
        centerTitle: false,
        titleSpacing: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 4),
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
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: CircularProgressIndicator(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      )
                    else if (_loadError != null)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Text(
                                'Unable to load wardens: $_loadError',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: _loadWardens,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (wardens.isEmpty)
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Add Warden',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}