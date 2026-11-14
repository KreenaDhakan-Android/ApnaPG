
import 'package:flutter/material.dart';
import 'package:apna_pg/core/network/api_service.dart';

class ResidentRoomScreen extends StatefulWidget {
  const ResidentRoomScreen({super.key});

  @override
  State<ResidentRoomScreen> createState() => _ResidentRoomScreenState();
}

class _ResidentRoomScreenState extends State<ResidentRoomScreen> {
  static const Color primaryBlue = Color(0xFF06498E);
  static const Color darkBlue = Color(0xFF043F84);
  static const Color backgroundColor = Color(0xFFF5F9FF);
  static const Color textColor = Color(0xFF1E3A5F);
  static const Color secondaryTextColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  bool _isLoading = true;
  bool _isAssigned = false;

  String? _errorMessage;

  String _pgName = '';
  String _roomNumber = '';
  String _bedNumber = '';
  String _floorNumber = '';
  int _totalBeds = 0;

  List<dynamic> _beds = [];

  // Dynamic facilities from API
  List<(IconData, String)> _facilities = [];
  List<String> _customFacilities = [];

  // Predefined facility icons and names
  static const Map<String, (IconData, String)> _facilityOptions = {
    'wifi': (Icons.wifi_rounded, 'Wi-Fi'),
    'food': (Icons.restaurant_rounded, 'Food'),
    'laundry': (Icons.local_laundry_service_rounded, 'Laundry'),
    'parking': (Icons.local_parking_rounded, 'Parking'),
    'ac': (Icons.ac_unit_rounded, 'AC'),
    'cctv': (Icons.videocam_rounded, 'CCTV'),
    'housekeeping': (Icons.cleaning_services_rounded, 'Housekeeping'),
    'power_backup': (Icons.power_rounded, 'Power Backup'),
    'hot_water': (Icons.hot_tub_rounded, 'Hot Water'),
    'lift': (Icons.elevator_rounded, 'Lift'),
    'refrigerator': (Icons.kitchen_rounded, 'Refrigerator'),
    'washing_machine': (
    Icons.local_laundry_service_rounded,
    'Washing Machine',
    ),
    'water_24x7': (Icons.water_drop_rounded, '24x7 Water'),
    'security': (Icons.security_rounded, 'Security'),
  };

  @override
  void initState() {
    super.initState();
    _loadRoomDetails();
  }

