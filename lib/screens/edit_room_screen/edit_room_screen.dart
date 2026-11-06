
import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/data/room_store.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/services/room_data_service.dart';

class EditRoomScreen extends StatefulWidget {
  final Map<String, dynamic> room;

  const EditRoomScreen({
    super.key,
    required this.room,
  });

  @override
  State<EditRoomScreen> createState() => _EditRoomScreenState();
}

class _EditRoomScreenState extends State<EditRoomScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _roomNumberController;
  late TextEditingController _floorController;

  late String _selectedRoomType;
  late int _selectedBeds;

  bool _isSaving = false;

  final List<String> _roomTypes = [
    'Single Sharing',
    'Double Sharing',
    'Triple Sharing',
    'Four+ Sharing',
  ];

  @override
  void initState() {
    super.initState();

    _roomNumberController = TextEditingController(
      text: '${widget.room['roomNumber'] ?? ''}',
    );

    _floorController = TextEditingController(
      text: '${widget.room['floor'] ?? ''}',
    );

    _selectedRoomType =
    '${widget.room['type'] ?? 'Double Sharing'}';

    _selectedBeds =
        int.tryParse('${widget.room['beds']}') ?? 2;
  }

  @override
  void dispose() {
    _roomNumberController.dispose();
    _floorController.dispose();
    super.dispose();
  }

  void _updateRoomType(String type) {
    setState(() {
      _selectedRoomType = type;

      switch (type) {
        case 'Single Sharing':
          _selectedBeds = 1;
          break;
        case 'Double Sharing':
          _selectedBeds = 2;
          break;
        case 'Triple Sharing':
          _selectedBeds = 3;
          break;
        case 'Four+ Sharing':
          if (_selectedBeds < 4) {
            _selectedBeds = 4;
          }
          break;
      }
    });
  }

  String _getRoomTypeForApi() {
    switch (_selectedRoomType) {
      case 'Single Sharing':
        return 'single';
      case 'Double Sharing':
        return 'double';
      case 'Triple Sharing':
        return 'triple';
      case 'Four+ Sharing':
        return 'four_plus';
      default:
        return 'double';
    }
  }

  Future<void> _updateRoom() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final int? roomId =
    int.tryParse('${widget.room['roomId']}');

    final int? pgId =
    int.tryParse('${widget.room['pgId']}');

    if (roomId == null || pgId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid room information'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final data = await ApiService.updateRoom(
        roomId: roomId,
        pgId: pgId,
        roomNumber: _roomNumberController.text.trim(),
        floorNumber: _floorController.text.trim(),
        roomType: _getRoomTypeForApi(),
        totalBeds: _selectedBeds,
      );

      final updatedRoom = <String, dynamic>{
        ...widget.room,
        'roomId': data['room_id'],
        'pgId': data['pg_id'],
        'roomNumber': data['room_number'],
        'floor': data['floor_number'] ?? 'Ground Floor',
        'type': _selectedRoomType,
        'beds': data['total_beds'],
      };

      final occupiedBeds = updatedRoom['occupiedBeds'] is List
          ? (updatedRoom['occupiedBeds'] as List)
          : <dynamic>[];

      updatedRoom['occupied'] = occupiedBeds.length;
      updatedRoom['status'] =
      occupiedBeds.length >= _selectedBeds
          ? 'Full'
          : 'Available';

      // Update RoomStore
      RoomStore.rooms.removeWhere((room) {
        return '${room['roomId']}' == '$roomId' &&
            '${room['pgId']}' == '$pgId';
      });

      RoomStore.rooms.add(updatedRoom);

      // Update RoomDataService
      RoomDataService.rooms.removeWhere((room) {
        return '${room['roomId']}' == '$roomId' &&
            '${room['pgId']}' == '$pgId';
      });

      RoomDataService.rooms.add(updatedRoom);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Room updated successfully'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, updatedRoom);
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

  Widget _textField({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF3FAFF),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primaryBlue,
                width: 1.5,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _bedButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF3FF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Edit Room',
          style: TextStyle(
            color: AppColors.textWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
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
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(
                          alpha: 0.07,
                        ),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Room Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      _textField(
                        label: 'Room Number',
                        controller: _roomNumberController,
                        hint: 'Enter room number',
                      ),

                      const SizedBox(height: 18),

                      _textField(
                        label: 'Floor Number',
                        controller: _floorController,
                        hint: 'Enter floor number',
                      ),

                      const SizedBox(height: 22),

                      const Text(
                        'Room Type',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: _roomTypes.map((type) {
                          final isSelected =
                              _selectedRoomType == type;

                          return ChoiceChip(
                            label: Text(type),
                            selected: isSelected,
                            onSelected: (_) {
                              _updateRoomType(type);
                            },
                            selectedColor:
                            AppColors.primaryBlue,
                            backgroundColor:
                            const Color(0xFFF3FAFF),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? AppColors.textWhite
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.primaryBlue
                                  : AppColors.border,
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 22),

                      const Text(
                        'Total Beds',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          _bedButton(
                            icon: Icons.remove,
                            onTap: () {
                              final minimumBeds =
                              _selectedRoomType ==
                                  'Four+ Sharing'
                                  ? 4
                                  : 1;

                              if (_selectedBeds > minimumBeds) {
                                setState(() {
                                  _selectedBeds--;
                                });
                              }
                            },
                          ),

                          const SizedBox(width: 20),

                          Text(
                            '$_selectedBeds',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue,
                            ),
                          ),

                          const SizedBox(width: 20),

                          _bedButton(
                            icon: Icons.add,
                            onTap: () {
                              if (_selectedBeds < 10) {
                                setState(() {
                                  _selectedBeds++;
                                });
                              }
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'You can add up to 10 beds per room.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _updateRoom,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.textWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text(
                      'Update Room',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
