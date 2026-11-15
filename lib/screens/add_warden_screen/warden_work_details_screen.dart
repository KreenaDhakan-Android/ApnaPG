
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';

class WardenWorkDetailsScreen extends StatefulWidget {
  // Warden data received from WardenDocumentScreen
  final Map<String, dynamic> wardenData;

  // ID of the selected PG
  final int pgId;

  // Floors of the currently open PG (optional). The user can also add
  // their own floors on this screen.
  final List<String> floorOptions;

  const WardenWorkDetailsScreen({
    super.key,
    required this.wardenData,
    required this.pgId,
    this.floorOptions = const [],
  });

  @override
  State<WardenWorkDetailsScreen> createState() =>
      _WardenWorkDetailsScreenState();
}

class _WardenWorkDetailsScreenState extends State<WardenWorkDetailsScreen> {
  // ------------------------------------------------------------
  // STATE
  // ------------------------------------------------------------

  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _joiningDateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Floors added by the user or fetched from the selected PG.
  late List<String> _floors;

  final Set<String> _selectedFloors = {};

  // Whether the floors dropdown list is open.
  bool _floorsOpen = false;

  final List<String> _allDays = const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  // Monday to Saturday by default (Sunday off)
  final Set<String> _workingDays = {
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  };

  int? _salaryDay;
  TimeOfDay? _shiftStart;
  TimeOfDay? _shiftEnd;

  @override
  void initState() {
    super.initState();

    _floors = List<String>.from(widget.floorOptions);

    // Automatically fetch floors belonging to the selected PG.
    _loadFloors();
  }

  // ------------------------------------------------------------
  // LOAD FLOORS FROM SELECTED PG
  // ------------------------------------------------------------

  Future<void> _loadFloors() async {
    try {
      final response = await ApiService.getAllRooms(
        pgId: widget.pgId,
      );

      debugPrint('Warden PG ID: ${widget.pgId}');
      debugPrint('Rooms API Response: $response');

      dynamic roomsData = response['data'];

      // Handle data returned as a map containing a rooms list.
      if (roomsData is Map) {
        roomsData = roomsData['rooms'];
      }

      // Also handle a response where rooms is at the root level.
      if (roomsData is! List && response['rooms'] is List) {
        roomsData = response['rooms'];
      }

      if (roomsData is! List) {
        debugPrint('No room list found in the API response.');
        return;
      }

      final List<String> fetchedFloors = [];
      final Set<String> seenFloors = {};

      for (final room in roomsData) {
        if (room is! Map) continue;

        final String floor =
            room['floor_number']?.toString().trim() ?? '';

        if (floor.isNotEmpty && seenFloors.add(floor.toLowerCase())) {
          fetchedFloors.add(floor);
        }
      }

      if (!mounted) return;

      setState(() {
        for (final floor in fetchedFloors) {
          final bool alreadyExists = _floors.any(
                (existing) =>
            existing.toLowerCase() == floor.toLowerCase(),
          );

          if (!alreadyExists) {
            _floors.add(floor);
          }
        }
      });
    } catch (e) {
      debugPrint('Error loading warden floors: $e');
    }
  }

  // ------------------------------------------------------------
  // VALIDATION
  // ------------------------------------------------------------

  int get _salaryValue => int.tryParse(_salaryController.text.trim()) ?? 0;

  bool get _allFloorsSelected =>
      _floors.isNotEmpty && _selectedFloors.length == _floors.length;

  bool get _canSave =>
      _selectedFloors.isNotEmpty &&
          _salaryValue > 0 &&
          _salaryDay != null &&
          _shiftStart != null &&
          _shiftEnd != null &&
          _shiftEnd!.hour * 60 + _shiftEnd!.minute >
              _shiftStart!.hour * 60 + _shiftStart!.minute &&
          _workingDays.isNotEmpty;

