import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/add_room_screen/add_room_screen.dart';
import 'package:apna_pg/services/room_data_service.dart';

class AssignRoomScreen extends StatefulWidget {
  final Map<String, dynamic> residentData;
  final List<Map<String, dynamic>> pgs;
  final List<Map<String, dynamic>> rooms;
  final String? initialPgId;
  final String userRole;

  const AssignRoomScreen({
    super.key,
    required this.residentData,
    this.pgs = const [],
    this.rooms = const [],
    this.initialPgId,
    this.userRole = 'owner',
  });

  @override
  State<AssignRoomScreen> createState() => _AssignRoomScreenState();
}

class _AssignRoomScreenState extends State<AssignRoomScreen> {
  String? selectedPgId;
  int selectedRoomIndex = 0;
  int? selectedBedIndex;

  late List<Map<String, dynamic>> _rooms;
  bool _loadingRooms = false;

  final TextEditingController _rentController = TextEditingController();
  final TextEditingController _depositController = TextEditingController();
  final TextEditingController _depositPaidController =
  TextEditingController();

  @override
  void initState() {
    super.initState();

    _rooms = List<Map<String, dynamic>>.from(widget.rooms);

    if (widget.pgs.isNotEmpty) {
      final bool initialPgExists = widget.pgs.any(
            (pg) => '${pg['pg_id']}' == widget.initialPgId,
      );

      selectedPgId = initialPgExists
          ? widget.initialPgId
          : '${widget.pgs.first['pg_id']}';
    }

    _selectFirstAvailableRoom();
    _loadRoomsFromBackend();
  }

  @override
  void dispose() {
    _rentController.dispose();
    _depositController.dispose();
    _depositPaidController.dispose();
    super.dispose();
  }

  // SELECTED PG

  Map<String, dynamic>? get selectedPg {
    for (final pg in widget.pgs) {
      if ('${pg['pg_id']}' == selectedPgId) {
        return pg;
      }
    }
    return null;
  }

  // AVAILABLE ROOMS

  List<Map<String, dynamic>> get availableRooms {
    return _rooms.where((room) {
      final roomPgId = room['pgId'];

      final bool matchesPg = selectedPgId == null ||
          roomPgId == null ||
          '$roomPgId' == selectedPgId;

      return matchesPg && _isRoomAvailable(room);
    }).toList();
  }

  Map<String, dynamic>? get selectedRoom {
    final rooms = availableRooms;

    if (rooms.isEmpty ||
        selectedRoomIndex < 0 ||
        selectedRoomIndex >= rooms.length) {
      return null;
    }

    return rooms[selectedRoomIndex];
  }

  // BEDS

  List<Map<String, dynamic>> _bedsForRoom(Map<String, dynamic> room) {
    // Prefer real bed data from the backend (has bedId)
    final details = room['bedDetails'];

    if (details is List && details.isNotEmpty) {
      return details.map<Map<String, dynamic>>((b) {
        final bed = Map<String, dynamic>.from(b as Map);
        return <String, dynamic>{
          'bedId': bed['bedId'],
          'bedNumber': 'Bed ${bed['bedNumber']}',
          'occupied': '${bed['status']}'.toLowerCase() != 'available',
        };
      }).toList();
    }

    // Fallback (old behaviour)
    final rawBeds = room['beds'];

    if (rawBeds is List) {
      return rawBeds.map<Map<String, dynamic>>((bed) {
        return Map<String, dynamic>.from(bed as Map);
      }).toList();
    }

    final int totalBeds = int.tryParse('$rawBeds') ?? 0;

    final List<String> occupiedNames = room['occupiedBeds'] is List
        ? (room['occupiedBeds'] as List).map((e) => '$e').toList()
        : <String>[];

    return List.generate(totalBeds, (i) {
      final String name = 'Bed ${i + 1}';

      return <String, dynamic>{
        'bedNumber': name,
        'occupied': occupiedNames.contains(name),
      };
    });
  }

  List<Map<String, dynamic>> get roomBeds {
    final room = selectedRoom;

    if (room == null) {
      return [];
    }

    return _bedsForRoom(room)
        .where((bed) => !_isBedOccupied(bed))
        .toList();
  }

  bool _isBedOccupied(Map<String, dynamic> bed) {
    return bed['occupied'] == true;
  }

  int _availableBedCount(Map<String, dynamic> room) {
    return _bedsForRoom(room)
        .where((bed) => !_isBedOccupied(bed))
        .length;
  }

  bool _isRoomAvailable(Map<String, dynamic> room) {
    return room['available'] != false &&
        room['status'] != 'Full' &&
        _availableBedCount(room) > 0;
  }

