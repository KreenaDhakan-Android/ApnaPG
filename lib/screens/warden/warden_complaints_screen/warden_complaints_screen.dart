
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/models/app_complaint.dart';
import 'package:apna_pg/services/complaint_data_service.dart';

class WardenComplaintsScreen extends StatefulWidget {
  const WardenComplaintsScreen({super.key});

  @override
  State<WardenComplaintsScreen> createState() =>
      _WardenComplaintsScreenState();
}

class _WardenComplaintsScreenState
    extends State<WardenComplaintsScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Pending',
    'In Progress',
    'Resolved',
  ];

  Color get _blue => AppColors.primaryBlue;
  Color get _darkBlue => AppColors.darkBlue;

  List<AppComplaint> get _filteredComplaints {
    List<AppComplaint> result =
        ComplaintDataService.complaints;

    if (_selectedFilter == 'Pending') {
      result = result
          .where((c) => c.status == ComplaintStatus.pending)
          .toList();
    } else if (_selectedFilter == 'In Progress') {
      result = result
          .where((c) => c.status == ComplaintStatus.inProgress)
          .toList();
    } else if (_selectedFilter == 'Resolved') {
      result = result
          .where((c) => c.status == ComplaintStatus.resolved)
          .toList();
    }

    final query = _searchController.text.toLowerCase().trim();

    if (query.isNotEmpty) {
      result = result.where((c) {
        return c.title.toLowerCase().contains(query) ||
            c.residentName.toLowerCase().contains(query) ||
            c.roomNumber.toLowerCase().contains(query);
      }).toList();
    }

    result.sort((a, b) => b.date.compareTo(a.date));

    return result;
  }

  int _count(ComplaintStatus status) {
    return ComplaintDataService.complaints
        .where((c) => c.status == status)
        .length;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: RefreshIndicator(
                color: _blue,
                onRefresh: () async {
                  setState(() {});
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    18, 8, 18, 25,
                  ),
                  children: [
                    _buildSummaryCards(),

                    const SizedBox(height: 24),

                    _buildSearchField(),

                    const SizedBox(height: 20),

                    _buildFilters(),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'All Complaints',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E3A5F),
                          ),
                        ),
                        Text(
                          '${_filteredComplaints.length} complaints',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    if (_filteredComplaints.isEmpty)
                      _buildEmptyState()
                    else
                      ..._filteredComplaints.map(
                            (complaint) => Padding(
                          padding:
                          const EdgeInsets.only(bottom: 13),
                          child: _buildComplaintCard(complaint),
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

  // HEADER
// HEADER
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_blue, _darkBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.report_problem_outlined,
              color: Colors.white,
              size: 25,
            ),
          ),

          const SizedBox(width: 13),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complaints Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'View and manage resident complaints',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SUMMARY CARDS
  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            title: 'Pending',
            count: _count(ComplaintStatus.pending),
            icon: Icons.pending_actions_rounded,
            color: const Color(0xFFE69A27),
            background: const Color(0xFFFFF5E5),
          ),
        ),

        const SizedBox(width: 9),

        Expanded(
          child: _summaryCard(
            title: 'In Progress',
            count: _count(ComplaintStatus.inProgress),
            icon: Icons.autorenew_rounded,
            color: const Color(0xFF2879CE),
            background: const Color(0xFFEAF3FF),
          ),
        ),

        const SizedBox(width: 9),

        Expanded(
          child: _summaryCard(
            title: 'Resolved',
            count: _count(ComplaintStatus.resolved),
            icon: Icons.check_circle_outline_rounded,
            color: const Color(0xFF27976B),
            background: const Color(0xFFE8F8F0),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: _blue.withOpacity(0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),

          const SizedBox(height: 9),

          Text(
            '$count',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E3A5F),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // SEARCH FIELD
  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search by complaint, resident or room...',
        hintStyle: const TextStyle(
          fontSize: 12,
          color: Color(0xFF94A3B8),
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.primaryBlue,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: _blue,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  // FILTER CHIPS
  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? _blue : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected
                        ? _blue
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? Colors.white
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // COMPLAINT CARD
  Widget _buildComplaintCard(AppComplaint complaint) {
    final statusColor = _statusColor(complaint.status);

    return InkWell(
      onTap: () => _showComplaintDetails(complaint),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
          ),
          boxShadow: [
            BoxShadow(
              color: _blue.withOpacity(0.045),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    complaint.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                ),
                _statusBadge(complaint.status),
              ],
            ),

            const SizedBox(height: 13),

            Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 17,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    complaint.residentName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.meeting_room_outlined,
                  size: 16,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 4),
                Text(
                  'Room ${complaint.roomNumber}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

            Wrap(
              spacing: 8,
              runSpacing: 7,
              children: [
                _smallTag(
                  complaint.category,
                  const Color(0xFFEAF3FF),
                  _blue,
                ),
                _smallTag(
                  '${complaint.priority} Priority',
                  _priorityBackground(complaint.priority),
                  _priorityColor(complaint.priority),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 6),
                Text(
                  _formatDate(complaint.date),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const Spacer(),
                Text(
                  'View Details',
                  style: TextStyle(
                    color: _blue,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: _blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallTag(String text, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }

  Widget _statusBadge(ComplaintStatus status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  // COMPLAINT DETAILS
  void _showComplaintDetails(AppComplaint complaint) {
    final remarksController = TextEditingController(
      text: complaint.resolutionRemarks ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, sheetSetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.88,
              decoration: const BoxDecoration(
                color: Color(0xFFF5F9FF),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    height: 4,
                    width: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: const Text(
                                'Complaint Details',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E3A5F),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  Navigator.pop(sheetContext),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        _detailCard(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                complaint.title,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E3A5F),
                                ),
                              ),
                              const SizedBox(height: 13),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _statusBadge(complaint.status),
                                  _smallTag(
                                    complaint.category,
                                    const Color(0xFFEAF3FF),
                                    _blue,
                                  ),
                                  _smallTag(
                                    '${complaint.priority} Priority',
                                    _priorityBackground(
                                      complaint.priority,
                                    ),
                                    _priorityColor(
                                      complaint.priority,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Description',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E3A5F),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                complaint.description,
                                style: const TextStyle(
                                  height: 1.5,
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 13),

                        _detailCard(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Resident Information',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E3A5F),
                                ),
                              ),
                              const SizedBox(height: 15),
                              _detailRow(
                                Icons.person_outline,
                                'Resident',
                                complaint.residentName,
                              ),
                              _detailRow(
                                Icons.meeting_room_outlined,
                                'Room Number',
                                complaint.roomNumber,
                              ),
                              _detailRow(
                                Icons.calendar_today_outlined,
                                'Submitted',
                                _formatDate(complaint.date),
                              ),
                              _detailRow(
                                Icons.assignment_ind_outlined,
                                'Assigned To',
                                complaint.assignedTo ?? 'Not assigned',
                              ),
                            ],
                          ),
                        ),

                        if (complaint.photoPaths.isNotEmpty) ...[
                          const SizedBox(height: 13),
                          _detailCard(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Complaint Photos',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1E3A5F),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 95,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount:
                                    complaint.photoPaths.length,
                                    separatorBuilder: (_, __) =>
                                    const SizedBox(width: 10),
                                    itemBuilder: (_, index) {
                                      return ClipRRect(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                        child: Image.file(
                                          File(complaint.photoPaths[index]),
                                          width: 105,
                                          height: 95,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                                width: 105,
                                                height: 95,
                                                color: const Color(
                                                  0xFFEAF3FF,
                                                ),
                                                child: const Icon(
                                                  Icons.broken_image_outlined,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 13),

                        if (complaint.status !=
                            ComplaintStatus.resolved) ...[
                          _detailCard(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Update Complaint Status',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1E3A5F),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                if (complaint.status ==
                                    ComplaintStatus.pending)
                                  _actionButton(
                                    title: 'Mark as In Progress',
                                    icon: Icons.autorenew_rounded,
                                    color: const Color(0xFF2879CE),
                                    onTap: () {
                                      ComplaintDataService.updateStatus(
                                        complaintId: complaint.id,
                                        status:
                                        ComplaintStatus.inProgress,
                                        assignedTo: 'PG Warden',
                                      );

                                      setState(() {});
                                      Navigator.pop(sheetContext);

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Complaint marked as In Progress.',
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                                if (complaint.status ==
                                    ComplaintStatus.inProgress)
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 12),
                                    child: Text(
                                      'This complaint is currently being handled.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ),

                                const SizedBox(height: 10),

                                const Text(
                                  'Resolution Remarks',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: Color(0xFF1E3A5F),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                TextField(
                                  controller: remarksController,
                                  maxLines: 3,
                                  maxLength: 300,
                                  decoration: InputDecoration(
                                    hintText:
                                    'Describe how the complaint was resolved...',
                                    hintStyle: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF3FAFF),
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(13),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(13),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(13),
                                      borderSide: BorderSide(
                                        color: _blue,
                                        width: 1.4,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                _actionButton(
                                  title: 'Submit Resolution',
                                  icon: Icons.check_circle_outline,
                                  color: const Color(0xFF27976B),
                                  onTap: () {
                                    if (remarksController.text
                                        .trim()
                                        .isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please enter resolution remarks.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    ComplaintDataService.updateStatus(
                                      complaintId: complaint.id,
                                      status: ComplaintStatus.resolved,
                                      remarks: remarksController.text
                                          .trim(),
                                      assignedTo: 'PG Warden',
                                    );

                                    setState(() {});
                                    Navigator.pop(sheetContext);

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Complaint marked as Resolved.',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          _detailCard(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Color(0xFF27976B),
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Complaint Resolved',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF27976B),
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  complaint.resolutionRemarks ??
                                      'No resolution remarks added.',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      remarksController.dispose();
    });
  }

  Widget _detailCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: child,
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: const Color(0xFF64748B),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E3A5F),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 49,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 19),
        label: Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 45,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF3FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inbox_outlined,
              size: 31,
              color: _blue,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'No Complaints Found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E3A5F),
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Resident complaints will appear here once submitted.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  // HELPERS
  Color _statusColor(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.pending:
        return const Color(0xFFE69A27);
      case ComplaintStatus.inProgress:
        return const Color(0xFF2879CE);
      case ComplaintStatus.resolved:
        return const Color(0xFF27976B);
    }
  }

  String _statusLabel(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.pending:
        return 'Pending';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.resolved:
        return 'Resolved';
    }
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFDC5252);
      case 'medium':
        return const Color(0xFFE69A27);
      default:
        return const Color(0xFF27976B);
    }
  }

  Color _priorityBackground(String priority) {
    return _priorityColor(priority).withOpacity(0.10);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