  @override
  void dispose() {
    _salaryController.dispose();
    _joiningDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // HELPERS
  // ------------------------------------------------------------

  List<String> get _orderedSelectedFloors =>
      _floors.where((floor) => _selectedFloors.contains(floor)).toList();

  String get _floorLabel {
    if (_selectedFloors.isEmpty) return 'Not assigned';
    if (_allFloorsSelected) return 'All Floors';
    return _orderedSelectedFloors.join(', ');
  }

  List<String> get _orderedWorkingDays =>
      _allDays.where((day) => _workingDays.contains(day)).toList();

  // UI display format: 09:00 AM
  String _formatTime(TimeOfDay time) {
    final int hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final String minute = time.minute.toString().padLeft(2, '0');
    final String period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  // API format: 09:00:00 (24-hour format)
  String _formatApiTime(TimeOfDay time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute:00';
  }

  String _ordinal(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }

  ThemeData _pickerTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryBlue,
        onPrimary: AppColors.textWhite,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
      ),
    );
  }

  // ------------------------------------------------------------
  // FLOORS
  // ------------------------------------------------------------

  void _toggleFloor(String floor) {
    setState(() {
      if (_selectedFloors.contains(floor)) {
        _selectedFloors.remove(floor);
      } else {
        _selectedFloors.add(floor);
      }
    });
  }

  void _toggleAllFloors() {
    setState(() {
      if (_allFloorsSelected) {
        _selectedFloors.clear();
      } else {
        _selectedFloors
          ..clear()
          ..addAll(_floors);
      }
    });
  }

  // Opens the dialog to add a floor, then adds and selects it.
  Future<void> _showAddFloorDialog() async {
    final String? name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddFloorDialog(),
    );

    if (name == null || !mounted) return;

    _addFloor(name);
  }

  // Adds a floor typed by the user and selects it.
  void _addFloor(String floorName) {
    final String name = floorName.trim();

    if (name.isEmpty) return;

    setState(() {
      // Reuse the existing floor if the same name is already added.
      final String existing = _floors.firstWhere(
            (floor) => floor.toLowerCase() == name.toLowerCase(),
        orElse: () => '',
      );

      if (existing.isEmpty) {
        _floors.add(name);
        _selectedFloors.add(name);
      } else {
        _selectedFloors.add(existing);
      }
    });
  }

  void _removeFloor(String floor) {
    setState(() {
      _floors.remove(floor);
      _selectedFloors.remove(floor);
    });
  }

  // ------------------------------------------------------------
  // SHIFT
  // ------------------------------------------------------------

  Future<void> _pickTime({required bool isStart}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: (isStart ? _shiftStart : _shiftEnd) ??
          TimeOfDay.now(),
      builder: (context, child) {
        return Theme(data: _pickerTheme(context), child: child!);
      },
    );

    if (picked == null || !mounted) return;

    final int pickedMinutes = picked.hour * 60 + picked.minute;

    if (isStart) {
      if (_shiftEnd != null) {
        final int endMinutes =
            _shiftEnd!.hour * 60 + _shiftEnd!.minute;

        if (pickedMinutes >= endMinutes) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Start time must be earlier than end time.'),
            ),
          );
          return;
        }
      }

      setState(() {
        _shiftStart = picked;
      });
    } else {
      if (_shiftStart != null) {
        final int startMinutes =
            _shiftStart!.hour * 60 + _shiftStart!.minute;

        if (pickedMinutes <= startMinutes) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('End time must be later than start time.'),
            ),
          );
          return;
        }
      }

      setState(() {
        _shiftEnd = picked;
      });
    }
  }

  // ------------------------------------------------------------
  // JOINING DATE
  // ------------------------------------------------------------

  Future<void> _selectJoiningDate() async {
    final DateTime now = DateTime.now();

    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1),
      builder: (context, child) {
        return Theme(data: _pickerTheme(context), child: child!);
      },
    );

    if (selectedDate != null) {
      setState(() {
        _joiningDateController.text =
        '${selectedDate.day.toString().padLeft(2, '0')} / '
            '${selectedDate.month.toString().padLeft(2, '0')} / '
            '${selectedDate.year}';
      });
    }
  }

  // ------------------------------------------------------------
  // SALARY PAY DAY (DATE PICKER)
  // ------------------------------------------------------------

  Future<void> _selectSalaryDate() async {
    final DateTime now = DateTime.now();

    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      builder: (context, child) {
        return Theme(data: _pickerTheme(context), child: child!);
      },
    );

    if (selectedDate != null) {
      setState(() {
        // Only the day of the month is kept (paid every month).
        _salaryDay = selectedDate.day;
      });
    }
  }

  // ------------------------------------------------------------
  // SAVE
  // ------------------------------------------------------------

  void _saveWarden() {
    final Map<String, dynamic> result = {
      ...widget.wardenData,
      'floor': _floorLabel,
      'floors': _orderedSelectedFloors,
      'salary': _salaryValue,
      'salaryDay': _salaryDay,
      'shiftStart': _formatApiTime(_shiftStart!),
      'shiftEnd': _formatApiTime(_shiftEnd!),
      'workingDays': _orderedWorkingDays,
      'joiningDate': _joiningDateController.text.trim(),
      'notes': _notesController.text.trim(),
    };

    Navigator.pop(context, result);
  }

  // ------------------------------------------------------------
  // STEP INDICATOR
  // ------------------------------------------------------------

  Widget _buildStepIndicator() {
    Widget label(String text, TextAlign align) {
      return Expanded(
        child: Text(
          text,
          textAlign: align,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryBlue,
          ),
        ),
      );
    }

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        children: [
          Row(
            children: [
              _stepCircle(number: '1', isCompleted: true),
              Expanded(
                child: Container(height: 1.5, color: AppColors.primaryBlue),
              ),
              _stepCircle(number: '2', isCompleted: true),
              Expanded(
                child: Container(height: 1.5, color: AppColors.primaryBlue),
              ),
              _stepCircle(number: '3', isCompleted: false),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              label('Basic Info', TextAlign.left),
              label('Documents', TextAlign.center),
              label('Work Details', TextAlign.right),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepCircle({required String number, required bool isCompleted}) {
    return Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(
        color: AppColors.primaryBlue,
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
        style: const TextStyle(
          color: AppColors.textWhite,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SHARED WIDGETS
  // ------------------------------------------------------------

  Widget _fieldLabel({required String title, bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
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
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    Widget? suffixIcon,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      border: _border(AppColors.border, 1),
      enabledBorder: _border(AppColors.border, 1),
      focusedBorder: _border(AppColors.primaryBlue, 1.3),
    );
  }

  // Tappable field that looks like the resident dropdown / time fields
  Widget _selectField({
    required String hintText,
    required String? value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3FAFF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value ?? hintText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: value == null
                      ? AppColors.textLight
                      : AppColors.textPrimary,
                ),
              ),
            ),
            Icon(icon, size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  // Multi-select dropdown for the assigned floors, with an "Add Floor"
  // text button inside the dropdown itself.
  Widget _buildFloorsDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _selectField(
          hintText: 'Select floors',
          value: _selectedFloors.isEmpty ? null : _floorLabel,
          icon: _floorsOpen
              ? Icons.keyboard_arrow_up_rounded
              : Icons.keyboard_arrow_down_rounded,
          onTap: () {
            setState(() {
              _floorsOpen = !_floorsOpen;
            });
          },
        ),
        if (_floorsOpen)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF3FAFF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_floors.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    child: Text(
                      'No floors found',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        CheckboxListTile(
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: AppColors.primaryBlue,
                          value: _allFloorsSelected,
                          title: const Text(
                            'All Floors',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          onChanged: (_) => _toggleAllFloors(),
                        ),
                        ..._floors.map(
                              (floor) => CheckboxListTile(
                            dense: true,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: AppColors.primaryBlue,
                            value: _selectedFloors.contains(floor),
                            title: Text(
                              floor,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            secondary: IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              onPressed: () => _removeFloor(floor),
                            ),
                            onChanged: (_) => _toggleFloor(floor),
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 1, color: AppColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: TextButton.icon(
                    onPressed: _showAddFloorDialog,
                    icon: const Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: AppColors.primaryBlue,
                    ),
                    label: const Text(
                      'Add Floor',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _chip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    bool compact = false,
    VoidCallback? onDelete,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 14,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              const Icon(
                Icons.check_rounded,
                size: 15,
                color: AppColors.textWhite,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppColors.textWhite
                    : AppColors.textPrimary,
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDelete,
                child: Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: isSelected
                      ? AppColors.textWhite
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
          ),
        ),
        title: const Text(
          'Add Warden',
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
                    // ------------------------------------------
                    // FLOORS
                    // ------------------------------------------
                    _sectionTitle(
                      'Work Details',
                      'Set the floors, salary and shift for this warden.',
                    ),
                    const SizedBox(height: 22),
                    _fieldLabel(title: 'Assigned Floors'),
                    _buildFloorsDropdown(),
                    const SizedBox(height: 24),

                    // ------------------------------------------
                    // SALARY
                    // ------------------------------------------
                    _fieldLabel(title: 'Monthly Salary'),
                    SizedBox(
                      height: 46,
                      child: TextField(
                        controller: _salaryController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(7),
                        ],
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        decoration: _inputDecoration(
                          hintText: 'Enter monthly salary',
                          prefixText: '₹ ',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel(title: 'Salary Pay Day'),
                    _selectField(
                      hintText: 'Select pay day',
                      value: _salaryDay == null
                          ? null
                          : '${_ordinal(_salaryDay!)} of every month',
                      icon: Icons.calendar_today_outlined,
                      onTap: _selectSalaryDate,
                    ),
                    const SizedBox(height: 24),

                    // ------------------------------------------
                    // SHIFT
                    // ------------------------------------------
                    _fieldLabel(title: 'Shift Timing'),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(bottom: 6),
                                child: Text(
                                  'Start Time',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              _selectField(
                                hintText: 'HH:MM',
                                value: _shiftStart == null
                                    ? null
                                    : _formatTime(_shiftStart!),
                                icon: Icons.access_time_rounded,
                                onTap: () => _pickTime(isStart: true),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(bottom: 6),
                                child: Text(
                                  'End Time',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              _selectField(
                                hintText: 'HH:MM',
                                value: _shiftEnd == null
                                    ? null
                                    : _formatTime(_shiftEnd!),
                                icon: Icons.access_time_rounded,
                                onTap: () => _pickTime(isStart: false),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ------------------------------------------
                    // WORKING DAYS
                    // ------------------------------------------
                    _fieldLabel(title: 'Working Days'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _allDays.map((day) {
                        return _chip(
                          label: day,
                          compact: true,
                          isSelected: _workingDays.contains(day),
                          onTap: () {
                            setState(() {
                              if (_workingDays.contains(day)) {
                                _workingDays.remove(day);
                              } else {
                                _workingDays.add(day);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // ------------------------------------------
                    // JOINING DATE
                    // ------------------------------------------
                    _fieldLabel(title: 'Joining Date', required: false),
                    SizedBox(
                      height: 46,
                      child: TextField(
                        controller: _joiningDateController,
                        readOnly: true,
                        onTap: _selectJoiningDate,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        decoration: _inputDecoration(
                          hintText: 'DD / MM / YYYY',
                          suffixIcon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 17,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ------------------------------------------
                    // NOTES
                    // ------------------------------------------
                    _fieldLabel(title: 'Notes', required: false),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDecoration(
                        hintText: 'Any other details (optional)',
                      ),
                    ),
                    const SizedBox(height: 22),

                    // ------------------------------------------
                    // SAVE BUTTON
                    // ------------------------------------------
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: _canSave ? _saveWarden : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          disabledBackgroundColor: AppColors.border,
                          foregroundColor: AppColors.textWhite,
                          disabledForegroundColor: AppColors.textSecondary,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: const Text(
                          'Save Warden',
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

// ------------------------------------------------------------
// ADD FLOOR DIALOG
// ------------------------------------------------------------

class _AddFloorDialog extends StatefulWidget {
  const _AddFloorDialog();

  @override
  State<_AddFloorDialog> createState() => _AddFloorDialogState();
}

class _AddFloorDialogState extends State<_AddFloorDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();

    if (name.isEmpty) return;

    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      title: const Text(
        'Add Floor',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      content: SizedBox(
        height: 46,
        child: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (_) => _submit(),
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Enter floor (e.g. Ground Floor)',
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.textLight,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: const Color(0xFFF3FAFF),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.primaryBlue,
                width: 1.3,
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: AppColors.textWhite,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
          child: const Text(
            'Add',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
