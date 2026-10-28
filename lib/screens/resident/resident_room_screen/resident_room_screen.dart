
import 'package:flutter/material.dart';

class ResidentRoomScreen extends StatelessWidget {
  const ResidentRoomScreen({super.key});

  static const Color primaryBlue = Color(0xFF06498E);
  static const Color darkBlue = Color(0xFF043F84);
  static const Color backgroundColor = Color(0xFFF5F9FF);
  static const Color textColor = Color(0xFF1E3A5F);
  static const Color secondaryTextColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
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
            size: 190,
          ),
          _buildDecorativeCircle(
            top: 280,
            left: -100,
            size: 180,
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(context),
                  const SizedBox(height: 28),
                  _buildWelcomeSection(),
                  const SizedBox(height: 24),
                  _buildRoomCard(),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    'Room Information',
                    'Details about your allocated room',
                  ),
                  const SizedBox(height: 14),
                  _buildRoomInformation(),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    'Room Facilities',
                    'Everything available in your room',
                  ),
                  const SizedBox(height: 14),
                  _buildFacilitiesCard(),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    'Your Roommates',
                    'Residents sharing your room',
                  ),
                  const SizedBox(height: 14),
                  _buildRoommatesCard(),
                  const SizedBox(height: 24),
                  _buildHelpCard(),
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
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: primaryBlue.withValues(alpha: 0.035),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: const Icon(
            Icons.meeting_room_rounded,
            color: primaryBlue,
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
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Your personal space',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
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
        const Text(
          'Your Space',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: textColor,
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
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryBlue, darkBlue],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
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
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Active Stay',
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
          const Text(
            'Room 101',
            style: TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ApnaPG Residence',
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
                'Bed 1',
              ),
              const SizedBox(width: 24),
              _roomSummaryItem(
                Icons.people_outline_rounded,
                'Room Capacity',
                '3 Residents',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roomSummaryItem(
      IconData icon,
      String label,
      String value,
      ) {
    return Expanded(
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildRoomInformation() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          _informationRow(
            Icons.apartment_rounded,
            'PG Name',
            'ApnaPG Residence',
          ),
          _buildDivider(),
          _informationRow(
            Icons.meeting_room_outlined,
            'Room Number',
            '101',
          ),
          _buildDivider(),
          _informationRow(
            Icons.bed_outlined,
            'Bed Number',
            'Bed 1',
          ),
          _buildDivider(),
          _informationRow(
            Icons.people_outline_rounded,
            'Room Capacity',
            '3 Residents',
          ),
          _buildDivider(),
          _informationRow(
            Icons.stairs_rounded,
            'Floor',
            'First Floor',
          ),
          _buildDivider(),
          _informationRow(
            Icons.check_circle_outline_rounded,
            'Stay Status',
            'Currently Staying',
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
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: const Color(0xFFF3FAFF),
              borderRadius: BorderRadius.circular(12),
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
                fontWeight: FontWeight.w600,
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
    final facilities = [
      (Icons.wifi_rounded, 'Wi-Fi'),
      (Icons.bed_rounded, 'Bed'),
      (Icons.door_sliding_outlined, 'Wardrobe'),
      (Icons.air_rounded, 'Fan'),
      (Icons.desk_rounded, 'Study Table'),
      (Icons.shower_outlined, 'Attached Bathroom'),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 14,
        children: facilities.map((facility) {
          return Container(
            width: 140,
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF3FAFF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Icon(
                  facility.$1,
                  color: primaryBlue,
                  size: 25,
                ),
                const SizedBox(height: 8),
                Text(
                  facility.$2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRoommatesCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          _roommateRow('Roommate 1', 'Bed 2'),
          const SizedBox(height: 16),
          const Divider(color: borderColor, height: 1),
          const SizedBox(height: 16),
          _roommateRow('Roommate 2', 'Bed 3'),
        ],
      ),
    );
  }

  Widget _roommateRow(String name, String bedNumber) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3FF),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.person_rounded,
            color: primaryBlue,
            size: 26,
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
                  fontWeight: FontWeight.w600,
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
          ),
          child: const Text(
            'Active',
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
        color: const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: primaryBlue.withValues(alpha: 0.10),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.support_agent_rounded,
            color: primaryBlue,
            size: 27,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need Help?',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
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
