import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/dashboard_screen/dashboard_screen.dart';
import 'package:apna_pg/core/network/api_service.dart';

class PGConfigurationScreen extends StatefulWidget {
  // PG setup data
  final String pgName;
  final String address;
  final String state;
  final String city;
  final String pinCode;
  final String contactNumber;

  // PG images
  final List<String>? pgImages;
  final String? coverPhoto;

  // Edit mode
  final int? pgId;
  final bool isEditMode;

  // Existing PG configuration data
  final String? totalRooms;
  final String? totalBeds;

  final String? pgType;
  final String? foodType;

  final bool? singleRoom;
  final bool? doubleRoom;
  final bool? tripleRoom;
  final bool? fourPlusRoom;

  final bool? wifi;
  final bool? food;
  final bool? laundry;
  final bool? parking;
  final bool? ac;
  final bool? cctv;
  final bool? housekeeping;
  final bool? powerBackup;
  final bool? hotWater;
  final bool? lift;
  final bool? refrigerator;
  final bool? washingMachine;
  final bool? water24x7;
  final bool? security;

  // Custom facilities
  final List<String>? customFacilities;

  final String? students;
  final String? wardens;

  const PGConfigurationScreen({
    super.key,
    required this.pgName,
    required this.address,
    required this.state,
    required this.city,
    required this.pinCode,
    required this.contactNumber,
    this.pgImages,
    this.coverPhoto,
    this.pgId,
    this.isEditMode = false,
    this.totalRooms,
    this.totalBeds,
    this.pgType,
    this.foodType,
    this.singleRoom,
    this.doubleRoom,
    this.tripleRoom,
    this.fourPlusRoom,
    this.wifi,
    this.food,
    this.laundry,
    this.parking,
    this.ac,
    this.cctv,
    this.housekeeping,
    this.powerBackup,
    this.hotWater,
    this.lift,
    this.refrigerator,
    this.washingMachine,
    this.water24x7,
    this.security,
    this.customFacilities,
    this.students,
    this.wardens,
  });

  @override
  State<PGConfigurationScreen> createState() =>
      _PGConfigurationScreenState();
}

class _PGConfigurationScreenState extends State<PGConfigurationScreen> {
  // ApnaPG theme
  static const Color _screenBackground = Color(0xFFF5F9FF);
  static const Color _primaryLight = Color(0xFFEAF3FF);
  static const Color _fieldBackground = Color(0xFFF3FAFF);

  // Loading state
  bool _isCreating = false;

  // Controllers
  final TextEditingController totalRoomsController =
  TextEditingController();

  final TextEditingController totalBedsController =
  TextEditingController();

  final TextEditingController customFacilityController =
  TextEditingController();

  // PG type
  String selectedPGType = 'Boys PG';
  String selectedFoodType = 'No Food';

  // Room types
  bool singleRoom = false;
  bool doubleRoom = false;
  bool tripleRoom = false;
  bool fourPlusRoom = false;

  // Facilities
  bool wifi = false;
  bool food = false;
  bool laundry = false;
  bool parking = false;
  bool ac = false;
  bool cctv = false;
  bool housekeeping = false;
  bool powerBackup = false;
  bool hotWater = false;
  bool lift = false;
  bool refrigerator = false;
  bool washingMachine = false;
  bool water24x7 = false;
  bool security = false;

  // Custom facilities
  List<String> customFacilities = [];
  final Set<String> selectedCustomFacilities = {};