  // INITIAL ROOM

  void _selectFirstAvailableRoom() {
    final rooms = availableRooms;

    selectedRoomIndex = rooms.isEmpty ? -1 : 0;
    selectedBedIndex = null;

    _rentController.text = '';
    _depositController.text = '';
    _depositPaidController.text = '';

    if (rooms.isEmpty) {
      return;
    }

    final beds = roomBeds;

    if (beds.isNotEmpty) {
      selectedBedIndex = 0;
    }

    _fillRentFromRoom(rooms.first);
    _fillDepositFromRoom(rooms.first);
  }

  void _fillRentFromRoom(Map<String, dynamic> room) {
    final rent = room['rent'];

    if (rent == null || '$rent'.trim().isEmpty) {
      _rentController.text = '';
    } else {
      _rentController.text = '$rent'.replaceAll('₹', '').trim();
    }
  }

  void _fillDepositFromRoom(Map<String, dynamic> room) {
    final deposit = room['deposit'];

    if (deposit == null || '$deposit'.trim().isEmpty) {
      _depositController.text = '';
    } else {
      _depositController.text =
          '$deposit'.replaceAll('₹', '').trim();
    }

    _depositPaidController.text = '';
  }

  // LOAD ROOMS FROM BACKEND

  Future<void> _loadRoomsFromBackend() async {
    final int? pgId = int.tryParse(selectedPgId ?? '');

    if (pgId == null) {
      return;
    }

    setState(() {
      _loadingRooms = true;
    });

    try {
      await RoomDataService.loadRooms(pgId: pgId);

      if (!mounted) return;

      setState(() {
        _rooms = List<Map<String, dynamic>>.from(RoomDataService.rooms);
        _loadingRooms = false;
        _selectFirstAvailableRoom();
      });
    } catch (e) {
      debugPrint('LOAD ROOMS ERROR: $e');

      if (!mounted) return;

      setState(() {
        _loadingRooms = false;
      });
    }
  }

  // ADD ROOM

