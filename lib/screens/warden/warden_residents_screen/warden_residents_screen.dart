
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/services/resident_data_service.dart';

class WardenResidentsScreen extends StatefulWidget {
  const WardenResidentsScreen({super.key});

  @override
  State<WardenResidentsScreen> createState() =>
      _WardenResidentsScreenState();
}

class _WardenResidentsScreenState extends State<WardenResidentsScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';

  List<Map<String, dynamic>> get _filteredResidents {
    final residents = ResidentDataService.residents;

    return residents.where((resident) {
      final name = '${resident['name'] ?? ''}'.toLowerCase();
      final room = '${resident['room'] ?? ''}'.toLowerCase();
      final phone = '${resident['phone'] ?? ''}'.toLowerCase();

      return name.contains(_searchQuery) ||
          room.contains(_searchQuery) ||
          phone.contains(_searchQuery);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _value(dynamic value, {String fallback = 'Not provided'}) {
    if (value == null || '$value'.trim().isEmpty) {
      return fallback;
    }

    return '$value'.trim();
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length >= 2 &&
        parts.first.isNotEmpty &&
        parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }

    return name.isEmpty ? '?' : name[0].toUpperCase();
  }

  Future<void> _callResident(String phone) async {
    if (phone.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phone number not available')),
      );
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone);

    try {
      final launched = await launchUrl(uri);

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open phone app')),
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to make a call')),
      );
    }
  }

  void _showResidentDetails(Map<String, dynamic> resident) {
    final name = _value(resident['name'], fallback: 'Unnamed Resident');
    final phone = _value(resident['phone']);
    final photoPath = '${resident['photoPath'] ?? ''}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 22),

                  _buildAvatar(name, photoPath, size: 76),
                  const SizedBox(height: 12),

                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkTextBlue,
                    ),
                  ),

                  const SizedBox(height: 22),

                  _detailRow(
                    Icons.phone_outlined,
                    'Phone Number',
                    phone,
                  ),
                  _detailRow(
                    Icons.meeting_room_outlined,
                    'Room',
                    _value(resident['room'], fallback: 'Not assigned'),
                  ),
                  _detailRow(
                    Icons.bed_outlined,
                    'Bed',
                    _value(resident['bed'], fallback: 'Not assigned'),
                  ),
                  _detailRow(
                    Icons.event_available_outlined,
                    'Joining Date',
                    _value(resident['joiningDate']),
                  ),
                  _detailRow(
                    Icons.school_outlined,
                    'Course',
                    _value(resident['course']),
                  ),
                  _detailRow(
                    Icons.calendar_today_outlined,
                    'Year',
                    _value(resident['year']),
                  ),
                  _detailRow(
                    Icons.account_balance_outlined,
                    'College',
                    _value(resident['college']),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: phone == 'Not provided'
                          ? null
                          : () => _callResident(phone),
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(
      String name,
      String photoPath, {
        double size = 54,
      }) {
    final hasPhoto = photoPath.isNotEmpty &&
        File(photoPath).existsSync();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primaryBlue.withOpacity(0.10),
        border: Border.all(
          color: AppColors.primaryBlue.withOpacity(0.20),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: hasPhoto
          ? Image.file(
        File(photoPath),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _avatarInitials(name, size),
      )
          : _avatarInitials(name, size),
    );
  }

  Widget _avatarInitials(String name, double size) {
    return Text(
      _initials(name),
      style: TextStyle(
        fontSize: size * 0.30,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryBlue,
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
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
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value.trim().toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: 'Search by name, room or phone...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.primaryBlue,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
          onPressed: () {
            _searchController.clear();
            setState(() => _searchQuery = '');
          },
          icon: const Icon(Icons.close_rounded),
        )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildResidentCard(Map<String, dynamic> resident) {
    final name = _value(
      resident['name'],
      fallback: 'Unnamed Resident',
    );

    final phone = _value(resident['phone']);
    final room = _value(
      resident['room'],
      fallback: 'Not assigned',
    );
    final bed = _value(
      resident['bed'],
      fallback: 'Not assigned',
    );
    final joiningDate = _value(resident['joiningDate']);
    final photoPath = '${resident['photoPath'] ?? ''}';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildAvatar(name, photoPath),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkTextBlue,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      phone,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Call resident',
                onPressed: phone == 'Not provided'
                    ? null
                    : () => _callResident(phone),
                icon: const Icon(
                  Icons.call_outlined,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _smallInfo(
                  Icons.meeting_room_outlined,
                  'Room',
                  room,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _smallInfo(
                  Icons.bed_outlined,
                  'Bed',
                  bed,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.event_available_outlined,
                size: 16,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 7),
              const Text(
                'Joined:',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  joiningDate,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextBlue,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _showResidentDetails(resident),
                child: const Text(
                  'View Details',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primaryBlue),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState({required bool isSearching}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 55),
        child: Column(
          children: [
            Icon(
              isSearching
                  ? Icons.search_off_rounded
                  : Icons.people_outline_rounded,
              size: 55,
              color: AppColors.primaryBlue.withOpacity(0.45),
            ),
            const SizedBox(height: 14),
            Text(
              isSearching ? 'No residents found' : 'No residents added yet',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkTextBlue,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isSearching
                  ? 'Try searching with another name or room.'
                  : 'Completed resident records will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final residents = _filteredResidents;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Residents',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'All Residents',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkTextBlue,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.09),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${ResidentDataService.residents.length} Residents',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildSearchField(),
                ],
              ),
            ),

            Expanded(
              child: residents.isEmpty
                  ? _buildEmptyState(
                isSearching: _searchQuery.isNotEmpty,
              )
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
                physics: const BouncingScrollPhysics(),
                itemCount: residents.length,
                itemBuilder: (context, index) {
                  return _buildResidentCard(residents[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
