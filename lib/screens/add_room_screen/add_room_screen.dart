import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/data/room_store.dart';
import 'package:apna_pg/core/network/api_service.dart';

class AddRoomScreen extends StatefulWidget {
  final int pgId;

  const AddRoomScreen({
    super.key,
    required this.pgId,
  });

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _roomNumberController =
  TextEditingController();

  final TextEditingController _floorController =
  TextEditingController();

  String _selectedRoomType = 'Double Sharing';
  int _selectedBeds = 2;

  bool _isSaving = false;

  @override
  void dispose() {
    _roomNumberController.dispose();
    _floorController.dispose();
    super.dispose();
  }

  void _updateRoomType(String type) {
    setState(() {
      _selectedRoomType = type;

      if (type == 'Single Sharing') {
        _selectedBeds = 1;
      } else if (type == 'Double Sharing') {
        _selectedBeds = 2;
      } else if (type == 'Triple Sharing') {
        _selectedBeds = 3;
      } else {
        _selectedBeds = 4;
      }
    });
  }

  Future<void> _addRoom() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final String roomNumber = _roomNumberController.text.trim();

    final String floorNumber = _floorController.text.trim().isEmpty
        ? 'Ground Floor'
        : _floorController.text.trim();

    String roomType;

    if (_selectedRoomType == 'Single Sharing') {
      roomType = 'single';
    } else if (_selectedRoomType == 'Double Sharing') {
      roomType = 'double';
    } else if (_selectedRoomType == 'Triple Sharing') {
      roomType = 'triple';
    } else {
      roomType = 'four_plus';
    }

    try {
      // Save room in MySQL through PHP API.
      final response = await ApiService.addRoom(
        pgId: widget.pgId,
        roomNumber: roomNumber,
        floorNumber: floorNumber,
        roomType: roomType,
        totalBeds: _selectedBeds,
      );

      final data = Map<String, dynamic>.from(response['data']);

      // Prepare room data for existing Flutter screens.
      final room = <String, dynamic>{
        'roomId': data['room_id'],
        'pgId': data['pg_id'],
        'roomNumber': data['room_number'],
        'floor': data['floor_number'] ?? 'Ground Floor',
        'type': _selectedRoomType,
        'beds': data['total_beds'],
        'occupied': 0,
        'occupiedBeds': <String>[],
        'status': 'Available',
      };

      // Keep resident screen's room store synchronized.
      RoomStore.add(room);

      if (!mounted) return;

      Navigator.pop(context, room);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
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
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF06498E),
                Color(0xFF043F84),
              ],
            ),
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textWhite,
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add New Room',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.textWhite,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Add room details',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.textWhite,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF5F9FF),
              Color(0xFFF8FAFC),
              Color(0xFFEAF3FF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFFDCE8F5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryBlue.withOpacity(0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primaryBlue.withOpacity(0.18),
                                    AppColors.primaryBlue.withOpacity(0.06),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.meeting_room_outlined,
                                color: AppColors.primaryBlue,
                                size: 25,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Room Information',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(
                          height: 1,
                          color: Color(0xFFDCE8F5),
                        ),
                        const SizedBox(height: 22),

                        // ROOM NUMBER
                        _textField(
                          controller: _roomNumberController,
                          label: 'Room Number',
                          hintText: 'Enter room number',
                          icon: Icons.door_front_door_outlined,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter room number';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        // FLOOR
                        _textField(
                          controller: _floorController,
                          label: 'Floor',
                          hintText: 'Example: First Floor',
                          icon: Icons.layers_outlined,
                        ),

                        const SizedBox(height: 26),

                        // ROOM TYPE HEADING
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Room Type',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // ROOM TYPE OPTIONS
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            'Single Sharing',
                            'Double Sharing',
                            'Triple Sharing',
                            'Four+ Sharing',
                          ].map((type) {
                            final isSelected =
                                _selectedRoomType == type;

                            return GestureDetector(
                              onTap: () => _updateRoomType(type),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryBlue
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryBlue
                                        : const Color(0xFFDCE8F5),
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                    BoxShadow(
                                      color: AppColors.primaryBlue
                                          .withOpacity(0.20),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isSelected) ...[
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 15,
                                        color: AppColors.textWhite,
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Text(
                                      type,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? AppColors.textWhite
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 26),

                        // NUMBER OF BEDS HEADING
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Number of Beds',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // BED COUNTER
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3FAFF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFDCE8F5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue
                                      .withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.bed_outlined,
                                  color: AppColors.primaryBlue,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Total Beds',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              _bedButton(
                                icon: Icons.remove,
                                onTap: () {
                                  if (_selectedBeds > 1) {
                                    setState(() {
                                      _selectedBeds--;
                                    });
                                  }
                                },
                                isAdd: false,
                              ),
                              const SizedBox(width: 14),
                              Text(
                                '$_selectedBeds',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              _bedButton(
                                icon: Icons.add,
                                onTap: () {
                                  if (_selectedBeds < 10) {
                                    setState(() {
                                      _selectedBeds++;
                                    });
                                  }
                                },
                                isAdd: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  // ADD ROOM BUTTON
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryBlue.withOpacity(0.22),
                          blurRadius: 16,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _addRoom,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.textWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isSaving)
                              const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.textWhite,
                                ),
                              )
                            else
                              const Icon(
                                Icons.add_rounded,
                                size: 22,
                              ),
                            const SizedBox(width: 8),
                            Text(
                              _isSaving ? 'Saving...' : 'Add Room',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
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
          ),
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(
          icon,
          color: AppColors.primaryBlue,
          size: 21,
        ),
        filled: true,
        fillColor: const Color(0xFFF3FAFF),
        labelStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
        hintStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFDCE8F5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFDCE8F5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _bedButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isAdd,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isAdd
              ? AppColors.primaryBlue
              : AppColors.surface,
          shape: BoxShape.circle,
          border: isAdd
              ? null
              : Border.all(
            color: const Color(0xFFDCE8F5),
          ),
          boxShadow: [
            BoxShadow(
              color: isAdd
                  ? AppColors.primaryBlue.withOpacity(0.22)
                  : AppColors.primaryBlue.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 18,
          color: isAdd
              ? AppColors.textWhite
              : AppColors.textPrimary,
        ),
      ),
    );
  }
}