import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/models/pg_visitor.dart';
import 'package:apna_pg/services/visitor_data_service.dart';
import 'package:apna_pg/services/resident_data_service.dart';

class WardenVisitorScreen extends StatefulWidget {
  const WardenVisitorScreen({super.key});

  @override
  State<WardenVisitorScreen> createState() =>
      _WardenVisitorScreenState();
}

class _WardenVisitorScreenState extends State<WardenVisitorScreen> {
  String _selectedTab = 'Active';

  final TextEditingController _searchController =
  TextEditingController();

  List<PGVisitor> get _displayedVisitors {
    List<PGVisitor> result = _selectedTab == 'Active'
        ? VisitorDataService.activeVisitors
        : VisitorDataService.visitorHistory;

    final query = _searchController.text.toLowerCase().trim();

    if (query.isNotEmpty) {
      result = result.where((visitor) {
        return visitor.visitorName.toLowerCase().contains(query) ||
            visitor.residentName.toLowerCase().contains(query) ||
            visitor.phone.contains(query) ||
            visitor.roomNumber.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummary(),

                    const SizedBox(height: 22),

                    _buildSearch(),

                    const SizedBox(height: 18),

                    _buildTabs(),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedTab == 'Active'
                              ? 'Visitors Currently Inside'
                              : 'Visitor History',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkTextBlue,
                          ),
                        ),
                        Text(
                          '${_displayedVisitors.length} visitors',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    _buildVisitorList(),

                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddVisitorForm,
        backgroundColor: AppColors.primaryBlue,
        icon: const Icon(Icons.person_add_alt_1,
            color: Colors.white),
        label: const Text(
          'Add Visitor',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF06498E),
            Color(0xFF075099),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 20,
            ),
          ),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Visitor Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Manage PG visitor entries',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.directions_walk_rounded,
            color: Colors.white,
            size: 30,
          ),
        ],
      ),
    );
  }

  // SUMMARY CARDS

  Widget _buildSummary() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            'Total Visitors',
            VisitorDataService.visitors.length.toString(),
            Icons.groups_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            'Currently Inside',
            VisitorDataService.activeVisitors.length.toString(),
            Icons.login_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            'Checked Out',
            VisitorDataService.visitorHistory.length.toString(),
            Icons.logout_rounded,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(
      String title,
      String value,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.primaryBlue,
            size: 22,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.darkTextBlue,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // SEARCH

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search visitor or resident...',
        prefixIcon: const Icon(
          Icons.search,
          color: AppColors.primaryBlue,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
          ),
        ),
      ),
    );
  }

  // TABS

  Widget _buildTabs() {
    return Row(
      children: [
        _tabButton('Active'),
        const SizedBox(width: 10),
        _tabButton('History'),
      ],
    );
  }

  Widget _tabButton(String tab) {
    final selected = _selectedTab == tab;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = tab;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryBlue
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.primaryBlue
                  : AppColors.border,
            ),
          ),
          child: Center(
            child: Text(
              tab == 'Active' ? 'Currently Inside' : 'Visitor History',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: selected
                    ? Colors.white
                    : AppColors.darkTextBlue,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // VISITOR LIST

  Widget _buildVisitorList() {
    final visitors = _displayedVisitors;

    if (visitors.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          vertical: 45,
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(
              Icons.people_outline,
              size: 55,
              color: AppColors.primaryBlue.withOpacity(0.5),
            ),
            const SizedBox(height: 13),
            Text(
              _selectedTab == 'Active'
                  ? 'No Visitors Inside'
                  : 'No Visitor History',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: AppColors.darkTextBlue,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Visitor entries will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: visitors.map((visitor) {
        return _visitorCard(visitor);
      }).toList(),
    );
  }

  Widget _visitorCard(PGVisitor visitor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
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
                  color: const Color(0xFFEAF3FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.primaryBlue,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visitor.visitorName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkTextBlue,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      visitor.phone,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              _visitorStatus(visitor),
            ],
          ),

          const SizedBox(height: 16),

          _visitorInfoRow(
            Icons.person_pin_outlined,
            'Visiting',
            visitor.residentName,
          ),

          const SizedBox(height: 9),

          _visitorInfoRow(
            Icons.meeting_room_outlined,
            'Room',
            visitor.roomNumber,
          ),

          const SizedBox(height: 9),

          _visitorInfoRow(
            Icons.login_rounded,
            'Check-in',
            _formatDateTime(visitor.checkInTime),
          ),

          if (visitor.checkOutTime != null) ...[
            const SizedBox(height: 9),
            _visitorInfoRow(
              Icons.logout_rounded,
              'Check-out',
              _formatDateTime(visitor.checkOutTime!),
            ),
          ],

          if (visitor.isInside) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _confirmCheckOut(visitor),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Check Out Visitor'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _visitorStatus(PGVisitor visitor) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: visitor.isInside
            ? const Color(0xFFE8F7EE)
            : const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        visitor.isInside ? 'Inside' : 'Checked Out',
        style: TextStyle(
          color: visitor.isInside
              ? Colors.green.shade700
              : AppColors.primaryBlue,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _visitorInfoRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primaryBlue,
          size: 17,
        ),
        const SizedBox(width: 9),
        Text(
          '$title: ',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.darkTextBlue,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  // ADD VISITOR FORM

  void _openAddVisitorForm() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    String? selectedResident;

    final residents = ResidentDataService.residents;

    if (residents.isNotEmpty) {
      selectedResident = residents.first['name']?.toString();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.78,
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 22,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 45,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Add New Visitor',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkTextBlue,
                      ),
                    ),

                    const SizedBox(height: 22),

                    _fieldLabel('Visitor Name'),

                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDecoration(
                        'Enter visitor name',
                        Icons.person_outline,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Phone Number'),

                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: _inputDecoration(
                        'Enter 10-digit phone number',
                        Icons.phone_outlined,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _fieldLabel('Resident to Visit'),

                    if (residents.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'No residents are available. Add residents first.',
                          style: TextStyle(
                            color: Colors.brown,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        value: selectedResident,
                        decoration: _inputDecoration(
                          'Select resident',
                          Icons.person_pin_outlined,
                        ),
                        items: residents.map((resident) {
                          final name =
                              resident['name']?.toString() ?? '';

                          final room =
                              resident['room']?.toString() ?? '';

                          return DropdownMenuItem<String>(
                            value: name,
                            child: Text(
                              room.isEmpty
                                  ? name
                                  : '$name (Room $room)',
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setSheetState(() {
                            selectedResident = value;
                          });
                        },
                      ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: residents.isEmpty
                            ? null
                            : () {
                          final name =
                          nameController.text.trim();

                          final phone =
                          phoneController.text.trim();

                          if (name.isEmpty ||
                              phone.length != 10 ||
                              !RegExp(r'^[0-9]{10}$')
                                  .hasMatch(phone) ||
                              selectedResident == null) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter valid visitor details.',
                                ),
                              ),
                            );
                            return;
                          }

                          final resident =
                          residents.firstWhere(
                                (r) =>
                            r['name']?.toString() ==
                                selectedResident,
                          );

                          final visitor = PGVisitor(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            visitorName: name,
                            phone: phone,
                            residentName: selectedResident!,
                            roomNumber:
                            resident['room']?.toString() ??
                                'Not assigned',
                            checkInTime: DateTime.now(),
                          );

                          VisitorDataService.addVisitor(visitor);

                          Navigator.pop(sheetContext);

                          setState(() {
                            _selectedTab = 'Active';
                          });

                          ScaffoldMessenger.of(this.context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Visitor checked in successfully!',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.login_rounded),
                        label: const Text('Register & Check In'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      phoneController.dispose();
    });
  }

  // CHECK OUT

  void _confirmCheckOut(PGVisitor visitor) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Check Out Visitor?'),
          content: Text(
            'Are you sure you want to check out ${visitor.visitorName}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                VisitorDataService.checkOutVisitor(visitor.id);

                Navigator.pop(dialogContext);

                setState(() {});

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Visitor checked out successfully!',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Check Out'),
            ),
          ],
        );
      },
    );
  }

  // HELPERS

  Widget _fieldLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.darkTextBlue,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: AppColors.primaryBlue,
        size: 20,
      ),
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}  $hour:$minute $period';
  }
}