  // Initialize edit data
  @override
  void initState() {
    super.initState();

    customFacilities = List<String>.from(
      widget.customFacilities ?? [],
    );

    // Existing custom facilities are selected by default.
    selectedCustomFacilities.addAll(customFacilities);

    if (widget.isEditMode) {
      totalRoomsController.text = widget.totalRooms ?? '';
      totalBedsController.text = widget.totalBeds ?? '';

      selectedPGType = widget.pgType ?? 'Boys PG';
      selectedFoodType = widget.foodType ?? 'No Food';

      singleRoom = widget.singleRoom ?? false;
      doubleRoom = widget.doubleRoom ?? false;
      tripleRoom = widget.tripleRoom ?? false;
      fourPlusRoom = widget.fourPlusRoom ?? false;

      wifi = widget.wifi ?? false;
      food = widget.food ?? false;
      laundry = widget.laundry ?? false;
      parking = widget.parking ?? false;
      ac = widget.ac ?? false;
      cctv = widget.cctv ?? false;
      housekeeping = widget.housekeeping ?? false;
      powerBackup = widget.powerBackup ?? false;
      hotWater = widget.hotWater ?? false;
      lift = widget.lift ?? false;
      refrigerator = widget.refrigerator ?? false;
      washingMachine = widget.washingMachine ?? false;
      water24x7 = widget.water24x7 ?? false;
      security = widget.security ?? false;
    }
  }

  @override
  void dispose() {
    totalRoomsController.dispose();
    totalBedsController.dispose();
    customFacilityController.dispose();
    super.dispose();
  }

  // Add custom facility
  void _addCustomFacility() {
    final facility = customFacilityController.text.trim();

    if (facility.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a facility name'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final alreadyExists = customFacilities.any(
          (item) => item.toLowerCase() == facility.toLowerCase(),
    );

    if (alreadyExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This facility has already been added'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      customFacilities.add(facility);

      // Automatically select the newly added facility.
      selectedCustomFacilities.add(facility);

      customFacilityController.clear();
    });