  Future<void> _addRoom() async {
    if (selectedPgId == null) {
      _showMessage('Please select a PG first.');
      return;
    }

    final int? pgId = int.tryParse(selectedPgId!);

    if (pgId == null) {
      _showMessage('Invalid PG selected.');
      return;
    }

    final room = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddRoomScreen(
          pgId: pgId,
        ),
      ),
    );

    if (!mounted || room == null) return;

    final String roomNumber =
    room['roomNumber'].toString().trim().toLowerCase();

    final bool alreadyExists = RoomDataService.rooms.any(
          (existingRoom) =>
      existingRoom['roomNumber']
          .toString()
          .trim()
          .toLowerCase() ==
          roomNumber,
    );

    if (alreadyExists) {
      _showMessage('This room number already exists.');
      return;
    }

    RoomDataService.rooms.add(room);

    setState(() {
      _rooms.add(room);

      final int newIndex = availableRooms.indexOf(room);

      if (newIndex >= 0) {
        selectedRoomIndex = newIndex;
        selectedBedIndex = null;

        if (roomBeds.isNotEmpty) {
          selectedBedIndex = 0;
        }

        _fillRentFromRoom(room);
        _fillDepositFromRoom(room);
      } else {
        _selectFirstAvailableRoom();
      }
    });

    _showMessage('Room added successfully');
  }

  // SELECT ROOM

  void _selectRoom(int index) {
    final rooms = availableRooms;

    if (index < 0 || index >= rooms.length) {
      return;
    }

    if (!_isRoomAvailable(rooms[index])) {
      _showMessage('This room has no available beds.');
      return;
    }

    setState(() {
      selectedRoomIndex = index;
      selectedBedIndex = null;

      final beds = roomBeds;

      if (beds.isNotEmpty) {
        selectedBedIndex = 0;
      }

      _fillRentFromRoom(rooms[index]);
      _fillDepositFromRoom(rooms[index]);
    });
  }

  // SELECT BED

  void _selectBed(int index) {
    final beds = roomBeds;

    if (index < 0 || index >= beds.length) {
      return;
    }

    if (_isBedOccupied(beds[index])) {
      return;
    }

    setState(() {
      selectedBedIndex = index;
    });
  }

  // DISPLAY VALUES

  String _displayMoney(dynamic value) {
    if (value == null || '$value'.trim().isEmpty) {
      return 'Not set';
    }

    final text = '$value';
    return text.startsWith('₹') ? text : '₹$text';
  }

  String _displayValue(dynamic value) {
    if (value == null || '$value'.trim().isEmpty) {
      return 'Not specified';
    }

    return '$value';
  }

  // ASSIGN ROOM

  void _assignRoom() {
    final room = selectedRoom;
    final beds = roomBeds;

    if (room == null) {
      _showMessage('Please select a room.');
      return;
    }

    if (selectedBedIndex == null ||
        selectedBedIndex! >= beds.length) {
      _showMessage('Please select an available bed.');
      return;
    }

    final bed = beds[selectedBedIndex!];

    if (_isBedOccupied(bed)) {
      _showMessage('This bed is already occupied.');
      return;
    }

    final String rent = _rentController.text.trim();

    if (rent.isEmpty) {
      _showMessage('Please enter the monthly rent.');
      return;
    }

    final String deposit = _depositController.text.trim();

    final int totalDepositAmount =
        int.tryParse(deposit) ?? 0;

    final int depositPaidAmount =
        int.tryParse(_depositPaidController.text.trim()) ?? 0;

    if (depositPaidAmount > totalDepositAmount) {
      _showMessage(
        'Deposit paid cannot be greater than the total security deposit.',
      );
      return;
    }

    // Convert IDs to the types the receiver expects.
    final int? pgId = int.tryParse(selectedPgId ?? '');

    final dynamic rawRoomId =
        room['id'] ?? room['room_id'] ?? room['roomId'];
    final int? roomId = int.tryParse('$rawRoomId');

    final dynamic rawBedId = bed['id'] ?? bed['bed_id'] ?? bed['bedId'];
    final int? bedId = int.tryParse('$rawBedId');

    debugPrint('ASSIGN -> pgId=$pgId roomId=$roomId bedId=$bedId '
        'room=$room bed=$bed');

    if (pgId == null) {
      _showMessage('PG ID is missing or invalid.');
      return;
    }

    if (roomId == null) {
      _showMessage(
        'This room has no valid ID. Check how rooms are loaded/saved.',
      );
      return;
    }

    if (bedId == null) {
      _showMessage('This bed has no valid ID.');
      return;
    }

    final Map<String, dynamic> assignedResident = {
      ...widget.residentData,
      'pgId': pgId,
      'pg': selectedPg?['pg_name'],
      'roomId': roomId,
      'room': room['roomNumber'],
      'bedId': bedId,
      'bed': bed['bedNumber'],
      // Integer bed number (e.g. "Bed 1" -> 1) for ApiService.addResident.
      'bedNumber': int.tryParse(
        '${bed['bedNumber']}'.replaceAll(RegExp(r'[^0-9]'), ''),
      ),

      // Monthly rent is tracked separately.
      'rent': rent,
      'rentPaid': 0,
      'rentBalance': int.tryParse(rent) ?? 0,

      // Security deposit is tracked separately.
      'deposit': deposit,
      'depositPaid': depositPaidAmount,
      'depositBalance': totalDepositAmount - depositPaidAmount,
    };

    Navigator.pop(context, assignedResident);
  }

  // SHOW MESSAGE

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // STEP INDICATOR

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
                isCompleted: true,
              ),
              Expanded(
                child: Container(
                  height: 1.5,
                  color: AppColors.primaryBlue,
                ),
              ),
              _stepCircle(
                number: '3',
                isActive: true,
                isCompleted: false,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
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
              ? Colors.white
              : const Color(0xFF59636A),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // SECTION TITLE

  Widget _sectionTitle({
    required IconData icon,
    required String title,
    String? subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.primaryBlue,
          size: 27,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ROOM CARD

  Widget _buildRoomCard({required int index}) {
    final room = availableRooms[index];
    final bool isSelected = selectedRoomIndex == index;

    return GestureDetector(
      onTap: () => _selectRoom(index),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withOpacity(0.06)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryBlue
                : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _displayValue(room['roomNumber']),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? AppColors.primaryBlue
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_availableBedCount(room)} free',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BED CARD

  Widget _buildBedCard({required int index}) {
    final bed = roomBeds[index];

    final bool isOccupied = _isBedOccupied(bed);
    final bool isSelected = selectedBedIndex == index;

    return GestureDetector(
      onTap: isOccupied ? null : () => _selectBed(index),
      child: Container(
        width: 145,
        height: 118,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withOpacity(0.08)
              : isOccupied
              ? const Color(0xFFF2F5F8)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryBlue
                : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _displayValue(bed['bedNumber']),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 25,
                    height: 25,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: AppColors.textWhite,
                      size: 16,
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 25,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isOccupied
                          ? const Color(0xFFE2E8F0)
                          : const Color(0xFFE2F8EE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isOccupied ? 'Occupied' : 'Available',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isOccupied
                            ? const Color(0xFF52647A)
                            : Colors.green,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ROOM DETAILS

  Widget _buildRoomDetails() {
    final room = selectedRoom;

    if (room == null) {
      return const Text(
        'Select an available room to view its details.',
        style: TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
      );
    }

    final beds = roomBeds;

    final String selectedBedName =
    selectedBedIndex != null && selectedBedIndex! < beds.length
        ? _displayValue(beds[selectedBedIndex!]['bedNumber'])
        : 'Not selected';

    final int rentAmount =
        int.tryParse(_rentController.text.trim()) ?? 0;

    final int totalDepositAmount =
        int.tryParse(_depositController.text.trim()) ?? 0;

    final int depositPaidAmount =
        int.tryParse(_depositPaidController.text.trim()) ?? 0;

    final int depositBalance =
        totalDepositAmount - depositPaidAmount;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 100,
                height: 115,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bedroom_parent_outlined,
                  size: 48,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayValue(room['roomNumber']),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _isRoomAvailable(room)
                            ? const Color(0xFFE2F8EE)
                            : const Color(0xFFE9EEF3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _isRoomAvailable(room) ? 'Available' : 'Full',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _isRoomAvailable(room)
                              ? Colors.green
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.bed_outlined,
                          size: 21,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            '${_bedsForRoom(room).length} Beds • ${_availableBedCount(room)} Free',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.apartment_outlined,
                          size: 21,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            _displayValue(room['floor']),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.only(left: 28),
                      child: Text(
                        _displayValue(room['type']),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: AppColors.border),
          const SizedBox(height: 16),
          const Text(
            'Selected Bed',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            selectedBedName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // MONTHLY RENT
          const Text(
            'Monthly Rent',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _rentController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Enter monthly rent',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              prefixText: '₹ ',
              prefixStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.primaryBlue,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // TOTAL SECURITY DEPOSIT
          const Text(
            'Security Deposit',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _depositController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Enter total security deposit',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              prefixText: '₹ ',
              prefixStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.primaryBlue,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // SECURITY DEPOSIT ALREADY PAID
          const Text(
            'Security Deposit Paid',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _depositPaidController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Enter deposit amount paid',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              prefixText: '₹ ',
              prefixStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.primaryBlue,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // SEPARATE RENT AND DEPOSIT BALANCES
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Monthly Rent Due',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '₹$rentAmount',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Security Deposit Paid',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '₹$depositPaidAmount',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Remaining Security Deposit',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '₹${depositBalance < 0 ? 0 : depositBalance}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BUILD

  @override
  Widget build(BuildContext context) {
    debugPrint('BUILD -> pgId=$selectedPgId rooms=${_rooms.length} '
        'available=${availableRooms.length} selectedBed=$selectedBedIndex');

    final rooms = availableRooms;
    final beds = roomBeds;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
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
            _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SELECT ROOM
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(
                            icon: Icons.door_front_door_outlined,
                            title: 'Select Room',
                          ),
                          const SizedBox(height: 18),
                          if (rooms.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              child: Text(
                                'No available rooms found. Add a room to continue.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          else
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: List.generate(
                                rooms.length,
                                    (index) => _buildRoomCard(
                                  index: index,
                                ),
                              ),
                            ),

                          // ADD ROOM BUTTON - OWNER ONLY
                          if (widget.userRole.toLowerCase() == 'owner') ...[
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: _addRoom,
                                icon: const Icon(
                                  Icons.add_rounded,
                                  size: 20,
                                ),
                                label: const Text(
                                  'Add Room',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primaryBlue,
                                  side: const BorderSide(
                                    color: AppColors.primaryBlue,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // SELECT BED
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(
                            icon: Icons.bed_outlined,
                            title: 'Select Bed',
                            subtitle:
                            'Choose an available bed from the selected room.',
                          ),
                          const SizedBox(height: 18),
                          if (beds.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              child: Text(
                                'No available beds for this room.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          else
                            SizedBox(
                              height: 118,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount: beds.length,
                                separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  return _buildBedCard(
                                    index: index,
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ROOM DETAILS
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(
                            icon: Icons.description_outlined,
                            title: 'Room Details',
                          ),
                          const SizedBox(height: 16),
                          _buildRoomDetails(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ASSIGN ROOM
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: selectedRoom != null &&
                            selectedBedIndex != null &&
                            selectedBedIndex! < beds.length &&
                            !_isBedOccupied(
                              beds[selectedBedIndex!],
                            )
                            ? _assignRoom
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          disabledBackgroundColor: AppColors.border,
                          foregroundColor: AppColors.textWhite,
                          disabledForegroundColor:
                          AppColors.textSecondary,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Assign Room',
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