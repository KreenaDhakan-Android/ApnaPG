import 'dart:io';

import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/data/room_store.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/screens/edit_room_screen/edit_room_screen.dart';
import 'package:apna_pg/services/resident_data_service.dart';
import 'package:apna_pg/services/room_data_service.dart';

class RoomDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> room;

  const RoomDetailsScreen({super.key, required this.room});

  // Colors for room availability (same as the room list).
  static const Color _availableColor = Color(0xFF16A34A);
  static const Color _fullColor = Color(0xFFDC2626);

  // Makes "Room 101", "room101" and "101" comparable.
  String _normalizeRoom(String value) {
    return value
        .toLowerCase()
        .replaceAll('room', '')
        .replaceAll(RegExp(r'[\s\-_:#]'), '')
        .trim();
  }

  // Residents that are assigned to this room.
  List<Map<String, dynamic>> get _roomResidents {
    final String roomNumber = _normalizeRoom(
      room['roomNumber'].toString(),
    );

    if (roomNumber.isEmpty) return [];

    return ResidentDataService.residents.where((resident) {
      final String residentRoom = _normalizeRoom(
        (resident['room'] ?? '').toString(),
      );

      return residentRoom.isNotEmpty && residentRoom == roomNumber;
    }).toList();
  }

  // Navigate to Edit Room screen.
  Future<void> _editRoom(BuildContext context) async {
    final updatedRoom = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditRoomScreen(
          room: room,
        ),
      ),
    );

    if (updatedRoom != null && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  // Delete room from database and local stores.
  Future<void> _deleteRoom(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Room?'),
          content: Text(
            'Are you sure you want to delete Room ${room['roomNumber']}? '
                'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      final int roomId = int.parse('${room['roomId']}');
      final int pgId = int.parse('${room['pgId']}');

      await ApiService.deleteRoom(
        roomId: roomId,
        pgId: pgId,
      );

      // Remove the deleted room from both local stores.
      bool matchesRoom(Map<String, dynamic> item) {
        return '${item['roomId']}' == '$roomId' &&
            '${item['pgId']}' == '$pgId';
      }

      RoomDataService.rooms.removeWhere(matchesRoom);
      RoomStore.rooms.removeWhere(matchesRoom);

      if (!context.mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final int beds = (room['beds'] as num?)?.toInt() ?? 0;
    final int occupied = (room['occupied'] as num?)?.toInt() ?? 0;
    final int vacant = beds > occupied ? beds - occupied : 0;
    final bool isFull = room['status'] == 'Full';
    final Color statusColor = isFull ? _fullColor : _availableColor;

    final List<Map<String, dynamic>> residents = _roomResidents;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        toolbarHeight: 72,
        centerTitle: false,
        titleSpacing: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryBlue,
                AppColors.primaryBlue.withOpacity(0.78),
              ],
            ),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Room Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Bed availability and residents',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Room',
            onPressed: () => _editRoom(context),
            icon: const Icon(
              Icons.edit_outlined,
              color: Colors.white,
            ),
          ),
          IconButton(
            tooltip: 'Delete Room',
            onPressed: () => _deleteRoom(context),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(statusColor, isFull),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      icon: Icons.bed_outlined,
                      label: 'Total Beds',
                      value: beds.toString(),
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statCard(
                      icon: Icons.people_outline_rounded,
                      label: 'Occupied',
                      value: occupied.toString(),
                      color: _fullColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statCard(
                      icon: Icons.event_available_outlined,
                      label: 'Vacant',
                      value: vacant.toString(),
                      color: _availableColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              _sectionTitle('Room Information'),

              const SizedBox(height: 14),

              _buildInfoCard(),

              const SizedBox(height: 26),

              _sectionTitle('Bed Status'),

              const SizedBox(height: 14),

              _buildBedStatus(beds, occupied),

              const SizedBox(height: 26),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Residents'),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${residents.length} resident'
                          '${residents.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              if (residents.isEmpty)
                _buildNoResidents()
              else
                ...residents.map(
                      (resident) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _residentCard(resident),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Section heading with the blue accent bar.
  Widget _sectionTitle(String title) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.darkTextBlue,
          ),
        ),
      ],
    );
  }

  // Big gradient card with room number, floor and status.
  Widget _buildHeaderCard(Color statusColor, bool isFull) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryBlue,
            AppColors.primaryBlue.withOpacity(0.78),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.30),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned(
              right: -26,
              top: -30,
              child: Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.textWhite.withOpacity(0.10),
                ),
              ),
            ),
            Positioned(
              left: -22,
              bottom: -36,
              child: Container(
                height: 92,
                width: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.textWhite.withOpacity(0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    height: 62,
                    width: 62,
                    decoration: BoxDecoration(
                      color: AppColors.textWhite.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.textWhite.withOpacity(0.30),
                      ),
                    ),
                    child: const Icon(
                      Icons.meeting_room_outlined,
                      color: AppColors.textWhite,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Room ${room['roomNumber']}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textWhite,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.layers_outlined,
                              size: 15,
                              color: AppColors.textWhite.withOpacity(0.88),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                room['floor'].toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textWhite.withOpacity(0.88),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.textWhite,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isFull
                              ? Icons.block_rounded
                              : Icons.check_circle_rounded,
                          size: 14,
                          color: statusColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          room['status'].toString(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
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

  // Small stat card (Total Beds / Occupied / Vacant).
  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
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
    );
  }

  // Room information rows.
  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _infoRow(
            Icons.meeting_room_outlined,
            'Room number',
            room['roomNumber'].toString(),
          ),
          const Divider(height: 1, color: AppColors.border),
          _infoRow(
            Icons.layers_outlined,
            'Floor',
            room['floor'].toString(),
          ),
          const Divider(height: 1, color: AppColors.border),
          _infoRow(
            Icons.bed_outlined,
            'Room type',
            room['type'].toString(),
          ),
          const Divider(height: 1, color: AppColors.border),
          _infoRow(
            Icons.info_outline_rounded,
            'Availability',
            room['status'].toString(),
            valueColor: room['status'] == 'Full'
                ? _fullColor
                : _availableColor,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
      IconData icon,
      String title,
      String value, {
        Color? valueColor,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 17,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: valueColor ?? AppColors.darkTextBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // One bed icon per bed: red = occupied, green = vacant.
  Widget _buildBedStatus(int beds, int occupied) {
    if (beds <= 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Text(
          'No beds added for this room.',
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(beds, (index) {
              final bool isOccupied = index < occupied;
              final Color color = isOccupied ? _fullColor : _availableColor;

              return Container(
                width: 62,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: color.withOpacity(0.25),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      isOccupied ? Icons.bed_rounded : Icons.bed_outlined,
                      size: 24,
                      color: color,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Bed ${index + 1}',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _legendDot(_fullColor, 'Occupied'),
              const SizedBox(width: 18),
              _legendDot(_availableColor, 'Vacant'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 9,
          width: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // Resident living in this room.
  Widget _residentCard(Map<String, dynamic> resident) {
    final String name = (resident['name'] ?? '').toString();
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final String photoPath = (resident['photoPath'] ?? '').toString();

    final String phone = (
        resident['phone'] ??
            resident['mobile'] ??
            resident['phoneNumber'] ??
            ''
    ).toString();

    Widget initialWidget() {
      return Center(
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryBlue,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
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
            child: ClipOval(
              child: photoPath.isNotEmpty
                  ? Image.file(
                File(photoPath),
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    initialWidget(),
              )
                  : initialWidget(),
            ),
          ),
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
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkTextBlue,
                  ),
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 13,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          phone,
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
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bed_outlined,
                  size: 13,
                  color: AppColors.primaryBlue,
                ),
                SizedBox(width: 4),
                Text(
                  'Resident',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResidents() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 34,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 68,
            width: 68,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.people_outline_rounded,
              size: 34,
              color: AppColors.primaryBlue.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No Residents Yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextBlue,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'No resident is assigned to this room.',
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
}