    FocusScope.of(context).unfocus();
  }

  // Remove custom facility
  void _removeCustomFacility(String facility) {
    setState(() {
      customFacilities.remove(facility);
      selectedCustomFacilities.remove(facility);
    });
  }

  // Toggle custom facility
  void _toggleCustomFacility(String facility, bool? value) {
    setState(() {
      if (value ?? false) {
        selectedCustomFacilities.add(facility);
      } else {
        selectedCustomFacilities.remove(facility);
      }
    });
  }

  // Increment rooms or beds
  void _incrementValue(TextEditingController controller) {
    final currentValue = int.tryParse(controller.text.trim()) ?? 0;

    setState(() {
      controller.text = (currentValue + 1).toString();
    });
  }

  // Decrement rooms or beds
  void _decrementValue(TextEditingController controller) {
    final currentValue = int.tryParse(controller.text.trim()) ?? 0;

    setState(() {
      controller.text =
          (currentValue > 0 ? currentValue - 1 : 0).toString();
    });
  }

  // Create or update PG
  Future<void> _createPG() async {
    if (_isCreating) return;

    // Validate total rooms
    final totalRooms = int.tryParse(
      totalRoomsController.text.trim(),
    );

    if (totalRooms == null || totalRooms <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid total rooms'),
        ),
      );
      return;
    }

    // Validate total beds
    final totalBeds = int.tryParse(
      totalBedsController.text.trim(),
    );

    if (totalBeds == null || totalBeds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid total beds'),
        ),
      );
      return;
    }

    final Map<String, dynamic> pgData = {
      'pgName': widget.pgName,
      'address': widget.address,
      'state': widget.state,
      'city': widget.city,
      'pinCode': widget.pinCode,
      'contactNumber': widget.contactNumber,

      // PG images and cover photo
      'pgImages': List<String>.from(widget.pgImages ?? []),
      'coverPhoto': (widget.pgImages?.isNotEmpty ?? false)
          ? widget.pgImages!.first
          : (widget.coverPhoto ?? ''),

      'totalRooms': totalRooms.toString(),
      'totalBeds': totalBeds.toString(),

      'pgType': selectedPGType,
      'foodType': selectedFoodType,

      'singleRoom': singleRoom,
      'doubleRoom': doubleRoom,
      'tripleRoom': tripleRoom,
      'fourPlusRoom': fourPlusRoom,

      'wifi': wifi,
      'food': food,
      'laundry': laundry,
      'parking': parking,
      'ac': ac,
      'cctv': cctv,
      'housekeeping': housekeeping,
      'powerBackup': powerBackup,
      'hotWater': hotWater,
      'lift': lift,
      'refrigerator': refrigerator,
      'washingMachine': washingMachine,
      'water24x7': water24x7,
      'security': security,

      // Custom facilities
      'customFacilities': List<String>.from(customFacilities),
      'selectedCustomFacilities':
      List<String>.from(selectedCustomFacilities),

      // Preserve existing values when editing
      'students': widget.isEditMode ? (widget.students ?? '0') : '0',
      'wardens': widget.isEditMode ? (widget.wardens ?? '0') : '0',
    };

    setState(() {
      _isCreating = true;
    });

    try {
      // Common configuration data
      final roomTypes = {
        'single': singleRoom,
        'double': doubleRoom,
        'triple': tripleRoom,
        'four_plus': fourPlusRoom,
      };

      final facilities = {
        'wifi': wifi,
        'food': food,
        'laundry': laundry,
        'parking': parking,
        'ac': ac,
        'cctv': cctv,
        'housekeeping': housekeeping,
        'power_backup': powerBackup,
        'hot_water': hotWater,
        'lift': lift,
        'refrigerator': refrigerator,
        'washing_machine': washingMachine,
        'water_24x7': water24x7,
        'security': security,
      };

      // Edit mode: update existing PG configuration
      if (widget.isEditMode) {
        if (widget.pgId == null || widget.pgId! <= 0) {
          throw Exception('Invalid PG ID. Please select a PG again.');
        }

        await ApiService.savePGConfiguration(
          pgId: widget.pgId!,
          totalRooms: totalRooms,
          totalBeds: totalBeds,
          pgType: selectedPGType,
          foodType: selectedFoodType,
          roomTypes: roomTypes,
          facilities: facilities,
          customFacilities: selectedCustomFacilities.toList(),
        );

        pgData['pgId'] = widget.pgId;
        pgData['pg_id'] = widget.pgId;
        pgData['id'] = widget.pgId;

        if (!mounted) return;

        Navigator.pop(context, pgData);
        return;
      }

      // Create mode: Step 1 - Save PG details
      final pgResponse = await ApiService.addPG(
        pgName: widget.pgName,
        address: widget.address,
        state: widget.state,
        city: widget.city,
        pinCode: widget.pinCode,
        contactNumber: widget.contactNumber,
        coverPhoto: pgData['coverPhoto'],
      );

      final responseData = pgResponse['data'];

      if (responseData is! Map) {
        throw Exception('Invalid PG response from server');
      }

      final pgId = int.tryParse(
        responseData['pg_id'].toString(),
      );

      if (pgId == null) {
        throw Exception('PG ID was not returned by server');
      }

      // Create mode: Step 2 - Save PG configuration
      await ApiService.savePGConfiguration(
        pgId: pgId,
        totalRooms: totalRooms,
        totalBeds: totalBeds,
        pgType: selectedPGType,
        foodType: selectedFoodType,
        roomTypes: roomTypes,
        facilities: facilities,
        customFacilities: selectedCustomFacilities.toList(),
      );

      // Add database PG ID to local data
      pgData['pgId'] = pgId;
      pgData['pg_id'] = pgId;
      pgData['id'] = pgId;

      if (!mounted) return;

      // Step 3 - Navigate to dashboard
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardScreen(
            pgData: pgData,
          ),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  // Input decoration
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primaryBlue,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: const TextStyle(
        color: AppColors.textLight,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: AppColors.primaryBlue,
        size: 21,
      ),
      filled: true,
      fillColor: _fieldBackground,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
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
    );
  }

  // Section heading
  Widget _sectionHeading({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryBlue.withOpacity(0.20),
                  AppColors.primaryBlue.withOpacity(0.07),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryBlue,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkTextBlue,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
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

  // Section card
  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.border.withOpacity(0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.09),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  // Stepper button (+ / -)
  Widget _stepButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    required bool filled,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: filled ? AppColors.primaryBlue : _primaryLight,
        borderRadius: BorderRadius.circular(13),
        boxShadow: filled
            ? [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ]
            : null,
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: filled ? AppColors.white : AppColors.primaryBlue,
        ),
        tooltip: tooltip,
      ),
    );
  }

  // Room type card
  Widget _roomTypeCard({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
    required IconData icon,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: value ? _primaryLight : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value
              ? AppColors.primaryBlue.withOpacity(0.55)
              : AppColors.border,
        ),
        boxShadow: value
            ? [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ]
            : null,
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primaryBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 3,
        ),
        secondary: Icon(
          icon,
          size: 24,
          color: value
              ? AppColors.primaryBlue
              : AppColors.textSecondary,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.darkTextBlue,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  // Facility card
  Widget _facilityCard({
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: value ? _primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: value
                ? AppColors.primaryBlue.withOpacity(0.5)
                : AppColors.border,
          ),
          boxShadow: value
              ? [
            BoxShadow(
              color: AppColors.primaryBlue.withOpacity(0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              onChanged(!value);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 11,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: value,
                      onChanged: onChanged,
                      activeColor: AppColors.primaryBlue,
                      materialTapTargetSize:
                      MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.visible,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextBlue,
                        height: 1.25,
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

  // Custom facility card
  // Displays in the same grid as the predefined facility checkboxes.
  Widget _customFacilityCard(String facility) {
    final isSelected = selectedCustomFacilities.contains(facility);

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isSelected ? _primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryBlue.withOpacity(0.5)
                : AppColors.border,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: AppColors.primaryBlue.withOpacity(0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 5,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (value) {
                      _toggleCustomFacility(facility, value);
                    },
                    activeColor: AppColors.primaryBlue,
                    materialTapTargetSize:
                    MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      _toggleCustomFacility(facility, !isSelected);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        facility,
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkTextBlue,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeCustomFacility(facility),
                  tooltip: 'Remove facility',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 26,
                    minHeight: 30,
                  ),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Build custom facilities in the same two-column grid
  List<Widget> _buildCustomFacilityRows() {
    final List<Widget> rows = [];

    for (int i = 0; i < customFacilities.length; i += 2) {
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _customFacilityCard(customFacilities[i]),
            const SizedBox(width: 9),
            if (i + 1 < customFacilities.length)
              _customFacilityCard(customFacilities[i + 1])
            else
              const Spacer(),
          ],
        ),
      );
    }

    return rows;
  }

  // Build
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _screenBackground,
      body: Stack(
        children: [
          // ApnaPG light blue gradient background
          Container(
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
          ),

          // Subtle background decoration
          Positioned(
            top: -90,
            right: -80,
            child: Container(
              height: 230,
              width: 230,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            top: 350,
            left: -145,
            child: Container(
              height: 210,
              width: 210,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.045),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        height: 47,
                        width: 47,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color:
                              AppColors.primaryBlue.withOpacity(0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.apartment_rounded,
                          color: AppColors.primaryBlue,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ApnaPG',
                              style: TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.isEditMode
                                  ? 'Update your property'
                                  : 'Property configuration',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color:
                          AppColors.primaryBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color:
                            AppColors.primaryBlue.withOpacity(0.18),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              color: AppColors.primaryBlue,
                              size: 15,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Configure',
                              style: TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 27),

                  // Page title
                  Text(
                    widget.isEditMode
                        ? 'Edit PG Configuration'
                        : 'Configure Your PG',
                    style: const TextStyle(
                      color: AppColors.darkTextBlue,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    widget.isEditMode
                        ? 'Update your rooms, amenities and property preferences.'
                        : 'Personalize your property with room details, food options and facilities.',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Property type
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeading(
                          title: 'Property Type',
                          subtitle: 'Choose who can stay at your PG',
                          icon: Icons.home_work_outlined,
                        ),
                        DropdownButtonFormField<String>(
                          value: selectedPGType,
                          isExpanded: true,
                          borderRadius: BorderRadius.circular(16),
                          decoration: _inputDecoration(
                            label: 'PG Type',
                            icon: Icons.apartment_rounded,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Boys PG',
                              child: Text('Boys PG'),
                            ),
                            DropdownMenuItem(
                              value: 'Girls PG',
                              child: Text('Girls PG'),
                            ),
                            DropdownMenuItem(
                              value: 'Co-living PG',
                              child: Text('Co-living PG'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                selectedPGType = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 17),

                  // Rooms and beds
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeading(
                          title: 'Rooms & Beds',
                          subtitle: 'Enter your property capacity',
                          icon: Icons.bed_outlined,
                        ),

                        // Total rooms
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: totalRoomsController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.darkTextBlue,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Total Rooms',
                                  hintText:
                                  'Enter total number of rooms',
                                  icon: Icons.meeting_room_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _stepButton(
                              icon: Icons.remove,
                              onPressed: () {
                                _decrementValue(totalRoomsController);
                              },
                              tooltip: 'Remove room',
                              filled: false,
                            ),
                            const SizedBox(width: 6),
                            _stepButton(
                              icon: Icons.add,
                              onPressed: () {
                                _incrementValue(totalRoomsController);
                              },
                              tooltip: 'Add room',
                              filled: true,
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        // Total beds
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: totalBedsController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.darkTextBlue,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Total Beds',
                                  hintText:
                                  'Enter total number of beds',
                                  icon: Icons.bed_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _stepButton(
                              icon: Icons.remove,
                              onPressed: () {
                                _decrementValue(totalBedsController);
                              },
                              tooltip: 'Remove bed',
                              filled: false,
                            ),
                            const SizedBox(width: 6),
                            _stepButton(
                              icon: Icons.add,
                              onPressed: () {
                                _incrementValue(totalBedsController);
                              },
                              tooltip: 'Add bed',
                              filled: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 17),

                  // Room types
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeading(
                          title: 'Room Types',
                          subtitle:
                          'Select the room arrangements available',
                          icon: Icons.door_sliding_outlined,
                        ),
                        _roomTypeCard(
                          title: 'Single Room',
                          subtitle: '1 bed in a room',
                          icon: Icons.person_outline_rounded,
                          value: singleRoom,
                          onChanged: (value) {
                            setState(() {
                              singleRoom = value ?? false;
                            });
                          },
                        ),
                        _roomTypeCard(
                          title: 'Double Room',
                          subtitle: '2 beds in a room',
                          icon: Icons.people_outline_rounded,
                          value: doubleRoom,
                          onChanged: (value) {
                            setState(() {
                              doubleRoom = value ?? false;
                            });
                          },
                        ),
                        _roomTypeCard(
                          title: 'Triple Room',
                          subtitle: '3 beds in a room',
                          icon: Icons.groups_outlined,
                          value: tripleRoom,
                          onChanged: (value) {
                            setState(() {
                              tripleRoom = value ?? false;
                            });
                          },
                        ),
                        _roomTypeCard(
                          title: '4+ Beds Room',
                          subtitle: 'Four or more beds in a room',
                          icon: Icons.bedroom_parent_outlined,
                          value: fourPlusRoom,
                          onChanged: (value) {
                            setState(() {
                              fourPlusRoom = value ?? false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 17),

                  // Food options
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeading(
                          title: 'Food Options',
                          subtitle: 'Choose your standard meal plan',
                          icon: Icons.restaurant_menu_rounded,
                        ),
                        DropdownButtonFormField<String>(
                          value: selectedFoodType,
                          isExpanded: true,
                          borderRadius: BorderRadius.circular(16),
                          decoration: _inputDecoration(
                            label: 'Food Type',
                            icon: Icons.restaurant_outlined,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'No Food',
                              child: Text('No Food'),
                            ),
                            DropdownMenuItem(
                              value: 'Breakfast',
                              child: Text('Breakfast'),
                            ),
                            DropdownMenuItem(
                              value: 'Breakfast + Dinner',
                              child: Text('Breakfast + Dinner'),
                            ),
                            DropdownMenuItem(
                              value: 'All Meals',
                              child: Text('All Meals'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                selectedFoodType = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _fieldBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color:
                              AppColors.primaryBlue.withOpacity(0.12),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.primaryBlue,
                              ),
                              SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'You can also mark food as an available '
                                      'facility below.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 17),

                  // Facilities
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeading(
                          title: 'Facilities',
                          subtitle:
                          'Select all amenities available at your PG',
                          icon: Icons.checklist_rounded,
                        ),

                        // Add custom facility
                        // New facilities appear in the checkbox grid below.
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: customFacilityController,
                                textCapitalization:
                                TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _addCustomFacility(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.darkTextBlue,
                                ),
                                decoration: _inputDecoration(
                                  label: 'Add a facility',
                                  hintText:
                                  'e.g. Gym, Library, Garden',
                                  icon: Icons.add_home_work_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              height: 55,
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: IconButton(
                                onPressed: _addCustomFacility,
                                tooltip: 'Add facility',
                                icon: const Icon(
                                  Icons.add_rounded,
                                  color: AppColors.white,
                                  size: 25,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Predefined facilities
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _facilityCard(
                              title: 'Wi-Fi',
                              value: wifi,
                              onChanged: (value) {
                                setState(() {
                                  wifi = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(width: 9),
                            _facilityCard(
                              title: 'Food',
                              value: food,
                              onChanged: (value) {
                                setState(() {
                                  food = value ?? false;
                                });
                              },
                            ),
                          ],
                        ),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _facilityCard(
                              title: 'Laundry',
                              value: laundry,
                              onChanged: (value) {
                                setState(() {
                                  laundry = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(width: 9),
                            _facilityCard(
                              title: 'Parking',
                              value: parking,
                              onChanged: (value) {
                                setState(() {
                                  parking = value ?? false;
                                });
                              },
                            ),
                          ],
                        ),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _facilityCard(
                              title: 'AC',
                              value: ac,
                              onChanged: (value) {
                                setState(() {
                                  ac = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(width: 9),
                            _facilityCard(
                              title: 'CCTV',
                              value: cctv,
                              onChanged: (value) {
                                setState(() {
                                  cctv = value ?? false;
                                });
                              },
                            ),
                          ],
                        ),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _facilityCard(
                              title: 'Housekeeping',
                              value: housekeeping,
                              onChanged: (value) {
                                setState(() {
                                  housekeeping = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(width: 9),
                            _facilityCard(
                              title: 'Power Backup',
                              value: powerBackup,
                              onChanged: (value) {
                                setState(() {
                                  powerBackup = value ?? false;
                                });
                              },
                            ),
                          ],
                        ),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _facilityCard(
                              title: 'Hot Water',
                              value: hotWater,
                              onChanged: (value) {
                                setState(() {
                                  hotWater = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(width: 9),
                            _facilityCard(
                              title: 'Lift',
                              value: lift,
                              onChanged: (value) {
                                setState(() {
                                  lift = value ?? false;
                                });
                              },
                            ),
                          ],
                        ),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _facilityCard(
                              title: 'Refrigerator',
                              value: refrigerator,
                              onChanged: (value) {
                                setState(() {
                                  refrigerator = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(width: 9),
                            _facilityCard(
                              title: 'Washing Machine',
                              value: washingMachine,
                              onChanged: (value) {
                                setState(() {
                                  washingMachine = value ?? false;
                                });
                              },
                            ),
                          ],
                        ),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _facilityCard(
                              title: '24x7 Water',
                              value: water24x7,
                              onChanged: (value) {
                                setState(() {
                                  water24x7 = value ?? false;
                                });
                              },
                            ),
                            const SizedBox(width: 9),
                            _facilityCard(
                              title: 'Security',
                              value: security,
                              onChanged: (value) {
                                setState(() {
                                  security = value ?? false;
                                });
                              },
                            ),
                          ],
                        ),

                        // Custom facilities appear in the same grid
                        if (customFacilities.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          ..._buildCustomFacilityRows(),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Create / save button
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color:
                          AppColors.primaryBlue.withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isCreating ? null : _createPG,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shadowColor:
                          AppColors.primaryBlue.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isCreating)
                              const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            else ...[
                              if (!widget.isEditMode) ...[
                                const Icon(
                                  Icons.add_home_work_rounded,
                                  size: 21,
                                ),
                                const SizedBox(width: 10),
                              ],
                              Text(
                                widget.isEditMode
                                    ? 'Save Changes'
                                    : 'Create PG',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                widget.isEditMode
                                    ? Icons.check_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 19,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Footer
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            widget.isEditMode
                                ? 'Review your changes before saving.'
                                : 'Review your configuration before creating your PG.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary
                                  .withOpacity(0.9),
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
        ],
      ),
    );
  }
}