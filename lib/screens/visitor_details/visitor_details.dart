
import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';

class VisitorDetailsScreen extends StatefulWidget {
  final int pgId;

  const VisitorDetailsScreen({
    super.key,
    required this.pgId,
  });

  @override
  State<VisitorDetailsScreen> createState() =>
      _VisitorDetailsScreenState();
}

class _VisitorDetailsScreenState extends State<VisitorDetailsScreen> {
  List<Map<String, dynamic>> visitors = [];

  bool isLoading = true;
  String? errorMessage;

  String searchQuery = '';
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    fetchVisitors();
  }

  Future<void> fetchVisitors() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.getAllVisitors(
        pgId: widget.pgId,
      );

      if (response['success'] == true) {
        final List<dynamic> data = response['data'] ?? [];

        if (!mounted) return;

        setState(() {
          visitors = data
              .map((item) => Map<String, dynamic>.from(item))
              .toList();

          isLoading = false;
        });
      } else {
        throw Exception(
          response['message'] ?? 'Unable to fetch visitors',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  int get insideCount {
    return visitors.where((visitor) {
      return visitor['check_out_time'] == null;
    }).length;
  }

  int get checkedOutCount {
    return visitors.length - insideCount;
  }

  List<Map<String, dynamic>> get filteredVisitors {
    return visitors.where((visitor) {
      final visitorName =
      (visitor['visitor_name'] ?? '').toString().toLowerCase();

      final residentName =
      (visitor['resident_name'] ?? '').toString().toLowerCase();

      final phone =
      (visitor['phone'] ?? '').toString().toLowerCase();

      final matchesSearch =
          visitorName.contains(searchQuery) ||
              residentName.contains(searchQuery) ||
              phone.contains(searchQuery);

      final isInside = visitor['check_out_time'] == null;

      final matchesFilter =
          selectedFilter == 'All' ||
              (selectedFilter == 'Inside' && isInside) ||
              (selectedFilter == 'Checked Out' && !isInside);

      return matchesSearch && matchesFilter;
    }).toList();
  }

  String formatDateTime(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Not available';
    }

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;

      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$day/$month/$year  $hour:$minute $period';
    } catch (e) {
      return value.toString();
    }
  }

  Widget buildSummaryCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 12),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildVisitorCard(Map<String, dynamic> visitor) {
    final bool isInside = visitor['check_out_time'] == null;

    final visitorName =
        visitor['visitor_name']?.toString() ?? 'Unknown Visitor';

    final residentName =
        visitor['resident_name']?.toString() ?? 'Unknown Resident';

    final phone = visitor['phone']?.toString() ?? 'Not available';

    final roomNumber =
        visitor['room_number']?.toString() ?? 'Not assigned';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDF6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Visitor name and status
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.primaryBlue,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visitorName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      phone,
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
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isInside
                      ? Colors.green.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isInside ? 'Inside' : 'Checked Out',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isInside ? Colors.green : Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Resident details
          Row(
            children: [
              const Icon(
                Icons.home_outlined,
                size: 18,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 8),
              const Text(
                'Resident',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  residentName,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.meeting_room_outlined,
                size: 18,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 8),
              const Text(
                'Room Number',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                roomNumber,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Check-in details
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F9FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.login,
                      size: 17,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Check In',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        formatDateTime(visitor['check_in_time']),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Icon(
                      Icons.logout,
                      size: 17,
                      color: isInside ? Colors.grey : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Check Out',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        isInside
                            ? 'Not checked out'
                            : formatDateTime(visitor['check_out_time']),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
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

  @override
  Widget build(BuildContext context) {
    final displayedVisitors = filteredVisitors;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Visitor Details',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: fetchVisitors,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryBlue,
        ),
      )
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: fetchVisitors,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : RefreshIndicator(
        onRefresh: fetchVisitors,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            // Summary
            Row(
              children: [
                buildSummaryCard(
                  title: 'Total Visitors',
                  count: visitors.length,
                  icon: Icons.groups_outlined,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 10),
                buildSummaryCard(
                  title: 'Currently Inside',
                  count: insideCount,
                  icon: Icons.login,
                  color: Colors.green,
                ),
                const SizedBox(width: 10),
                buildSummaryCard(
                  title: 'Checked Out',
                  count: checkedOutCount,
                  icon: Icons.logout,
                  color: Colors.grey,
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Search
            TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase().trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search visitor, resident or phone',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.primaryBlue,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE5EDF6),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE5EDF6),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Inside', 'Checked Out']
                    .map((filter) {
                  final isSelected =
                      selectedFilter == filter;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      selectedColor:
                      AppColors.primaryBlue.withOpacity(0.15),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppColors.primaryBlue
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            Text(
              'Visitor Records (${displayedVisitors.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 14),

            if (displayedVisitors.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 45),
                child: Column(
                  children: [
                    Icon(
                      Icons.groups_outlined,
                      size: 55,
                      color: AppColors.primaryBlue.withOpacity(0.4),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No visitors found',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Visitor records will appear here.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...displayedVisitors.map(buildVisitorCard),
          ],
        ),
      ),
    );
  }
}
