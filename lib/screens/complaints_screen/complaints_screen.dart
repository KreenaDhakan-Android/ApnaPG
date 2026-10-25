import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';

  final List<PGComplaint> _complaints = [
    PGComplaint(
      id: '1',
      title: 'Room Maintenance Issue',
      description: 'Fan in my room is not working properly since 2 days.',
      studentName: 'Riya Sharma',
      roomNumber: '101',
      date: DateTime(2026, 9, 30),
      time: '10:15 AM',
      status: ComplaintStatus.pending,
      icon: Icons.bed_rounded,
      iconColor: AppColors.primaryOrange,
      iconBackground: const Color(0xFFFFF0E2),
      assignedTo: 'Warden',
    ),
    PGComplaint(
      id: '2',
      title: 'Food Quality',
      description: 'The food quality is not good for the last 2 days.',
      studentName: 'Anjali Verma',
      roomNumber: '203',
      date: DateTime(2026, 9, 29),
      time: '04:32 PM',
      status: ComplaintStatus.inProgress,
      icon: Icons.restaurant_rounded,
      iconColor: AppColors.primaryBlue,
      iconBackground: const Color(0xFFEFF6FF),
      assignedTo: 'Warden',
    ),
    PGComplaint(
      id: '3',
      title: 'Wi-Fi Not Working',
      description: 'Internet is not working in the common area.',
      studentName: 'Vikas Kumar',
      roomNumber: '105',
      date: DateTime(2026, 9, 28),
      time: '11:20 AM',
      status: ComplaintStatus.resolved,
      icon: Icons.wifi_rounded,
      iconColor: const Color(0xFF16A34A),
      iconBackground: const Color(0xFFE5F7E8),
      assignedTo: 'Warden',
      resolutionNote: 'Router restarted and internet connection restored.',
    ),
    PGComplaint(
      id: '4',
      title: 'Cleanliness Issue',
      description: 'Room cleaning is not done properly.',
      studentName: 'Sneha Patel',
      roomNumber: '202',
      date: DateTime(2026, 9, 27),
      time: '06:45 PM',
      status: ComplaintStatus.pending,
      icon: Icons.cleaning_services_rounded,
      iconColor: AppColors.primaryOrange,
      iconBackground: const Color(0xFFFFF0E2),
      assignedTo: 'Warden',
    ),
    PGComplaint(
      id: '5',
      title: 'Security Concern',
      description: 'A stranger was seen near the gate at night.',
      studentName: 'Aditya Singh',
      roomNumber: '106',
      date: DateTime(2026, 9, 26),
      time: '09:30 PM',
      status: ComplaintStatus.inProgress,
      icon: Icons.shield_rounded,
      iconColor: AppColors.darkBlue,
      iconBackground: const Color(0xFFEFF6FF),
      assignedTo: 'Warden',
    ),
  ];

  List<PGComplaint> get _filteredComplaints {
    final query = _searchController.text.trim().toLowerCase();

    return _complaints.where((complaint) {
      final matchesFilter =
          _selectedFilter == 'All' || complaint.status.label == _selectedFilter;

      final matchesSearch =
          complaint.title.toLowerCase().contains(query) ||
          complaint.description.toLowerCase().contains(query) ||
          complaint.studentName.toLowerCase().contains(query) ||
          complaint.roomNumber.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  int get _pendingCount =>
      _complaints.where((c) => c.status == ComplaintStatus.pending).length;

  int get _inProgressCount =>
      _complaints.where((c) => c.status == ComplaintStatus.inProgress).length;

  int get _resolvedCount =>
      _complaints.where((c) => c.status == ComplaintStatus.resolved).length;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showComplaintDetails(PGComplaint complaint) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final currentComplaint = _complaints.firstWhere(
              (item) => item.id == complaint.id,
            );

            final isResolved =
                currentComplaint.status == ComplaintStatus.resolved;

            return Container(
              padding: EdgeInsets.fromLTRB(
                24,
                12,
                24,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 5,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Complaint Details',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 56,
                            width: 56,
                            decoration: BoxDecoration(
                              color: currentComplaint.iconBackground,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              currentComplaint.icon,
                              color: currentComplaint.iconColor,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentComplaint.title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _StatusBadge(status: currentComplaint.status),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentComplaint.description,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _DetailRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Reported by',
                        value: currentComplaint.studentName,
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.meeting_room_outlined,
                        label: 'Room number',
                        value: currentComplaint.roomNumber,
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Submitted on',
                        value:
                            '${_formatDate(currentComplaint.date)} • ${currentComplaint.time}',
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.support_agent_rounded,
                        label: 'Assigned to',
                        value: currentComplaint.assignedTo,
                      ),
                      if (currentComplaint.resolutionNote != null) ...[
                        const SizedBox(height: 22),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF16A34A),
                                    size: 19,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Resolution note',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF166534),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                currentComplaint.resolutionNote!,
                                style: const TextStyle(
                                  color: Color(0xFF166534),
                                  height: 1.5,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 26),
                      if (!isResolved) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: AppColors.primaryBlue,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'The warden is responsible for handling this complaint. '
                                  'As the PG owner, you can resolve it if it remains unresolved.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.5,
                                    color: AppColors.darkBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                currentComplaint.status =
                                    ComplaintStatus.resolved;
                                currentComplaint.assignedTo = 'PG Owner';
                                currentComplaint.resolutionNote =
                                    'Resolved by the PG owner.';
                              });

                              setSheetState(() {});

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Complaint marked as resolved.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                            ),
                            label: const Text(
                              'Mark as Resolved',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ] else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF16A34A),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'This complaint has been resolved',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF166534),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFilterMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Complaints',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ...['All', 'Pending', 'In Progress', 'Resolved'].map((filter) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      filter,
                      style: TextStyle(color: AppColors.textPrimary),
                    ),
                    trailing: _selectedFilter == filter
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryBlue,
                          )
                        : null,
                    onTap: () {
                      setState(() => _selectedFilter = filter);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final complaints = _filteredComplaints;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  Navigator.maybePop(context);
                                },
                                icon: Icon(
                                  Icons.arrow_back_rounded,
                                  color: AppColors.textPrimary,
                                  size: 27,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 40,
                                  minHeight: 40,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Complaints',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                        letterSpacing: -0.6,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'View and manage student complaints',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: _showFilterMenu,
                                tooltip: 'Filter complaints',
                                icon: Icon(
                                  Icons.filter_list_rounded,
                                  color: AppColors.textPrimary,
                                  size: 27,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Complaint summary
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryCard(
                                  count: _pendingCount,
                                  label: 'Pending',
                                  color: const Color(0xFFEA580C),
                                  background: const Color(0xFFFFF0E2),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SummaryCard(
                                  count: _inProgressCount,
                                  label: 'In Progress',
                                  color: const Color(0xFF0284C7),
                                  background: const Color(0xFFE6F4FF),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SummaryCard(
                                  count: _resolvedCount,
                                  label: 'Resolved',
                                  color: const Color(0xFF16A34A),
                                  background: const Color(0xFFE5F7E8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),

                          // Status filters
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                _buildFilterTab('All'),
                                _buildFilterTab('Pending'),
                                _buildFilterTab('In Progress'),
                                _buildFilterTab('Resolved'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Search field
                          TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search complaints...',
                              hintStyle: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 15,
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: AppColors.textSecondary,
                                size: 25,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    )
                                  : null,
                              filled: true,
                              fillColor: AppColors.surface,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 18,
                                horizontal: 16,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: AppColors.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: AppColors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: AppColors.primaryBlue,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedFilter == 'All'
                                      ? 'All Complaints'
                                      : '$_selectedFilter Complaints',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '${complaints.length} found',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                  if (complaints.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyComplaints(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final complaint = complaints[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _ComplaintCard(
                              complaint: complaint,
                              onTap: () => _showComplaintDetails(complaint),
                            ),
                          );
                        }, childCount: complaints.length),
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

  Widget _buildFilterTab(String filter) {
    final isSelected = _selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedFilter = filter);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            filter,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// COMPLAINT MODEL
// -----------------------------------------------------------------------------

enum ComplaintStatus {
  pending,
  inProgress,
  resolved;

  String get label {
    switch (this) {
      case ComplaintStatus.pending:
        return 'Pending';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.resolved:
        return 'Resolved';
    }
  }
}

class PGComplaint {
  final String id;
  final String title;
  final String description;
  final String studentName;
  final String roomNumber;
  final DateTime date;
  final String time;
  ComplaintStatus status;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  String assignedTo;
  String? resolutionNote;

  PGComplaint({
    required this.id,
    required this.title,
    required this.description,
    required this.studentName,
    required this.roomNumber,
    required this.date,
    required this.time,
    required this.status,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.assignedTo,
    this.resolutionNote,
  });
}

// -----------------------------------------------------------------------------
// COMPLAINT CARD
// -----------------------------------------------------------------------------

class _ComplaintCard extends StatelessWidget {
  final PGComplaint complaint;
  final VoidCallback onTap;

  const _ComplaintCard({required this.complaint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.025),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: complaint.iconBackground,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      complaint.icon,
                      color: complaint.iconColor,
                      size: 29,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          complaint.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          complaint.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textLight,
                    size: 23,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 19,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      complaint.studentName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(width: 1, height: 16, color: AppColors.border),
                  const SizedBox(width: 10),
                  Text(
                    'Room ${complaint.roomNumber}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 17,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${_formatDate(complaint.date)}  •  ${complaint.time}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  _StatusBadge(status: complaint.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// STATUS BADGE
// -----------------------------------------------------------------------------

class _StatusBadge extends StatelessWidget {
  final ComplaintStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color foreground;
    late final Color background;

    switch (status) {
      case ComplaintStatus.pending:
        foreground = const Color(0xFFEA580C);
        background = const Color(0xFFFFF0E2);
        break;
      case ComplaintStatus.inProgress:
        foreground = AppColors.primaryBlue;
        background = const Color(0xFFEFF6FF);
        break;
      case ComplaintStatus.resolved:
        foreground = const Color(0xFF16A34A);
        background = const Color(0xFFE5F7E8);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// SUMMARY CARD
// -----------------------------------------------------------------------------

class _SummaryCard extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final Color background;

  const _SummaryCard({
    required this.count,
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// COMPLAINT DETAILS ROW
// -----------------------------------------------------------------------------

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// EMPTY STATE
// -----------------------------------------------------------------------------

class _EmptyComplaints extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.inbox_rounded,
                size: 44,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No complaints found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'There are no complaints matching your search or selected filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DATE FORMATTER
// -----------------------------------------------------------------------------

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
