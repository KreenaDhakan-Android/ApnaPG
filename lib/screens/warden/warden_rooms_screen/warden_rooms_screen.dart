
import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/services/room_data_service.dart';
import 'package:apna_pg/services/resident_data_service.dart';

class WardenRoomsScreen extends StatefulWidget {
  const WardenRoomsScreen({super.key});

  @override
  State<WardenRoomsScreen> createState() => _WardenRoomsScreenState();
}

class _WardenRoomsScreenState extends State<WardenRoomsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';

  static const Color _availableColor = Color(0xFF16A34A);
  static const Color _fullColor = Color(0xFFDC2626);
  static const Color _warningColor = Color(0xFFF59E0B);

  final List<String> _filters = ['All', 'Available', 'Full'];

  // Use the same room list displayed in the Owner's Rooms Screen.
  List<Map<String, dynamic>> get _rooms => RoomDataService.rooms;

  // Read residents to identify who is assigned to each room.
  List<Map<String, dynamic>> get _residents =>
      ResidentDataService.residents;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _toInt(dynamic value) {
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _value(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  int _totalBeds(Map<String, dynamic> room) {
    return _toInt(room['beds']);
  }

  List<Map<String, dynamic>> _residentsInRoom(
      Map<String, dynamic> room,
      ) {
    final roomNumber = _value(room['roomNumber']).toLowerCase();

    return _residents.where((resident) {
      return _value(resident['room']).toLowerCase() == roomNumber;
    }).toList();
  }

  int _occupiedBeds(Map<String, dynamic> room) {
    final recordedOccupied = _toInt(room['occupied']);
    final assignedResidents = _residentsInRoom(room).length;
    final totalBeds = _totalBeds(room);

    return (recordedOccupied > assignedResidents
        ? recordedOccupied
        : assignedResidents)
        .clamp(0, totalBeds);
  }

  int _vacantBeds(Map<String, dynamic> room) {
    final vacant = _totalBeds(room) - _occupiedBeds(room);
    return vacant > 0 ? vacant : 0;
  }

  String _roomStatus(Map<String, dynamic> room) {
    return _vacantBeds(room) == 0 ? 'Full' : 'Available';
  }

  List<Map<String, dynamic>> get _filteredRooms {
    final query = _searchController.text.trim().toLowerCase();

    return _rooms.where((room) {
      final roomNumber = _value(room['roomNumber']).toLowerCase();
      final floor = _value(room['floor']).toLowerCase();
      final type = _value(room['type']).toLowerCase();

      final matchesSearch = roomNumber.contains(query) ||
          floor.contains(query) ||
          type.contains(query);

      final matchesFilter = _selectedFilter == 'All' ||
          _roomStatus(room) == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  void _openRoomDetails(Map<String, dynamic> room) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _RoomDetailsSheet(
          room: room,
          residents: _residentsInRoom(room),
          totalBeds: _totalBeds(room),
          occupiedBeds: _occupiedBeds(room),
          vacantBeds: _vacantBeds(room),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final rooms = _filteredRooms;

    final totalRooms = _rooms.length;

    final totalBeds = _rooms.fold<int>(
      0,
          (sum, room) => sum + _totalBeds(room),
    );

    final occupiedBeds = _rooms.fold<int>(
      0,
          (sum, room) => sum + _occupiedBeds(room),
    );

    final vacantBeds = (totalBeds - occupiedBeds).clamp(0, totalBeds);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        toolbarHeight: 72,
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
        title: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2),
              Text(
                'Rooms',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'View room occupancy and bed availability',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summarySection(
                totalRooms: totalRooms,
                occupiedBeds: occupiedBeds,
                vacantBeds: vacantBeds,
              ),
              const SizedBox(height: 26),
              Row(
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
                  const Text(
                    'All Rooms',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkTextBlue,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${rooms.length} rooms',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _searchField(),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: _filters.map((filter) {
                  return _filterChip(
                    label: filter,
                    selected: _selectedFilter == filter,
                    onTap: () {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              if (rooms.isEmpty)
                _emptyState()
              else
                ...rooms.map(
                      (room) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GestureDetector(
                      onTap: () => _openRoomDetails(room),
                      child: _roomCard(room),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summarySection({
    required int totalRooms,
    required int occupiedBeds,
    required int vacantBeds,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                title: 'Total Rooms',
                value: totalRooms.toString(),
                icon: Icons.meeting_room_outlined,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                title: 'Occupied Beds',
                value: occupiedBeds.toString(),
                icon: Icons.bed_rounded,
                color: _fullColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                title: 'Vacant Beds',
                value: vacantBeds.toString(),
                icon: Icons.event_available_outlined,
                color: _availableColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            color.withOpacity(0.72),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: -20,
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 14, 11, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    icon,
                    color: Colors.white,
                    size: 25,
                  ),
                  const SizedBox(height: 15),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.9),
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

  Widget _searchField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search room number, floor or type',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primaryBlue,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            onPressed: () {
              _searchController.clear();
              setState(() {});
            },
            icon: const Icon(Icons.close_rounded),
          )
              : null,
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: AppColors.primaryBlue,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primaryBlue,
      backgroundColor: AppColors.surface,
      elevation: selected ? 3 : 0,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: 12.5,
      ),
      side: BorderSide(
        color: selected ? AppColors.primaryBlue : AppColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      showCheckmark: false,
    );
  }

  Widget _roomCard(Map<String, dynamic> room) {
    final beds = _totalBeds(room);
    final occupied = _occupiedBeds(room);
    final vacant = _vacantBeds(room);
    final status = _roomStatus(room);
    final isFull = status == 'Full';

    final statusColor = isFull ? _fullColor : _availableColor;
    final occupancy = beds == 0 ? 0.0 : occupied / beds;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: statusColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryBlue,
                                  AppColors.primaryBlue.withOpacity(0.72),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.meeting_room_outlined,
                              color: Colors.white,
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Room ${_value(room['roomNumber'])}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkTextBlue,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_value(room['type'])} • ${_value(room['floor'])}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _smallStat(
                            label: 'Total Beds',
                            value: beds.toString(),
                            icon: Icons.bed_outlined,
                          ),
                          _smallStat(
                            label: 'Occupied',
                            value: occupied.toString(),
                            icon: Icons.people_outline_rounded,
                            color: _fullColor,
                          ),
                          _smallStat(
                            label: 'Vacant',
                            value: vacant.toString(),
                            icon: Icons.event_available_outlined,
                            color: _availableColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Room occupancy',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${(occupancy * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkTextBlue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: occupancy,
                          minHeight: 7,
                          backgroundColor:
                          AppColors.primaryBlue.withOpacity(0.08),
                          valueColor: AlwaysStoppedAnimation(statusColor),
                        ),
                      ),
                      const SizedBox(height: 13),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'View bed details',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 15,
                            color: AppColors.primaryBlue,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _smallStat({
    required String label,
    required String value,
    required IconData icon,
    Color color = AppColors.primaryBlue,
  }) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    final noRooms = _rooms.isEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 38,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 76,
            width: 76,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.meeting_room_outlined,
              size: 38,
              color: AppColors.primaryBlue.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            noRooms ? 'No Rooms Added Yet' : 'No Rooms Found',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.darkTextBlue,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            noRooms
                ? 'No room information is available yet.'
                : 'Try changing your search or filter.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// READ-ONLY ROOM DETAILS.
class _RoomDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> room;
  final List<Map<String, dynamic>> residents;
  final int totalBeds;
  final int occupiedBeds;
  final int vacantBeds;

  const _RoomDetailsSheet({
    required this.room,
    required this.residents,
    required this.totalBeds,
    required this.occupiedBeds,
    required this.vacantBeds,
  });

  String _value(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  String _bedLabel(Map<String, dynamic> resident) {
    final bed = _value(resident['bed']);
    return bed.isEmpty ? 'Bed not specified' : 'Bed $bed';
  }

  // Convert values such as "2" and "Bed 2" into the same bed number.
  int? _bedNumber(String value) {
    final match = RegExp(r'\d+').firstMatch(value);
    return match == null ? null : int.tryParse(match.group(0)!);
  }

  @override
  Widget build(BuildContext context) {
    final assignedBedNumbers = residents
        .map((resident) => _bedNumber(_value(resident['bed'])))
        .whereType<int>()
        .toSet();

    final allResidentsHaveBedNumbers = residents.every(
          (resident) => _bedNumber(_value(resident['bed'])) != null,
    );

    final bedNumbersAreComplete =
        allResidentsHaveBedNumbers && residents.length >= occupiedBeds;

    final vacantBedNumbers = bedNumbersAreComplete
        ? List.generate(totalBeds, (index) => index + 1)
        .where((number) => !assignedBedNumbers.contains(number))
        .toList()
        : <int>[];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 42,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Room ${_value(room['roomNumber'])}',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkTextBlue,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${_value(room['type'])} • ${_value(room['floor'])}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _detailCount(
                    label: 'Total Beds',
                    value: totalBeds.toString(),
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(width: 9),
                  _detailCount(
                    label: 'Occupied',
                    value: occupiedBeds.toString(),
                    color: const Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 9),
                  _detailCount(
                    label: 'Vacant',
                    value: vacantBeds.toString(),
                    color: const Color(0xFF16A34A),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              _sectionTitle('Occupied Beds'),
              const SizedBox(height: 12),
              if (residents.isEmpty)
                _infoMessage(
                  icon: Icons.bed_outlined,
                  message:
                  'No resident assignments are available for this room.',
                )
              else
                ...residents.map((resident) {
                  final name = _value(resident['name']);
                  final phone = _value(resident['phone']);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                          AppColors.primaryBlue.withOpacity(0.09),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty ? 'Resident' : name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkTextBlue,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                phone.isEmpty ? _bedLabel(resident) : phone,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _bedLabel(resident),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 16),
              _sectionTitle('Vacant Beds'),
              const SizedBox(height: 12),
              if (vacantBeds == 0)
                _infoMessage(
                  icon: Icons.check_circle_outline_rounded,
                  message: 'There are no vacant beds in this room.',
                )
              else if (bedNumbersAreComplete &&
                  vacantBedNumbers.isNotEmpty)
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: vacantBedNumbers.map((number) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withOpacity(0.09),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                          const Color(0xFF16A34A).withOpacity(0.25),
                        ),
                      ),
                      child: Text(
                        'Bed $number',
                        style: const TextStyle(
                          color: Color(0xFF16A34A),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }).toList(),
                )
              else
                _infoMessage(
                  icon: Icons.info_outline_rounded,
                  message:
                  '$vacantBeds vacant bed(s). Individual vacant bed numbers are not available in the resident assignments.',
                ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.primaryBlue,
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Room information is view-only for wardens.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.darkTextBlue,
                          fontWeight: FontWeight.w600,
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

  Widget _detailCount({
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 13,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          height: 18,
          width: 4,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.darkTextBlue,
          ),
        ),
      ],
    );
  }

  Widget _infoMessage({
    required IconData icon,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}