  Future<void> _loadRoomDetails() async {
    try {
      final response = await ApiService.getMyRoomDetails();

      final data = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'])
          : response;

      final pg = data['pg'] is Map
          ? Map<String, dynamic>.from(data['pg'])
          : <String, dynamic>{};

      final room = data['room'] is Map
          ? Map<String, dynamic>.from(data['room'])
          : <String, dynamic>{};

      final assigned = data['assigned'] == true && room.isNotEmpty;

      // Read predefined facilities from API
      final rawFacilities = data['facilities'];

      final facilitiesMap = rawFacilities is Map
          ? Map<String, dynamic>.from(rawFacilities)
          : <String, dynamic>{};

      final selectedFacilities = <(IconData, String)>[];

      facilitiesMap.forEach((key, value) {
        final isSelected = value == true ||
            value == 1 ||
            value.toString().toLowerCase() == 'true' ||
            value.toString() == '1';

        if (isSelected && _facilityOptions.containsKey(key)) {
          selectedFacilities.add(_facilityOptions[key]!);
        }
      });

      // Read custom facilities from API
      final rawCustomFacilities = data['custom_facilities'];

      final selectedCustomFacilities = rawCustomFacilities is List
          ? rawCustomFacilities
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList()
          : <String>[];

      if (!mounted) return;

      setState(() {
        _isAssigned = assigned;

        _facilities = selectedFacilities;
        _customFacilities = selectedCustomFacilities;

        if (assigned) {
          _pgName = pg['pg_name']?.toString() ?? 'Not available';
          _roomNumber = room['room_number']?.toString() ?? 'Not available';
          _bedNumber =
              room['assigned_bed_number']?.toString() ?? 'Not available';
          _floorNumber =
              room['floor_number']?.toString() ?? 'Not available';

          _totalBeds =
              int.tryParse(room['total_beds']?.toString() ?? '0') ?? 0;

          _beds = data['beds'] is List ? data['beds'] : [];
        }

        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // SOFT FADE + SLIDE-UP ENTRANCE FOR EACH SECTION (VISUAL ONLY)
  Widget _animated({required int order, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (order * 90)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryBlue,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 45,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: textColor),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _loadRoomDetails();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isAssigned) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bed_outlined,
                color: primaryBlue,
                size: 55,
              ),
              SizedBox(height: 14),
              Text(
                'No Room Assigned Yet',
                style: TextStyle(
                  color: textColor,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Your room details will appear here once a room is assigned.',
                textAlign: TextAlign.center,
                style: TextStyle(color: secondaryTextColor),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5F9FF),
            Color(0xFFF8FAFC),
            Color(0xFFEAF3FF),
          ],
        ),
      ),
      child: Stack(
        children: [
          _buildDecorativeCircle(
            top: -70,
            right: -50,
            size: 200,
          ),
          _buildDecorativeCircle(
            top: 280,
            left: -100,
            size: 180,
          ),
          _buildDecorativeCircle(
            bottom: 90,
            right: -75,
            size: 150,
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _animated(order: 0, child: _buildTopBar(context)),
                  const SizedBox(height: 28),
                  _animated(order: 1, child: _buildWelcomeSection()),
                  const SizedBox(height: 24),
                  _animated(order: 2, child: _buildRoomCard()),
                  const SizedBox(height: 28),
                  _animated(
                    order: 3,
                    child: _buildSectionTitle(
                      'Room Information',
                      'Details about your allocated room',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _animated(order: 3, child: _buildRoomInformation()),
                  const SizedBox(height: 28),
                  _animated(
                    order: 4,
                    child: _buildSectionTitle(
                      'Room Facilities',
                      'Everything available in your room',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _animated(order: 4, child: _buildFacilitiesCard()),
                  const SizedBox(height: 28),
                  _animated(
                    order: 5,
                    child: _buildSectionTitle(
                      'Your Roommates',
                      'Residents sharing your room',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _animated(order: 5, child: _buildRoommatesCard()),
                  const SizedBox(height: 24),
                  _animated(order: 6, child: _buildHelpCard()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecorativeCircle({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                primaryBlue.withValues(alpha: 0.075),
                primaryBlue.withValues(alpha: 0.015),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primaryBlue, darkBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: primaryBlue.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.meeting_room_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Room',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Your personal space',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: primaryBlue.withValues(alpha: 0.07),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: primaryBlue,
            size: 23,
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [textColor, primaryBlue],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: const Text(
            'Your Space',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Here are your room details and facilities.',
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildRoomCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryBlue, darkBlue],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.30),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -42,
              child: Container(
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -50,
              child: Container(
                height: 110,
                width: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: const Icon(
                          Icons.bed_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFFB9F6CA),
                              size: 15,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Room Assigned',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Room $_roomNumber',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _pgName,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Divider(color: Colors.white.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _roomSummaryItem(
                        Icons.bedroom_parent_outlined,
                        'Bed Number',
                        'Bed $_bedNumber',
                      ),
                      const SizedBox(width: 24),
                      _roomSummaryItem(
                        Icons.people_outline_rounded,
                        'Room Capacity',
                        '$_totalBeds Beds',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roomSummaryItem(
      IconData icon,
      String label,
      String value,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: Colors.white.withValues(alpha: 0.85),
              size: 20,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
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

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 38,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primaryBlue, Color(0xFF5B9BE8)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoomInformation() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _informationRow(
            Icons.apartment_rounded,
            'PG Name',
            _pgName,
          ),
          _buildDivider(),
          _informationRow(
            Icons.meeting_room_outlined,
            'Room Number',
            _roomNumber,
          ),
          _buildDivider(),
          _informationRow(
            Icons.bed_outlined,
            'Bed Number',
            'Bed $_bedNumber',
          ),
          _buildDivider(),
          _informationRow(
            Icons.people_outline_rounded,
            'Room Capacity',
            '$_totalBeds Beds',
          ),
          _buildDivider(),
          _informationRow(
            Icons.stairs_rounded,
            'Floor',
            _floorNumber,
          ),
          _buildDivider(),
          _informationRow(
            Icons.check_circle_outline_rounded,
            'Room Status',
            'Assigned',
            valueColor: const Color(0xFF15803D),
          ),
        ],
      ),
    );
  }

  Widget _informationRow(
      IconData icon,
      String title,
      String value, {
        Color? valueColor,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF3FAFF), Color(0xFFE3F0FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: primaryBlue.withValues(alpha: 0.08),
              ),
            ),
            child: Icon(
              icon,
              color: primaryBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: secondaryTextColor,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? textColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: borderColor,
    );
  }

  Widget _buildFacilitiesCard() {
    final hasFacilities =
        _facilities.isNotEmpty || _customFacilities.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: !hasFacilities
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'No facilities have been added yet.',
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 13,
            ),
          ),
        ),
      )
          : Wrap(
        spacing: 12,
        runSpacing: 14,
        children: [
          ..._facilities.map((facility) {
            return _buildFacilityTile(
              facility.$1,
              facility.$2,
            );
          }),
          ..._customFacilities.map((facility) {
            return _buildFacilityTile(
              Icons.star_outline_rounded,
              facility,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFacilityTile(IconData icon, String title) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF3FAFF),
            Color(0xFFE9F3FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryBlue.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primaryBlue.withValues(alpha: 0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: primaryBlue,
              size: 24,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoommatesCard() {
    final occupiedBeds = _beds.where((bed) {
      if (bed is! Map) return false;

      final bedNumber = bed['bed_number']?.toString();
      final status = bed['status']?.toString().toLowerCase();

      return status == 'occupied' && bedNumber != _bedNumber;
    }).toList();

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: occupiedBeds.isEmpty
          ? const Text(
        'No other occupied beds in your room.',
        style: TextStyle(
          color: secondaryTextColor,
          fontSize: 13,
        ),
      )
          : Column(
        children: occupiedBeds.map((bed) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _roommateRow(
              'Occupied Bed',
              'Bed ${bed['bed_number']}',
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _roommateRow(String name, String bedNumber) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF5B9BE8), primaryBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFEAF3FF), Color(0xFFDCEBFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: primaryBlue,
              size: 26,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                bedNumber,
                style: const TextStyle(
                  color: secondaryTextColor,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF15803D).withValues(alpha: 0.18),
            ),
          ),
          child: const Text(
            'Occupied',
            style: TextStyle(
              color: Color(0xFF15803D),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHelpCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF3FF), Color(0xFFF3F8FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: primaryBlue.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primaryBlue.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: primaryBlue,
              size: 27,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need Help?',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Contact your PG owner if you have any room-related issues.',
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
